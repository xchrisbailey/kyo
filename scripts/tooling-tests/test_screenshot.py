from pathlib import Path
import os
import subprocess
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[2]


def screenshot(*args, **kwargs):
    return subprocess.run([str(ROOT / 'scripts/screenshot'), *map(str, args)], text=True, capture_output=True, **kwargs)


class ScreenshotArguments(unittest.TestCase):
    def plan(self, *args):
        result = screenshot(*args, '--out', 'shots', '--dry-run')
        self.assertEqual(result.returncode, 0, result.stderr)
        lines = result.stdout.splitlines()
        runner = dict(line.split('=', 1) for line in lines if line.startswith('TEST_RUNNER_'))
        command = next(line for line in lines if line.startswith('scripts/test '))
        expected = [line.removeprefix('expect ') for line in lines if line.startswith('expect ')]
        return runner, command, expected

    def test_defaults_name_one_shot_in_the_bedrock_light_palette_at_the_default_size(self):
        runner, command, expected = self.plan('--screen', 'today')
        self.assertEqual(runner['TEST_RUNNER_KYO_SCREENSHOT_SCREENS'], 'today')
        self.assertEqual(runner['TEST_RUNNER_KYO_SCREENSHOT_FIXTURE'], 'today')
        self.assertIn('KyoUITests -only-testing:KyoUITests/ScreenshotUITests/testCaptureScreens', command)
        self.assertEqual(expected, ['today-bedrock-light-l.png'])

    def test_lists_and_all_expand_to_the_full_matrix_without_repeats(self):
        runner, _, expected = self.plan('--screen', 'all', '--theme', 'bedrock,techo,bedrock', '--palette', 'all',
                                        '--text-size', 'l,accessibility-xxxl')
        self.assertEqual(runner['TEST_RUNNER_KYO_SCREENSHOT_THEMES'], 'bedrock,techo')
        self.assertEqual(runner['TEST_RUNNER_KYO_SCREENSHOT_PALETTES'], 'light,dark')
        self.assertEqual(len(expected), 11 * 2 * 2 * 2)
        self.assertEqual(len(set(expected)), len(expected))
        self.assertIn('recorder-paused-techo-dark-accessibility-xxxl.png', expected)

    def test_the_watch_runs_its_own_class_and_is_always_dark(self):
        runner, command, expected = self.plan('--device', 'watch', '--screen', 'all', '--palette', 'light')
        self.assertEqual(runner['TEST_RUNNER_KYO_SCREENSHOT_PALETTES'], 'dark')
        self.assertIn('KyoWatchUITests -only-testing:KyoWatchUITests/WatchScreenshotUITests/testCaptureScreens', command)
        self.assertEqual(expected, ['watch-today-bedrock-dark-l.png', 'watch-recorder-bedrock-dark-l.png',
                                    'watch-recorder-paused-bedrock-dark-l.png'])

    def test_bad_arguments_are_refused_before_anything_runs(self):
        with tempfile.TemporaryDirectory() as directory:
            tools = Path(directory)
            marker = tools / 'called'
            for name in ['xcodebuild', 'xcrun']:
                binary = tools / name
                binary.write_text(f'#!/bin/sh\ntouch "{marker}"\nexit 99\n')
                binary.chmod(0o755)
            env = {**os.environ, 'PATH': f'{tools}:{os.environ["PATH"]}'}
            for args, message in [(['--out', 'shots'], '--screen is required'),
                                  (['--screen', 'today'], '--out is required'),
                                  (['--screen', 'lobby', '--out', 'shots'], 'unknown --screen lobby'),
                                  (['--screen', 'watch-today', '--out', 'shots'], 'unknown --screen watch-today'),
                                  (['--screen', 'today', '--theme', 'neon', '--out', 'shots'], 'unknown --theme neon'),
                                  (['--screen', 'today', '--text-size', 'huge', '--out', 'shots'], 'unknown --text-size huge'),
                                  (['--screen', 'today', '--device', 'tv', '--out', 'shots'], '--device is phone or watch'),
                                  (['--screen', 'today', '--out', 'shots', '--frame'], 'unknown argument --frame')]:
                with self.subTest(args=args):
                    result = screenshot(*args, env=env, cwd=directory)
                    self.assertEqual(result.returncode, 2)
                    self.assertIn(message, result.stderr)
            self.assertFalse(marker.exists())
            self.assertFalse((tools / 'shots').exists())


if __name__ == '__main__':
    unittest.main()