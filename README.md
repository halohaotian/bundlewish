# BundleWish

An offline-first smart shopping wishlist and price-drop alarm for iOS. Track products from any store, keep a price history, and get a clear verdict — buy now, wait, or skip.

## Features

- Wishlist items with price history sparklines
- Decision cards with a buy/wait/skip verdict based on price trend, sale season, and your budget
- Budget ribbon for spend awareness
- Gift mode for tracking gift ideas for others
- Per-item detail pages with notes ("why I want this")
- Deep-link support

## Tech Stack

SwiftUI · Swift 6 · iOS 17+ · XcodeGen

## Getting Started

```bash
xcodegen generate
xcodebuild -project BundleWish.xcodeproj -scheme BundleWish \
  -destination 'platform=iOS Simulator,name=iPhone 17 Pro' build
```

Run tests:

```bash
xcodebuild -project BundleWish.xcodeproj -scheme BundleWish \
  -destination 'platform=iOS Simulator,name=iPhone 17 Pro' test
```
