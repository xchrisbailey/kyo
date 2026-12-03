# Kyo

A personal daily planner for iPhone, iPad, and Apple Watch that presents one day at a time.

## Language

**Today**:
The current day as the user's device clock sees it; the day whose available tasks, habits, and memos the user acts on. Other days are looked at through the Month; deferred tasks are managed through Later.
_Avoid_: Current date, day view

**Month**:
One calendar month shown as a grid of days, each marked with what it holds: events, tasks planned or completed, habits, and memos. It is an overview on iPhone and iPad; nothing is added or checked off from it, though a day's memos and events can be opened.
_Avoid_: Calendar, past days, history

**Section**:
One of the titled groups Today is divided into: Schedule, Tasks, Projects, Habits, and Memos.
_Avoid_: Group, card, list

**Collapsed section**:
A section the user has closed down to its header; it stays collapsed until the user expands it. The Schedule showing only its next few events is not this.
_Avoid_: Folded, hidden, minimized

**Day summary**:
What the Month shows for the day the user selects: its events, tasks planned for or completed on it, its habits and whether each was checked off, and its memos.
_Avoid_: Day view, day detail, agenda

**Task**:
A one-off text entry that the user checks off, available on Today, deferred to a later day, or held unscheduled in a project; once available, unfinished tasks carry forward to the next day unless returned to their project or the project is archived.
_Avoid_: Todo, item

**Unscheduled project task**:
An unfinished task held in its project until the user chooses Do today or a planned day. It has no planned day and is absent from Today, Later, and Month.
_Avoid_: Backlog task, deferred task

**Project**:
A named body of work, such as building Kyo, that groups related tasks and optional memos separately from everyday tasks. A task or memo belongs to at most one project.
_Avoid_: Category, task list

**Archived project**:
A project put away with its tasks and memos retained for reference; its tasks are held out of Today and Later until the project is restored.
_Avoid_: Deleted project, completed project

**Deferred task**:
A task held out of Today's active list until its planned day arrives. Deferring a task is a one-time choice, not a recurring schedule or a deadline.
_Avoid_: Snoozed task, recurring task, overdue task

**Planned day**:
The calendar day on which a deferred task becomes available on Today.
_Avoid_: Due date, deadline

**Later**:
The list of deferred tasks ordered by planned day, where the user can change them or bring them back to Today; tasks in archived projects are held out of this list.
_Avoid_: Backlog, future day view

**Habit**:
A recurring practice the user defines once and checks off on each day its schedule makes it due; a missed habit never carries forward.
_Avoid_: Routine, recurring task

**Habit schedule**:
The rule that decides which days a habit is due: every day, specific weekdays, or a number of times per week. Changing it takes effect from Today; past days keep the schedule they had.
_Avoid_: Frequency, recurrence

**Weekly target**:
The number of days (1–6) in a calendar week on which a habit should be checked off, for habits scheduled a number of times per week; the week starts on the device locale's first weekday.
_Avoid_: Times per week, quota, goal

**Check-off**:
The record that a habit was done on a particular calendar day; unchecking removes it.
_Avoid_: Check-in, completion, entry

**Log**:
All of a habit's check-offs; a missed day is the absence of a check-off, not a record of its own.
_Avoid_: History, record

**Streak**:
The run of consecutive due days with a check-off, or for a weekly target, consecutive weeks with the target met, counting back from Today; days that aren't due and an unfinished Today or current week never break it.
_Avoid_: Chain, run

**Week progress**:
A weekly-target habit's check-offs so far in the current calendar week against its target, such as 2/3; it can exceed the target.
_Avoid_: Weekly count, tally

**Memo**:
A captured thought, written or spoken, that belongs to the day it was created and may also belong to one project; Today shows only today's memos.
_Avoid_: Note, entry, journal

**Written memo**:
A memo the user types.
_Avoid_: Text memo, text note

**Voice memo**:
A memo the user records; it keeps its audio and has a transcript.
_Avoid_: Recording, dictation, audio note

**Transcript**:
The editable text of a voice memo, produced on device; editing it never changes the audio.
_Avoid_: Caption, dictation text

**Memo history**:
All memos from days before Today, browsable and searchable; a past day's memos can also be reached from the Month.
_Avoid_: Archive, past memos

**Suggested task**:
A task the on-device AI proposes from a memo; it isn't a task until the user adds it to Today.
_Avoid_: Action item, AI task

**Event**:
Something on the user's calendars that falls on a particular day; Kyo reads it from the device's calendars and never stores or changes it.
_Avoid_: Appointment, meeting, calendar item

**Schedule**:
Today's events as Kyo shows them, in a compact section at the top of Today.
_Avoid_: Agenda, events list, calendar

**Theme**:
A named look the user picks for the app: a light palette, a dark palette, and a header font. The palette preference decides which palette shows; the Kyo theme is the original look and the Bedrock theme is the default. The Apple Watch shows the iPhone's theme, in its dark palette and without the header font.
_Avoid_: Skin, style, color scheme, mode

**Palette preference**:
The user's choice of which of a theme's palettes shows: System, which follows the device's light or dark setting and is the default, or always Light, or always Dark. It is one choice for the app, whichever theme is current, and the Apple Watch ignores it.
_Avoid_: Appearance, mode, color scheme, dark mode, override

**Header font**:
The typeface a theme uses for section headers and screen titles; all other text stays in the system font.
_Avoid_: Title font, display font, heading font
