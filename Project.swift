import ProjectDescription

let deploymentTargets: DeploymentTargets = .iOS("18.0")
let bundlePrefix = "com.00yhsp.Swiftly"
let appTargetSettings: Settings = .settings(
    configurations: [
        .debug(name: "Debug", xcconfig: "Configurations/Debug.xcconfig"),
        .release(name: "Release", xcconfig: "Configurations/Release.xcconfig")
    ]
)

let project = Project(
    name: "Swiftly",
    organizationName: "00yhsp",
    settings: .settings(base: [
        "SWIFT_VERSION": "6.0",
        "IPHONEOS_DEPLOYMENT_TARGET": "18.0",
        "MARKETING_VERSION": "1.0",
        "CURRENT_PROJECT_VERSION": "1",
        "ENABLE_USER_SCRIPT_SANDBOXING": "YES"
    ]),
    targets: [
        appTarget(
            name: "Swiftly",
            bundleId: bundlePrefix,
            infoPlist: "Projects/App/Support/Info.plist",
            sources: ["Projects/App/Sources/**"],
            resources: ["Projects/App/Resources/**"],
            dependencies: [
                .target(name: "CoreNetwork"),
                .target(name: "Feed"),
                .target(name: "FeedInterface"),
                .target(name: "Shared"),
                .external(name: "RIBs"),
                .external(name: "Loggable")
            ]
        ),
        appTarget(
            name: "FeedExample",
            bundleId: "\(bundlePrefix).FeedExample",
            infoPlist: "Projects/FeedExample/Support/Info.plist",
            sources: ["Projects/FeedExample/Sources/**"],
            resources: ["Projects/FeedExample/Resources/**"],
            dependencies: [
                .target(name: "CoreNetwork"),
                .target(name: "Feed"),
                .target(name: "FeedInterface"),
                .external(name: "RIBs")
            ]
        ),
        frameworkTarget(
            name: "Shared"
        ),
        frameworkTarget(
            name: "DesignSystem",
            dependencies: [
                .target(name: "Shared"),
                .external(name: "Kingfisher")
            ]
        ),
        frameworkTarget(
            name: "CoreDomain"
        ),
        frameworkTarget(
            name: "CoreNetwork"
        ),
        frameworkTarget(
            name: "CoreStorage"
        ),
        frameworkTarget(
            name: "FeedInterface",
            dependencies: [
                .target(name: "CoreNetwork"),
                .external(name: "RIBs")
            ]
        ),
        frameworkTarget(
            name: "Feed",
            dependencies: [
                .target(name: "CoreNetwork"),
                .target(name: "DesignSystem"),
                .target(name: "FeedInterface"),
                .external(name: "RIBs"),
                .external(name: "ReactorKit"),
                .external(name: "RxSwift")
            ]
        ),
        frameworkTarget(
            name: "FeedTesting",
            dependencies: [
                .target(name: "FeedInterface")
            ]
        ),
        testTarget(
            name: "FeedTests",
            dependencies: [
                .target(name: "Feed"),
                .target(name: "FeedTesting"),
                .external(name: "RxSwift"),
                .external(name: "RxTest")
            ]
        )
    ],
    schemes: [
        .scheme(
            name: "Swiftly",
            shared: true,
            buildAction: .buildAction(targets: ["Swiftly"]),
            testAction: .targets(["FeedTests"]),
            runAction: .runAction(executable: "Swiftly")
        ),
        .scheme(
            name: "FeedExample",
            shared: true,
            buildAction: .buildAction(targets: ["FeedExample"]),
            testAction: .targets(["FeedTests"]),
            runAction: .runAction(executable: "FeedExample")
        )
    ]
)

func appTarget(
    name: String,
    bundleId: String,
    infoPlist: Path,
    sources: SourceFilesList,
    resources: ResourceFileElements,
    dependencies: [TargetDependency]
) -> Target {
    .target(
        name: name,
        destinations: .iOS,
        product: .app,
        bundleId: bundleId,
        deploymentTargets: deploymentTargets,
        infoPlist: .file(path: infoPlist),
        sources: sources,
        resources: resources,
        dependencies: dependencies,
        settings: appTargetSettings
    )
}

func frameworkTarget(
    name: String,
    dependencies: [TargetDependency] = []
) -> Target {
    .target(
        name: name,
        destinations: .iOS,
        product: .framework,
        bundleId: "\(bundlePrefix).\(name)",
        deploymentTargets: deploymentTargets,
        infoPlist: .default,
        sources: ["Projects/\(name)/Sources/**"],
        dependencies: dependencies
    )
}

func testTarget(
    name: String,
    dependencies: [TargetDependency]
) -> Target {
    .target(
        name: name,
        destinations: .iOS,
        product: .unitTests,
        bundleId: "\(bundlePrefix).\(name)",
        deploymentTargets: deploymentTargets,
        infoPlist: .default,
        sources: ["Projects/\(name)/Sources/**"],
        dependencies: dependencies
    )
}
