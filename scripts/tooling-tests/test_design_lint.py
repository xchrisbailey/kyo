from pathlib import Path
import subprocess
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[2]


class DesignLint(unittest.TestCase):
    def setUp(self):
        self.temporary = tempfile.TemporaryDirectory()
        self.addCleanup(self.temporary.cleanup)
        self.root = Path(self.temporary.name)

    def lint(self, source, path='Kyo/View.swift', update=False):
        file = self.root / path
        file.parent.mkdir(parents=True, exist_ok=True)
        file.write_text(source)
        return subprocess.run([str(ROOT / 'scripts/lint-design'), '--root', str(self.root),
                               *(['--update-baseline'] if update else [])], text=True, capture_output=True)

    def assertFlags(self, source, rule, path='Kyo/View.swift'):
        result = self.lint(source, path)
        self.assertEqual(result.returncode, 1, result.stdout + result.stderr)
        self.assertIn(f'{path}:1: {rule}:', result.stderr)
        self.assertIn('Bedrock', result.stderr)

    def test_each_rule_fails(self):
        cases = {
            'font-size': ['Text("a").font(.system(size: 17, weight: .semibold))', 'Text("a").font(Font.system(size: 9))'],
            'material': ['Text("a").background(.ultraThinMaterial)', 'Text("a").background(.bar)',
                         'Text("a").blur(radius: 4)', 'Text("a").background(.regularMaterial, in: Capsule())'],
            'raw-color': ['Text("a").foregroundStyle(Color(red: 1, green: 0, blue: 0))', 'let c = Color(.sRGB, red: 1, green: 0, blue: 0)',
                          'let c = UIColor(red: 1, green: 0, blue: 0, alpha: 1)', 'let c = Color(hex: 0xFF0000)',
                          'Text("a").foregroundStyle(.red)', 'Text("a").tint(Color.blue)', 'Text("a").shadow(color: .black.opacity(0.2), radius: 2)',
                          'let c = Color(.systemBackground)'],
            'system-background': ['List {}.toolbarBackground(.hidden, for: .navigationBar)', 'Text("a").presentationBackground(theme.sheet)'],
        }
        for rule, sources in cases.items():
            for source in sources:
                with self.subTest(source=source):
                    self.assertFlags(source, rule)

    def test_allowed_styles_comments_and_strings(self):
        source = '\n'.join([
            'Text("a").font(.system(.title3, design: .rounded, weight: .semibold))',
            'Text("a").foregroundStyle(.secondary).background(Color.clear).tint(.primary)',
            'Text("a").foregroundStyle(theme.palette.red).listRowBackground(Color.clear)',
            'let fallback: ScheduleColor = .gray',
            '// .font(.system(size: 12)) .foregroundStyle(.red)',
            '/* nested /* .blur(radius: 2) */ .bar */',
            'let s = "Color.red .regularMaterial \\(value)"',
            'let raw = #"Color(red: 1, green: 0, blue: 0)"#',
        ])
        result = self.lint(source)
        self.assertEqual(result.returncode, 0, result.stderr)

    def test_theme_and_palette_files_may_name_colors(self):
        for path in ['Kyo/ThemeNeko.swift', 'Shared/WatchPalette.swift', 'Shared/BedrockColor.swift']:
            with self.subTest(path=path):
                self.assertEqual(self.lint('let c = UIColor.black.withAlphaComponent(0.6)', path).returncode, 0)
                (self.root / path).unlink()
        # The exception is for colors only.
        self.assertFlags('Text("a").font(.system(size: 9))', 'font-size', 'Kyo/ThemeNeko.swift')

    def test_suppression_requires_a_reason(self):
        trailing = 'Text("kyo").font(.system(size: 17)) // design-lint: font-size the wordmark keeps its size'
        above = '// design-lint: raw-color event colors come from calendars\nlet c = Color(.sRGB, red: r, green: g, blue: b)'
        for source in [trailing, above]:
            with self.subTest(source=source):
                self.assertEqual(self.lint(source).returncode, 0, self.lint(source).stderr)
        result = self.lint('Text("kyo").font(.system(size: 17)) // design-lint: font-size')
        self.assertEqual(result.returncode, 1)
        self.assertIn('needs a reason', result.stderr)
        self.assertIn('Kyo/View.swift:1: font-size:', result.stderr)

    def test_suppression_must_name_a_rule_that_applies(self):
        for source, message in [('Text("a") // design-lint: colour because', 'unknown rule'),
                                ('Text("a") // design-lint: raw-color nothing here', 'matches no violation'),
                                ('Text("a").foregroundStyle(.red) // design-lint: font-size wrong rule', 'raw-color')]:
            with self.subTest(source=source):
                result = self.lint(source)
                self.assertEqual(result.returncode, 1)
                self.assertIn(message, result.stderr)

    def test_baseline_allows_only_recorded_occurrences(self):
        source = 'Text("a").font(.system(size: 11))\n'
        self.assertEqual(self.lint(source, update=True).returncode, 0)
        self.assertEqual(self.lint('// moved\n' + source).returncode, 0)
        result = self.lint(source * 2)
        self.assertEqual(result.returncode, 1)
        self.assertIn('font-size', result.stderr)
        result = self.lint('Text("a").font(.caption)')
        self.assertEqual(result.returncode, 0)
        self.assertIn('Baseline can shrink', result.stdout)
        self.assertEqual(self.lint('Text("a").font(.caption)', update=True).returncode, 0)
        self.assertEqual(self.lint(source).returncode, 1)

