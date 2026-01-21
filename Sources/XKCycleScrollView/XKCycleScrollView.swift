//
//  XKCycleScrollView.swift
//  XKCycleScrollView
//
//  Created by i-sens on 2025/12/26.
//

import UIKit

public class XKCycleScrollView: UIView {
    
    public override init(frame: CGRect) {
        super.init(frame: frame)
        createUIs()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    public weak var delegate: XKCycleScrollViewDelegate?
    
    lazy var layout: UICollectionViewFlowLayout = {
        let lazy = UICollectionViewFlowLayout()
        lazy.minimumLineSpacing = 0
        lazy.minimumInteritemSpacing = 0
        lazy.scrollDirection = .horizontal
        return lazy
    }()
    
    lazy var collectionView: UICollectionView = {
        let lazy = UICollectionView(frame: .zero, collectionViewLayout: layout)
        lazy.dataSource = self
        lazy.delegate = self
        lazy.translatesAutoresizingMaskIntoConstraints = false
        lazy.register(XKCollectionViewCell.self, forCellWithReuseIdentifier: "XKCollectionViewCell")
        lazy.isPagingEnabled = true
        lazy.backgroundColor = .clear
        lazy.showsHorizontalScrollIndicator = false
        lazy.showsVerticalScrollIndicator = false
        return lazy
    }()
    
    lazy var pageControl: UIPageControl = {
        let lazy = UIPageControl(frame: .zero)
        lazy.translatesAutoresizingMaskIntoConstraints = false
        return lazy
    }()
    
    public var currentPageDotColor: UIColor? {
        didSet {
            pageControl.currentPageIndicatorTintColor = currentPageDotColor
        }
    }
    
    public var pageDotColor: UIColor? {
        didSet {
            pageControl.pageIndicatorTintColor = pageDotColor
        }
    }
    
    public var autoScrollTimeInterval: TimeInterval = 5.0
    
    public var infiniteLoop: Bool = true
    
    public var autoScroll: Bool = true {
        didSet {
            updateAutoScrollState()
        }
    }
    
    public var currentPage: Int = 0
    
    var timer: Timer?
    
    func createUIs() {
        addSubview(collectionView)
        addSubview(pageControl)
        
        NSLayoutConstraint.activate([
            pageControl.heightAnchor.constraint(equalToConstant: 7),
            pageControl.leftAnchor.constraint(equalTo: leftAnchor),
            pageControl.rightAnchor.constraint(equalTo: rightAnchor),
            pageControl.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -12)
        ])
    }
    
    public override func layoutSubviews() {
        super.layoutSubviews()
        collectionView.frame = bounds
        layout.itemSize = bounds.size
        collectionView.setCollectionViewLayout(layout, animated: false)
        
        makeScrollViewScrollToIndex(currentPage)
        
        updateAutoScrollState()
    }
    
    public func makeScrollViewScrollToIndex(_ index: Int) {
        if index < numberOfItems {
            if infiniteLoop {
                collectionView.scrollToItem(at: IndexPath(row: numberOfItems * 2000 + index, section: 0), at: .centeredHorizontally, animated: false)
            } else {
                collectionView.scrollToItem(at: IndexPath(row: index, section: 0), at: .centeredHorizontally, animated: false)
            }
            
            pageControl.numberOfPages = numberOfItems
            pageControl.currentPage = index
        }
    }
    
    // 封装 autoScroll 变化后的业务逻辑
    private func updateAutoScrollState() {
        print("autoScroll 状态更新：\(autoScroll)")
        // 比如：启动/停止自动滚动定时器
        if autoScroll {
            // 启动定时器
            setupTimer()
        } else {
            // 停止定时器
            invalidateTimer()
        }
    }
    
    func setupTimer() {
        invalidateTimer()
        
        let timer = Timer.scheduledTimer(timeInterval: autoScrollTimeInterval, target: self, selector: #selector(automaticScroll), userInfo: nil, repeats: true)
        self.timer = timer
        RunLoop.current.add(timer, forMode: .common)
    }
    
    func invalidateTimer() {
        timer?.invalidate()
        timer = nil
    }
    
    @objc func automaticScroll() {
        if numberOfItems > 0 {
            let targetIndex = cellIndex + 1
            
            collectionView.scrollToItem(at: IndexPath(row: targetIndex, section: 0), at: .centeredHorizontally, animated: true)
        }
    }
    
    public func reloadData() {
        collectionView.reloadData()
    }
}

extension XKCycleScrollView {
    var numberOfItems: Int {
        delegate?.numberOfItems(self) ?? 0
    }
    
    var cellIndex: Int {
         let offsetIndex = (collectionView.contentOffset.x + layout.itemSize.width * 0.5) / layout.itemSize.width
        return max(0, Int(offsetIndex))
    }
    
    func pageControlIndexWithCurrentCellIndex(_ index: Int) -> Int {
        if numberOfItems == 0 {
            return 0
        }

        if infiniteLoop {
            return index % numberOfItems
        } else {
            return index
        }
    }
}

extension XKCycleScrollView: UICollectionViewDataSource {
    public func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        if infiniteLoop {
            return numberOfItems * 9999
        } else {
            return numberOfItems
        }
    }
    
    public func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "XKCollectionViewCell", for: indexPath)
        if let cell2 = cell as? XKCollectionViewCell {
            let index = indexPath.row % numberOfItems
            delegate?.cycleScrollView(self, willDisplay: cell2, forItemAt: index)
        }
        
        return cell
    }
}

extension XKCycleScrollView: UICollectionViewDelegate {
    public func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        let currentPage = pageControlIndexWithCurrentCellIndex(cellIndex)
        delegate?.cycleScrollView(self, didSelectItemAt: currentPage)
    }
    
    public func scrollViewDidScroll(_ scrollView: UIScrollView) {
        if numberOfItems > 0 {
            currentPage = pageControlIndexWithCurrentCellIndex(cellIndex)
            pageControl.currentPage = currentPage
            print("currentPage = \(currentPage), cellIndex = \(cellIndex)")
            
            if infiniteLoop {
                if cellIndex < numberOfItems * 200 {
                    makeScrollViewScrollToIndex(currentPage)
                }
                
                let max = numberOfItems * 9000
                if cellIndex > max {
                    makeScrollViewScrollToIndex(currentPage)
                }
            }
        }
    }
    
    public func scrollViewWillBeginDragging(_ scrollView: UIScrollView) {
        invalidateTimer()
    }
    
    public func scrollViewDidEndDragging(_ scrollView: UIScrollView, willDecelerate decelerate: Bool) {
        updateAutoScrollState()
    }
}
