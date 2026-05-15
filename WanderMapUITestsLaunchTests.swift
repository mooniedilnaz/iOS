//
//  WanderMapUITestsLaunchTests.swift
//  WanderMapUITests
//
//  Created by Айжан Кулкибаева on 12.05.2026.
//

import XCTest

final class WanderMapUITestsLaunchTests: XCTestCase {
    func testLaunchShowsMainTab() throws {
        let app = XCUIApplication()
        app.launch()
        XCTAssertTrue(app.otherElements["main.tabview"].waitForExistence(timeout: 5))
    }
}
