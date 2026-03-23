# WRITEUP

## Approach
One piece of feedback I received from a previous interview round was about going too deep too soon on open-ended problems — getting sidetracked instead of breaking down the problem I kept that in mind and tried to start with the broad strokes, scope aggressively, and not over-build. Also since then, Claude Code has been a staple in my dev workflow which helped keep me honest.

### Requirements
The prompt has two parts: 1/ build recurring tasks and 2/ promote habit creation.

Before jumping into code I spent some time understanding the existing app's user journey. The current loop is entirely single-session: add tasks, complete, bird gets energy, adventure, done. There's no connection between day to day, no reason to come back tomorrow. This framed how I approached the takehome.

### Adding recurring tasks

The key architecture decision was generating task rows for each instance of a recurring task or "virtual" instances where one row can represent the recurring task itself. I went with virtual instances: recurring tasks are stored as templates, and instances are generated on-the-fly when viewing a date. Completions are tracked separately in a map (`templateId → set of completed date strings`).

Why this over pre-generation:
- No unbounded data growth (don't need to decide "how far ahead to generate")
- Editing a template is clean — change it once, all future instances update
- Streak calculation is straightforward — walk backward through the completion map

I kept the recurrence options simple: daily and weekly (pick specific days). Monthly, custom intervals, end dates — all out of scope intentionally. The prompt asked for daily and weekly specifically, end adding more options / complexity doesn't demonstrate anything novel.

### Promoting recurring tasks

This is where I spent the most time thinking before building. I spent some time learning about "cue, routine, reward" habit loop and applied it in how I approached promoting the feature. Most of my initial ideas (streaks, nudges) were contextual or incentive-based. They're reactive — they respond to things the user already did. We spent more time prompting with Claude how we can proactively promote the feature. I broke habit promotion down by **when in the user journey** you can reach someone:

1. **Discovery** — before they've created a recurring task. This is the top of funnel. They need to know recurring tasks are an option and have a low friction way to add one.
- Suggest habits on empty state with varied recurrence to display the recurrence possibilities to all new users.
- All done suggestions - again, suggesting new recurring tasks to a pane that most users will see
- Speech bubble - contextual messages from birdo as you progress, suggesting creating a habit
2. **Contextual** — at the moment they're already doing something related like creating a non-recurring task. Again, it should feel seamless to toggle recurring or not.
- After you complete a one-off task, we have a "Make a habit" banner to turn that task into recurring. It opens the task creation modal with pre-filled recurrence picker.
3. **Incentive** — through the reward system. Make recurring tasks *better* than one-offs so users discover the advantage organically.
- We added a concept of streaks - 3+ day streaks give 5 bonus energy per copmletion making recurring tasks objectively more rewarding for adventures.
- The adventure postcards take into account the streaks too.
- We show a preview of what's coming up next in a "Tomorrow preview" to create some anticipation / reason for the user to come back tomorrow. 

### Tightening scope

At the start and periodically, I asked myself and Claude to stress test what I was building and why to keep from going down a rabbit hole and being conscious of time spent. Things I explicitly chose not to build:
- **Editing recurring tasks** — you can create and delete, but not modify recurrence after creation. Editing raises complex questions (does it affect past completions? what about streaks?) that aren't worth solving in a take-home. 
- **Monthly/custom recurrence** — architecturally identical to weekly, just more UI. Doesn't demonstrate new thinking.
- **Completion heatmap / lookbacks** — I considered this but it felt more "developer dashboard" than "companion app." Doesn't fit the bird personality. 
- **Skip individual instances** — deleting a recurring task currently removes the entire template. "Skip just today" is a real feature but adds complexity to the model without adding to the story.

## Time Estimation
[0.5h] some basic research about habits // habit apps
- https://pmc.ncbi.nlm.nih.gov/articles/PMC7020232/
- finch subreddit
  - https://old.reddit.com/r/finch/comments/1knxth5/finch_feedback_email/
  - https://old.reddit.com/r/finch/comments/1jtcvwb/does_finch_allow_you_to_set_a_recurring_goal/
  - https://old.reddit.com/r/finch/comments/1l82lg8/recurring_tasks_without_a_set_schedule/
- prompting claude code

[0.5h] prompting about current state + extending for recurring tasks, feeding in bits from finch subreddit posts above, iterating on claudes plan

[1h] iterating / debugging claude's execution for recurring tasks, updating debug console too to help velocity, polishing

[0.5h] idea prompting with claude on impactful ways to promote creating recurring tasks

[2h] iterating for streaks, nudges, reminders, asking claude to poke holes // stress test

[0.5h] writeup / git
