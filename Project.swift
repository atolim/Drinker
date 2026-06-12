import ProjectDescription

let project = Project(
    name: "Drinker",
    targets: [
        .target(
            name: "Drinker",
            destinations: .iOS,
            product: .app,
            bundleId: "com.atolim.Drinker",
            deploymentTargets: .iOS("26.0"),
            infoPlist: .extendingDefault(
                with: [
                    "UILaunchScreen": [
                        "UIColorName": "",
                        "UIImageName": "",
                    ],
                    "CFBundleDisplayName": "오늘 뭐 마시지?",
                    "UIUserInterfaceStyle": "Dark",
                ]
            ),
            sources: ["Drinker/Sources/**"],
            resources: ["Drinker/Resources/**"],
            dependencies: [
                .external(name: "DesignSystem")
            ]
        ),
        .target(
            name: "DrinkerTests",
            destinations: .iOS,
            product: .unitTests,
            bundleId: "com.atolim.DrinkerTests",
            deploymentTargets: .iOS("26.0"),
            sources: ["Drinker/Tests/**"],
            dependencies: [
                .target(name: "Drinker")
            ]
        )
    ]
)
