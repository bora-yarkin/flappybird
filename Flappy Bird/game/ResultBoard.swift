
//
//  ResultBoard.swift
//  FlappyBird
//
//  Created by Brandon Plank on 12/2/19.
//  Modified by ThathcerDev on 3/22/20.
//  Copyright (c) 2016 Brandon Plank. All rights reserved.
//
import SpriteKit
import Network

@MainActor
public class ResultBoard: SKSpriteNode {
    
    override init(texture: SKTexture?, color: UIColor, size: CGSize) {
        super.init(texture: texture, color: color, size: size)
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    convenience init(score: Int) {
        let image = Assets.shared.sprites.textureNamed("scoreboard").then { $0.filteringMode = .nearest }
        self.init(texture: image, color: UIColor.clear, size: image.size())
        
        bestScore.text = "\(ResultBoard.bestScore())"
        bestScoreInside.text = "\(ResultBoard.bestScore())"
        currentScore.text = "0"
        currentScoreInside.text = "0"
        
        addChild(sparkle)
        addChild(currentScore)
        addChild(bestScore)
        addChild(currentScoreInside)
        addChild(bestScoreInside)
        addChild(medal)
        self.score = score
    }
    
    private lazy var currentScore = SKLabelNode(fontNamed: "04b_19").then {
        $0.zPosition = GamezPosition.resultText + 1
        $0.fontSize = 16
        $0.fontColor = SKColor.black
        $0.position = CGPoint(x: frame.midX + 75, y: frame.midY + 7)
    }
    
    private lazy var currentScoreInside = SKLabelNode(fontNamed: "inside").then {
        $0.zPosition = GamezPosition.resultText
        $0.fontSize = 16
        $0.fontColor = SKColor.white
        $0.position = CGPoint(x: frame.midX + 75 - 0.49, y: frame.midY + 7)
    }
    
    private lazy var bestScore = SKLabelNode(fontNamed: "04b_19").then {
        $0.zPosition = GamezPosition.resultText + 1
        $0.fontSize = 16
        $0.fontColor = SKColor.black
        $0.position = CGPoint(x: frame.midX + 75, y: frame.midY - 35)
    }
    
    private lazy var bestScoreInside = SKLabelNode(fontNamed: "inside").then {
        $0.zPosition = GamezPosition.resultText
        $0.fontSize = 16
        $0.fontColor = SKColor.white
        $0.position = CGPoint(x: frame.midX + 75 - 0.49, y: frame.midY - 35)
    }
    
    private lazy var medal = SKSpriteNode().then {
        $0.zPosition = GamezPosition.resultText
        $0.position = CGPoint(x: frame.midX - 64, y: frame.midY - 6)
    }
    
    private lazy var sparkle = SKSpriteNode(texture: Assets.shared.sprites.textureNamed("sparkle")).then {
        $0.setScale(0)
        $0.zPosition = GamezPosition.resultText+1
    }
    
    private let sparkleAction = SKAction.repeatForever(SKAction.sequence([
        SKAction.customAction(withDuration: 0.0) { (node, _) in
            let newX = CGFloat(Float.random(in: -88...(-40)))
            let newY = CGFloat(Float.random(in: -26...15))
            node.run(SKAction.move(to: CGPoint(x: newX, y: newY), duration: 0.0))
        },
        SKAction.scale(to: 0.7, duration: 0.3),
        SKAction.wait(forDuration: 0.5),
        SKAction.scale(to: 0.0, duration: 0.3)
    ]))
    
    var score: Int = 0 {
        didSet {
            #if DEBUG
            print(timeTook)
            #endif

            let targetScore = score
            if canShowScore {
                let previousHighScore = ResultBoard.bestScore()
                if targetScore > previousHighScore {
                    ResultBoard.setBestScore(targetScore)
                }

                currentScore.text = "0"
                currentScoreInside.text = "0"

                Task { @MainActor in
                    let stepDelay = targetScore > 0 ? UInt64(1_500_000_000 / max(1, targetScore)) : 0
                    for i in 0...targetScore {
                        if stepDelay > 0 && i != 0 {
                            try? await Task.sleep(nanoseconds: stepDelay)
                        }
                        currentScore.text = "\(i)"
                        currentScoreInside.text = "\(i)"
                        if i > previousHighScore {
                            bestScore.text = "\(i)"
                            bestScoreInside.text = "\(i)"
                        }
                    }
                }
            }

            if canShowScore {
                let medalTexture = score == 0 ? SKTexture() : (score < (ResultBoard.bestScore() / 2) ? (Assets.shared.sprites.textureNamed("copper-medal")) : (score < ResultBoard.bestScore() ? (SKTexture(imageNamed: "silver-medal")) : (score < (ResultBoard.bestScore() * 2) ? (Assets.shared.sprites.textureNamed("gold-medal")) : (Assets.shared.sprites.textureNamed("platinum-medal")))))
                medal.run(SKAction.setTexture(medalTexture, resize: true))

                sparkle.setScale(0)
                sparkle.removeAllActions()
                if score > 0 {
                    sparkle.run(sparkleAction)
                }
            }
        }
    }
}

public extension ResultBoard {
    class func bestScore() -> Int {
        return UserDefaults.standard.integer(forKey: "bestScore")
    }
    
    class func setBestScore(_ score: Int) {
        UserDefaults.standard.set(score, forKey: "bestScore")
        UserDefaults.standard.synchronize()
    }
}
