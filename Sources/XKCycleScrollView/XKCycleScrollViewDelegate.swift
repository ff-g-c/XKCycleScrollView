//
//  XKCycleScrollViewDelegate.swift
//  XKCycleScrollView
//
//  Created by i-sens on 2025/12/26.
//

import UIKit

public protocol XKCycleScrollViewDelegate: AnyObject {
    func numberOfItems(_ cycleScrollView: XKCycleScrollView) -> Int
    func cycleScrollView(_ cycleScrollView: XKCycleScrollView, willDisplay cell: XKCollectionViewCell, forItemAt index: Int)
    func cycleScrollView(_ cycleScrollView: XKCycleScrollView, didSelectItemAt index: Int)
}
