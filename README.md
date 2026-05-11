# swiftly-ios

Swiftly iOS is generated with Tuist. Do not edit generated `.xcodeproj` or `.xcworkspace` files directly.

## Open the Project

From the repository root:

```sh
mise install
mise exec -- tuist install
mise exec -- tuist generate
open Swiftly.xcworkspace
```

If your shell has mise activated, `tuist install` and `tuist generate` also work directly.

## Xcode Navigator

In Xcode, open the Project navigator with `Cmd+1`, then expand:

```text
Swiftly.xcodeproj
└── Project
    └── Projects
        ├── App
        ├── CoreDomain
        ├── CoreNetwork
        ├── Feed
        ├── FeedExample
        ├── FeedInterface
        ├── FeedTesting
        └── FeedTests
```

The generated Xcode project intentionally nests source files under `Project > Projects`.

## Common Fix

If Xcode looks empty or stale, quit Xcode and regenerate:

```sh
rm -rf Swiftly.xcworkspace Swiftly.xcodeproj Derived DerivedData
mise exec -- tuist generate
open Swiftly.xcworkspace
```
