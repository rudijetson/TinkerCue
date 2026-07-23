# TinkerCue

TinkerCue is a SwiftUI prototype for weekend robotics instructors who need to organize student lab write-ups before the next class. It reduces administrative sorting while keeping academic decisions with instructors.

The bundled dummy data includes three instructor cohorts—Maria, John, and Sarah—with 24 fictional students each. Use the instructor avatar in the Review tab to switch cohorts.

## Prototype workflow

- Shows the student upload experience for documents, audio, video, and photos.
- Feeds a simulated student upload into the same instructor queue immediately.
- Matches each submission to a roster entry.
- Surfaces missing and late work for follow-up.
- Checks for required components without treating alternate formats as deficient.
- Gives students and instructors the same session brief, learning goals, submission expectations, and rubric language.
- Keeps submission completeness separate from the instructor's assessment of quality.
- Lets instructors open a complete fictional source submission before considering any flag.
- Shows explainable, evidence-linked flags for instructor review.
- Pairs each student answer with its matching rubric criterion so the instructor can read and score without switching screens.
- Gives instructors a five-criterion rubric with teacher-selected ratings and evidence notes; automated checks never prefill it.
- Uses a compact tab workflow on iPhone and a persistent queue-and-review split workspace on iPad and Mac Catalyst.
- Keeps feedback private while it is a draft, shows the instructor an exact student preview, and requires an explicit publish action.
- Freezes the published copy so later instructor edits remain private until they are deliberately republished.
- Lets students acknowledge published feedback or submit a question, context, or challenge for the instructor to resolve.

## Safeguards represented in the build

- Support preferences, language, age, disability, and home technology access are excluded from priority rules.
- Every automated flag includes a visible source, explanation, and evidence.
- Missing work prompts a check-in; it does not imply lack of participation or understanding.
- The sample data is fictional and in-memory. Nothing is sent to an AI service.
- The app clearly labels the work required before connecting real student data.

## Run

1. Open `ReviewReady.xcodeproj` in Xcode.
2. Select an iPhone simulator.
3. Run the `ReviewReady` scheme.

Start at the experience chooser. Select **Student experience** to review the session expectations, attach a sample file, and submit it; **See the teacher experience** continues directly into the instructor’s queue. The instructor workspace has three focused tabs: **Queue**, **Roster**, and **More**. Open a submission to read each student answer beside the corresponding rubric criterion, save the instructor’s assessment, draft feedback, preview the student-facing copy, and explicitly publish it. **Process tour** and **Safeguards** live under More instead of competing with daily instructor tasks.

The deployment target is iOS 17.0. Unit tests cover the deterministic triage rules and can be run with **Product → Test**.

## Project structure

- `Models/ReviewModels.swift` contains people, submissions, queue flags, and instructor decisions.
- `Models/RubricModels.swift` contains assignment expectations, rating definitions, and saved rubric assessments.
- `Models/FeedbackModels.swift` contains the immutable student-facing feedback snapshot and publication rules.
- `Data/SampleData.swift` owns all fictional cohorts, submissions, decisions, and example rubrics.
- `Services/ReviewTriageEngine.swift` performs deterministic queue triage; `ReviewStore.swift` owns in-memory app state.
- `Views/InstructorWorkspaceView.swift` selects the compact or regular-width teacher layout without duplicating business logic.
- `Views/AssignmentBriefView.swift` is the shared student/instructor reference and `StudentSubmissionViewer.swift` displays the fictional source work.
- `Views/ComponentReviewWorkspace.swift` pairs each answer with instructor-owned rubric controls; `FeedbackViews.swift` handles preview, publication, student acknowledgement, and challenges.
