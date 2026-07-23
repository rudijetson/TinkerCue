# TinkerCue

[![Apple Platform CI](https://github.com/rudijetson/TinkerCue/actions/workflows/apple-platform-ci.yml/badge.svg)](https://github.com/rudijetson/TinkerCue/actions/workflows/apple-platform-ci.yml)
[![MIT License](https://img.shields.io/badge/license-MIT-177A73.svg)](LICENSE)
[![iOS 17+](https://img.shields.io/badge/iOS-17%2B-142B47.svg)](https://developer.apple.com/ios/)

TinkerCue is a human-centered SwiftUI prototype for robotics and coding
instructors. It organizes student lab submissions, pairs each answer with its
rubric criterion, and supports teacher-controlled feedback without automating
academic judgment.

> All students, submissions, assessments, and responses are fictional.
> The prototype uses in-memory data and connects to no real accounts or AI
> services.

## Preview

![TinkerCue experience chooser](docs/images/tinkercue-overview.png)

![Student answer beside instructor rubric controls](docs/images/tinkercue-instructor-workspace.png)

## Core workflow

1. A student reviews the assignment brief and submits fictional work.
2. TinkerCue matches the submission to the roster and organizes the queue.
3. The instructor opens the original evidence.
4. Each student answer appears beside its matching rubric expectation.
5. The instructor selects every rating and records supporting evidence.
6. Feedback remains private until the instructor previews and publishes it.
7. The student can acknowledge, question, or challenge the published feedback.
8. The instructor can resolve the response without erasing the student’s words.

## Human-centered safeguards

- Automated checks organize evidence but never prefill or lower a rubric rating.
- Submission completeness remains separate from the instructor’s assessment of
  quality.
- Support preferences, language, age, disability, and home technology access
  are excluded from prioritization.
- Every surfaced flag has a visible source, explanation, and evidence.
- Missing work prompts a check-in rather than a judgment about participation or
  understanding.
- Published feedback is an immutable snapshot; later draft edits stay private
  until the instructor republishes.

## Adaptive experience

- **iPhone:** focused Student, Queue, Roster, and More flows.
- **iPad:** persistent queue beside the selected student’s review.
- **Mac Catalyst:** desktop review workspace using the same SwiftUI code and
  domain models.

The bundled sample data contains three fictional instructor cohorts with 24
students each, including empty, in-progress, completed, published, challenged,
and resolved examples.

## Requirements

- macOS with Xcode 26 or newer
- iOS 17.0 or newer for the app target
- No third-party packages or service credentials

## Run locally

```bash
git clone https://github.com/rudijetson/TinkerCue.git
cd TinkerCue
open TinkerCue.xcodeproj
```

Select the `TinkerCue` scheme and an iPhone or iPad simulator, then press
**Run**. To demonstrate the complete loop, start with **Student experience**
and continue into the instructor queue.

## Test

Run all tests with **Product → Test** in Xcode, or run the deterministic unit
suite from Terminal:

```bash
xcodebuild \
  -project TinkerCue.xcodeproj \
  -scheme TinkerCue \
  -destination 'platform=iOS Simulator,name=iPhone 17 Pro' \
  -only-testing:TinkerCueTests \
  test
```

GitHub Actions validates the project, runs the unit suite on an iOS Simulator,
and builds the Mac Catalyst app for every pull request and push to `main`.

## Project structure

```text
TinkerCue/
├── TinkerCue.xcodeproj/       Shared project and TinkerCue scheme
├── TinkerCue/
│   ├── Assets.xcassets/       App icon and color assets
│   ├── Data/                  Fictional cohorts and demonstration records
│   ├── Models/                Submission, rubric, and feedback domains
│   ├── Services/              In-memory store and deterministic triage
│   └── Views/                 Adaptive student and instructor experiences
├── TinkerCueTests/            Domain, triage, rubric, and feedback tests
├── TinkerCueUITests/          End-to-end iPhone and iPad journeys
└── docs/                      Workflow diagrams and repository images
```

The app’s review logic is intentionally separated from its SwiftUI
presentation. `ReviewTriageEngine` is deterministic, `ReviewStore` owns
in-memory state, and instructor-entered rubric and feedback records remain
separate from automated component checks.

## Supporting workflow diagrams

- [`5d-workflow-slide.html`](docs/5d-workflow-slide.html) — 16:9 presentation
  version
- [`5d-workflow.html`](docs/5d-workflow.html) — expanded browser version

## License

TinkerCue is available under the [MIT License](LICENSE).
