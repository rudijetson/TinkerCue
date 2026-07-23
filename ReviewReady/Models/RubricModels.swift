import Foundation

struct RubricCriterionDefinition: Identifiable, Hashable, Sendable {
    let component: ComponentKind
    let expectation: String

    var id: ComponentKind { component }
}

struct AssignmentBrief: Hashable, Sendable {
    let sessionTitle: String
    let assignmentTitle: String
    let overview: String
    let studentTask: String
    let learningGoals: [String]
    let keyConcepts: [String]
    let rubricCriteria: [RubricCriterionDefinition]

    static let obstacleAvoidance = AssignmentBrief(
        sessionTitle: "Session 4 · Sensors and Decisions",
        assignmentTitle: "Obstacle-Avoidance Lab",
        overview: "Students use distance-sensor input and conditional logic to make a robot respond safely to an obstacle.",
        studentTask: "Build and test a robot that detects an obstacle, stops or turns before contact, and explain how testing informed the final design.",
        learningGoals: [
            "Connect raw sensor readings to a useful stopping threshold",
            "Use conditional logic to control the robot’s response",
            "Run controlled tests and use evidence to improve the design"
        ],
        keyConcepts: [
            "Sensor thresholds",
            "Conditional logic",
            "Controlled testing",
            "Evidence-based reflection"
        ],
        rubricCriteria: [
            RubricCriterionDefinition(
                component: .question,
                expectation: "States the problem, intended behavior, and a clear measure of success."
            ),
            RubricCriterionDefinition(
                component: .design,
                expectation: "Explains the design approach and why important choices were made."
            ),
            RubricCriterionDefinition(
                component: .codeOrBuild,
                expectation: "Describes the key code logic or construction decisions used in the solution."
            ),
            RubricCriterionDefinition(
                component: .evidence,
                expectation: "Records multiple test results and connects changes to observed outcomes."
            ),
            RubricCriterionDefinition(
                component: .reflection,
                expectation: "Uses evidence to explain what worked and what should change next."
            )
        ]
    )
}

enum RubricRating: String, CaseIterable, Identifiable, Hashable, Sendable {
    case gettingStarted
    case developing
    case meetsExpectations
    case extendsUnderstanding

    var id: Self { self }

    var label: String {
        switch self {
        case .gettingStarted: "Getting started"
        case .developing: "Developing"
        case .meetsExpectations: "Meets expectations"
        case .extendsUnderstanding: "Extends understanding"
        }
    }

    var guidance: String {
        switch self {
        case .gettingStarted:
            "Shows an early attempt and needs substantial support with this criterion."
        case .developing:
            "Shows partial understanding, but the idea or evidence is not yet consistent."
        case .meetsExpectations:
            "Fulfills the criterion with relevant reasoning or evidence."
        case .extendsUnderstanding:
            "Goes beyond the criterion through strong reasoning, iteration, or transfer."
        }
    }
}

struct RubricCriterionAssessment: Identifiable, Hashable, Sendable {
    let component: ComponentKind
    var rating: RubricRating?
    var evidenceNote: String

    var id: ComponentKind { component }

    init(
        component: ComponentKind,
        rating: RubricRating? = nil,
        evidenceNote: String = ""
    ) {
        self.component = component
        self.rating = rating
        self.evidenceNote = evidenceNote
    }
}

struct RubricAssessment: Hashable, Sendable {
    private(set) var criteria: [RubricCriterionAssessment]

    init(criteria: [RubricCriterionAssessment]? = nil) {
        self.criteria = criteria ?? ComponentKind.allCases.map {
            RubricCriterionAssessment(component: $0)
        }
    }

    var completedCount: Int {
        criteria.lazy.filter { $0.rating != nil }.count
    }

    var totalCount: Int {
        ComponentKind.allCases.count
    }

    var isComplete: Bool {
        completedCount == totalCount
    }

    func criterion(for component: ComponentKind) -> RubricCriterionAssessment {
        criteria.first(where: { $0.component == component })
            ?? RubricCriterionAssessment(component: component)
    }

    mutating func setRating(_ rating: RubricRating?, for component: ComponentKind) {
        update(component) { $0.rating = rating }
    }

    mutating func setEvidenceNote(_ note: String, for component: ComponentKind) {
        update(component) { $0.evidenceNote = note }
    }

    private mutating func update(
        _ component: ComponentKind,
        change: (inout RubricCriterionAssessment) -> Void
    ) {
        if let index = criteria.firstIndex(where: { $0.component == component }) {
            change(&criteria[index])
        } else {
            var criterion = RubricCriterionAssessment(component: component)
            change(&criterion)
            criteria.append(criterion)
        }
    }
}
