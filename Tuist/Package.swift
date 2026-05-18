// swift-tools-version: 5.9

import PackageDescription

#if TUIST
import ProjectDescription

let packageSettings = PackageSettings(
    productTypes: [
        "RIBs": .framework,
        "ReactorKit": .framework,
        "RxSwift": .framework,
        "RxCocoa": .framework,
        "RxRelay": .framework,
        "RxTest": .framework,
        "Kingfisher": .framework
    ]
)
#endif

let package = Package(
    name: "SwiftlyDependencies",
    dependencies: [
        .package(url: "https://github.com/uber/RIBs-iOS.git", from: "1.0.0"),
        .package(url: "https://github.com/ReactorKit/ReactorKit.git", from: "3.2.0"),
        .package(url: "https://github.com/ReactiveX/RxSwift.git", from: "6.10.2"),
        .package(url: "https://github.com/00yhsp/Loggable.git", from: "1.2.1"),
        .package(url: "https://github.com/onevcat/Kingfisher.git", from: "8.6.1")
    ]
)
