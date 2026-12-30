# SwipeableTabView

A small, dependency-free UIKit component for iOS that combines a horizontal,
scrollable tab bar with swipeable child view controllers. It builds on the idea
of the original two-tab demo, with an independently implemented reusable API.

## Features

- Any number of tabs, including an empty state
- Swipe between pages or tap a tab; select a page programmatically
- Adjustable colors, spacing and underline indicator
- Dynamic Type, selected accessibility trait and Reduce Motion support
- Child view controller containment and rotation-aware paging
- Swift Package Manager support, no external dependencies

## Requirements

iOS 15+; Swift 5.9 / Xcode 15 or newer.

## Installation

In Xcode, choose **File → Add Package Dependencies** and enter:

```
https://github.com/Sagar03111997/SwipeableTabView.git
```

Until a tagged release is available, select the branch containing the package
rather than a version number. Add the `SwipeableTabView` library to your app target.

## Usage

```swift
import UIKit
import SwipeableTabView

let explore = UIViewController()
explore.view.backgroundColor = .systemBackground
let saved = UIViewController()
saved.view.backgroundColor = .secondarySystemBackground

let pager = SwipeableTabViewController(
    tabs: [
        .init("Explore", viewController: explore),
        .init("Saved", viewController: saved)
    ],
    initialIndex: 0,
    appearance: .init(
        selectedColor: .systemIndigo,
        indicatorColor: .systemIndigo
    )
)

pager.onSelectionChanged = { index in
    print("Selected tab:", index)
}
navigationController?.pushViewController(pager, animated: true)
```

Pass distinct view controllers that do not already have a parent. All UI
operations should run on the main actor. Set `onSelectionChanged` to observe
changes; it is not called for initial selection or reselecting the same tab.
Use `selectTab(at:animated:)` to navigate programmatically. Invalid indices
return false; an empty tab list has a nil selection.

For an embedded example, see [ExampleViewController.swift](Examples/ExampleViewController.swift).

## Tests

Run the platform-independent selection tests with `swift test`.
For UIKit integration tests, open Package.swift in Xcode, choose an iOS
simulator, and run Product → Test. CI is configured to run both test suites.

## Repository structure and license

- `Sources/`, `Tests/`, `Examples/`: new reusable package and example.
- `CustomScrollableTabs/`: historical, unchanged UIKit demonstration.
- `LICENSE`: MIT license for the newly written package, tests, example and
  associated documentation only. The historical demonstration is excluded;
  no additional rights to that directory are granted by this license.

Contributions are welcome. Please report reproducible issues and include tests
for changes when practical. Do not include private or proprietary code.
