//
//  UITableViewCell+.swift
//  Swiftly
//
//  Created by 박현수 on 5/18/26.
//  Copyright © 2026 00yhsp. All rights reserved.
//

import UIKit

public extension UITableViewCell {
    static var reuseIdentifier: String { String(describing: Self.self) }
}
