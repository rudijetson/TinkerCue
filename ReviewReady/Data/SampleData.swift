import Foundation

extension ReviewStore {
    static var preview: ReviewStore {
        let instructors = [
            Instructor(name: "Maria Alvarez", initials: "MA"),
            Instructor(name: "John Brooks", initials: "JB"),
            Instructor(name: "Sarah Chen", initials: "SC")
        ]

        let cohortNames = [
            [
                "Amina Hassan", "Ben Carter", "Camila Reyes", "Daniel Kim",
                "Eli Thompson", "Fatima Noor", "Grace Lee", "Hugo Martinez",
                "Imani Johnson", "Jay Patel", "Kai Williams", "Lena Ortiz",
                "Mateo Silva", "Nora Ahmed", "Owen Murphy", "Priya Shah",
                "Quinn Baker", "Riley Davis", "Sofia Nguyen", "Theo Jackson",
                "Uma Rao", "Victor Garcia", "Willow Evans", "Zane Robinson"
            ],
            [
                "Adrian Cole", "Bella Wong", "Caleb Green", "Deepa Iyer",
                "Ethan Brown", "Farah Ali", "Gabriel Torres", "Hana Park",
                "Isaac Moore", "Jada Wilson", "Kiran Mehta", "Lucia Flores",
                "Malik Scott", "Nina Petrova", "Oscar Diaz", "Paige Miller",
                "Rafael Cruz", "Samira Khan", "Tristan Young", "Valentina Ruiz",
                "Wesley Clark", "Xin Li", "Yasmin El-Sayed", "Zoe Adams"
            ],
            [
                "Aarav Singh", "Brooke Taylor", "Carlos Mendez", "Dalia Ibrahim",
                "Emmett Reed", "Fiona Chen", "Giovanni Rossi", "Harper Lewis",
                "Isaiah King", "Jun Seo", "Keira O’Neill", "Luis Santos",
                "Maya Patel", "Noah Anderson", "Olivia Tran", "Pablo Rivera",
                "Reina Sato", "Sebastian Hill", "Talia Cohen", "Uriel Vega",
                "Vivian Wu", "Wyatt Parker", "Ximena Lopez", "Yusuf Abdalla"
            ]
        ]

        let preferences: [Int: [String]] = [
            0: ["Feedback with a short vocabulary preview", "May respond in English or Arabic"],
            2: ["Written instructions plus diagrams"],
            5: ["Extra processing time for multi-step prompts"],
            7: ["May submit an audio reflection"],
            9: ["Large text and high-contrast handouts"],
            12: ["Pairs verbal explanations with sketches"],
            14: ["May submit a photo of handwritten notes"],
            18: ["Feedback in plain language with examples"],
            22: ["Offline copy of materials for home use"]
        ]

        let dueDate = Calendar.current.date(
            bySettingHour: 18,
            minute: 0,
            second: 0,
            of: Date()
        ) ?? Date()

        let cohorts = Dictionary(uniqueKeysWithValues: instructors.enumerated().map { cohortIndex, instructor in
            let students = cohortNames[cohortIndex].enumerated().map { index, name in
                Student(
                    displayName: name,
                    age: 11 + ((index + cohortIndex) % 7),
                    supportPreferences: preferences[index] ?? []
                )
            }
            let submissions = students.enumerated().map { index, student in
                makeSubmission(student: student, index: index, dueDate: dueDate)
            }
            return (instructor.id, submissions)
        })

        let submissions = cohorts[instructors[0].id] ?? []

        var graceRubric = RubricAssessment()
        graceRubric.setRating(.meetsExpectations, for: .question)
        graceRubric.setEvidenceNote(
            "The opening paragraph defines the stopping behavior and a safe distance from the wall.",
            for: .question
        )
        graceRubric.setRating(.meetsExpectations, for: .design)
        graceRubric.setEvidenceNote(
            "The diagram and build notes explain the front sensor placement.",
            for: .design
        )
        graceRubric.setRating(.meetsExpectations, for: .codeOrBuild)
        graceRubric.setEvidenceNote(
            "The conditional logic connects the 25 cm threshold to stopping and turning.",
            for: .codeOrBuild
        )
        graceRubric.setRating(.extendsUnderstanding, for: .evidence)
        graceRubric.setEvidenceNote(
            "Three test runs compare thresholds and explain why the final setting was retained.",
            for: .evidence
        )
        graceRubric.setRating(.meetsExpectations, for: .reflection)
        graceRubric.setEvidenceNote(
            "The reflection uses the test table to identify a useful next change.",
            for: .reflection
        )

        var imaniRubric = RubricAssessment()
        imaniRubric.setRating(.developing, for: .question)
        imaniRubric.setEvidenceNote(
            "The goal is present, but the success measure needs clarification.",
            for: .question
        )
        imaniRubric.setRating(.meetsExpectations, for: .design)
        imaniRubric.setEvidenceNote(
            "The sketch and verbal explanation identify the major design choices.",
            for: .design
        )

        let graceNote = "Clear testing notes. Your three trials make the threshold change easy to follow. Be ready to demonstrate the sensor calibration step next session."
        let imaniNote = "Your design explanation is clear. Before the motor-control extension, let’s clarify how you measured success and review the test results in your final diagram."

        let gracePublishedFeedback = PublishedFeedback(
            instructorName: instructors[0].name,
            decisionState: .ready,
            message: graceNote,
            rubricAssessment: graceRubric,
            publishedAt: Calendar.current.date(byAdding: .hour, value: 2, to: dueDate) ?? dueDate
        )
        let imaniPublishedFeedback = PublishedFeedback(
            instructorName: instructors[0].name,
            decisionState: .followUp,
            message: imaniNote,
            rubricAssessment: imaniRubric,
            publishedAt: Calendar.current.date(byAdding: .hour, value: 3, to: dueDate) ?? dueDate
        )

        var decisions: [UUID: InstructorDecision] = [:]
        decisions[submissions[6].id] = InstructorDecision(
            state: .ready,
            note: graceNote,
            rubricAssessment: graceRubric,
            challenge: .none,
            publishedFeedback: gracePublishedFeedback
        )
        decisions[submissions[8].id] = InstructorDecision(
            state: .followUp,
            note: imaniNote,
            rubricAssessment: imaniRubric,
            challenge: .submitted(note: "I included my test results in the final diagram."),
            publishedFeedback: imaniPublishedFeedback
        )

        return ReviewStore(
            instructors: instructors,
            selectedInstructor: instructors[0],
            submissions: submissions,
            submissionsByInstructor: cohorts,
            decisions: decisions
        )
    }

    private static func makeSubmission(
        student: Student,
        index: Int,
        dueDate: Date
    ) -> LabSubmission {
        let missing = index >= 21
        let late = index == 3 || index == 15
        let timing: SubmissionTiming = missing ? .notSubmitted : (late ? .late : .onTime)
        let submittedAt: Date? = missing
            ? nil
            : Calendar.current.date(byAdding: .minute, value: late ? 95 : -(35 + index * 7), to: dueDate)

        var components = ComponentKind.allCases.map {
            ComponentResult(kind: $0, check: .found)
        }

        if index == 1 || index == 10 {
            components = components.map {
                $0.kind == .reflection
                    ? ComponentResult(kind: $0.kind, check: .notDetected)
                    : $0
            }
        }

        if index == 2 {
            components = components.map {
                $0.kind == .evidence
                    ? ComponentResult(
                        kind: $0.kind,
                        check: .needsInstructorCheck(reason: "Evidence may be in the linked video."))
                    : $0
            }
        }

        if index == 14 {
            components = components.map {
                $0.kind == .design
                    ? ComponentResult(
                        kind: $0.kind,
                        check: .needsInstructorCheck(reason: "Design is a photo of handwritten notes."))
                    : $0
            }
        }

        if missing { components = [] }

        let conceptSignals: [ConceptSignal]
        switch index {
        case 0:
            conceptSignals = [
                ConceptSignal(
                    concept: "sensor thresholds",
                    observation: "The reflection describes a sensor value as always either 0 or 100, while the recorded test values vary.",
                    needsConversation: true
                )
            ]
        case 7:
            conceptSignals = [
                ConceptSignal(
                    concept: "loop conditions",
                    observation: "The explanation may swap the roles of the condition and the repeated action.",
                    needsConversation: true
                )
            ]
        case 18:
            conceptSignals = [
                ConceptSignal(
                    concept: "controlled testing",
                    observation: "Two variables appear to change between test runs, so the conclusion may need another trial.",
                    needsConversation: true
                )
            ]
        default:
            conceptSignals = []
        }

        let excerpts = [
            "We changed the distance until the robot stopped before the wall. The readings were different each time, so we tested again.",
            "My partner held the track steady while I changed the motor speed. Our second build turned more consistently.",
            "The video shows three runs. I narrated what changed after the first run and why we moved the sensor.",
            "The loop checks the sensor and repeats the turn until the line is found again."
        ]

        let excerpt: String
        switch index {
        case 0:
            excerpt = "I thought of the sensor as 0 when something blocks it and 100 when the path is clear. Our test table recorded 18, 42, and 67 centimeters, so I want to understand how those readings connect to the values in my explanation."
        case 7:
            excerpt = "I wrote that the turn command was the loop condition and that the sensor comparison was the action being repeated."
        case 18:
            excerpt = "The robot stopped sooner in the second run after we increased its speed and moved the sensor forward. I think the new sensor position made it stop sooner."
        default:
            excerpt = excerpts[index % excerpts.count]
        }

        return LabSubmission(
            student: student,
            assignmentTitle: "Obstacle-Avoidance Lab",
            submittedAt: submittedAt,
            timing: timing,
            rosterMatched: index != 4,
            components: components,
            conceptSignals: conceptSignals,
            excerpt: missing ? nil : excerpt
        )
    }
}
