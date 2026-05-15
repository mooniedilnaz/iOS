//
//  WanderMapUITests.swift
//  WanderMapUITests
//
//  Created by Айжан Кулкибаева on 12.05.2026.
//

import XCTest

final class WanderMapUITests: XCTestCase {
    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    func testLaunchShowsMainTabImmediately() throws {
        let app = XCUIApplication()
        app.launch()
        XCTAssertTrue(app.otherElements["main.tabview"].waitForExistence(timeout: 5))
    }
}
