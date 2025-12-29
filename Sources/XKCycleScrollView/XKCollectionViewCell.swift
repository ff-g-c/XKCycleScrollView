//
//  XKCollectionViewCell.swift
//  XKCycleScrollView
//
//  Created by i-sens on 2025/12/26.
//

import UIKit

public class XKCollectionViewCell: UICollectionViewCell {
    public override init(frame: CGRect) {
        super.init(frame: frame)
        createUIs()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func createUIs() {
        contentView.addSubview(imageView)
    }
    
    public override func layoutSubviews() {
        super.layoutSubviews()
        imageView.frame = bounds
    }
    
    public lazy var imageView: UIImageView = {
        let lazy = UIImageView(frame: .zero)
        lazy.contentMode = .scaleAspectFill
        lazy.translatesAutoresizingMaskIntoConstraints = false
        return lazy
    }()
}
