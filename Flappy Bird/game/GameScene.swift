//
//  GameScene.swift
//  FlappyBird
//
//  Created by Brandon Plank on 12/2/19.
//  Modified by Thatcher Clough on 4/1/20.
//  Copyright (c) 2020 Brandon Plank. All rights reserved.
//

import AVFoundation
import SpriteKit

extension SKTexture {
    var width: CGFloat { size().width }
    var height: CGFloat { size().height }
}

extension SKNode {
    var width: CGFloat { frame.width }
    var height: CGFloat { frame.height }
}

struct PhysicsCatagory {
    static let bird: UInt32 = 0x1 << 0
    static let land: UInt32 = 0x1 << 1
    static let pipe: UInt32 = 0x1 << 2
    static let score: UInt32 = 0x1 << 3
}

struct GamezPosition {
    static let sky: CGFloat = -3
    static let pipe: CGFloat = -2
    static let bird: CGFloat = -1
    static let land: CGFloat = 0
    static let score: CGFloat = 1
    static let result: CGFloat = 2
    static let resultText: CGFloat = 3
}

@MainActor
public final class screenData {
    static let shared = screenData()
    var height: CGFloat = 0.0
    var width: CGFloat = 0.0
    private init() { }
}

@MainActor var canShowScore = true
@MainActor var timeTook: Double = 0.0
@MainActor var rosesCounter = 0
@MainActor var hasRanFor1time = false

@MainActor
class GameScene: SKScene {
    
    static let shared = GameScene()
    static let width = GameScene().width
    static let height = GameScene().height
    
    let impact = UIImpactFeedbackGenerator()
    
    let flapAction = SKAction.playSoundFileNamed("sounds/sfx_wing.caf", waitForCompletion: false)
    let dieAction = SKAction.playSoundFileNamed("sounds/sfx_die.caf", waitForCompletion: false)
    let pointAction = SKAction.playSoundFileNamed("sounds/sfx_point.wav", waitForCompletion: false)
    let hitAction = SKAction.playSoundFileNamed("sounds/sfx_hit.caf", waitForCompletion: false)
    let swooshAction = SKAction.playSoundFileNamed("sounds/sfx_swooshing.caf", waitForCompletion: false)
    
    let atlas = Assets.shared.sprites
    
    var birdTextures = [SKTexture(), SKTexture(), SKTexture()]
    var skyNodes = [SKSpriteNode]()
    
    
    let pipeTextureUp = Assets.shared.sprites.textureNamed("PipeUp")
    let pipeTextureDown = Assets.shared.sprites.textureNamed("PipeDown")
    let groundTexture = Assets.shared.sprites.textureNamed("land")
    let gameoverTexture = Assets.shared.sprites.textureNamed("gameover")
    let flappybirdTexture = Assets.shared.sprites.textureNamed("flappybird")
    let getreadyTexture = Assets.shared.sprites.textureNamed("get-ready")
    let taptapTexture = Assets.shared.sprites.textureNamed("taptap")
    let defaultBirdTexture = Assets.shared.sprites.textureNamed("yellow-bird-1")
    let flappyplayButtonTexture = Assets.shared.sprites.textureNamed("flappyplay")
    let dayTexture = Assets.shared.sprites.textureNamed("day-sky")
    let nightTexture = Assets.shared.sprites.textureNamed("night-sky")
    
    
    
    var verticalPipeGap: CGFloat = 130.0
    var moving = SKNode()
    var pipes = SKNode()
    
    var score = 0 {
        didSet { scoreLabelNode.text = String(score); scoreLabelNodeInside.text = String(score) }
    }
    
    var playSounds = true
    var haptics = true
    var adaptiveBackground = true
    
    var firstTouch = false
    var playFlapSound = false
    var afterGameOver = false
    var gameOverDisplayed = false
    var hitGround = false
    static var hitButton = true
    
    var time: Double = 0.0
    
    
    let notification = UINotificationFeedbackGenerator()
    
    lazy var scoreLabelNode = SKLabelNode(fontNamed: "04b_19").then {
        $0.fontColor = SKColor.black
        $0.fontSize = 50
        $0.position = CGPoint(x: width / 2, y: 3 * height / 4)
        $0.zPosition = GamezPosition.score + 1
    }
    lazy var scoreLabelNodeInside = SKLabelNode(fontNamed: "inside").then {
        $0.fontColor = SKColor.white
        $0.fontSize = 50
        $0.position = CGPoint(x: width / 2 - 1.5, y: 3 * height / 4)
        $0.zPosition = GamezPosition.score
    }
    
    lazy var gameover = SKSpriteNode(texture: gameoverTexture.then { $0.filteringMode = .nearest }).then {
        $0.setScale(1.5)
        $0.zPosition = GamezPosition.score
        $0.position = CGPoint(x: width / 2, y: (height / 2) + 210)
    }
    
    lazy var flappybird = SKSpriteNode(texture: flappybirdTexture.then { $0.filteringMode = .nearest }).then {
        $0.setScale(1.5)
        $0.zPosition = GamezPosition.score
        $0.position = CGPoint(x: width / 2, y: (height / 2) + 200)
    }
    
    lazy var getReady = SKSpriteNode(texture: getreadyTexture.then { $0.filteringMode = .nearest }).then { $0.setScale(1.2)
        $0.position = CGPoint(x: width / 2, y: (height / 2) + 130)
    }
    
    lazy var taptap = SKSpriteNode(texture: taptapTexture.then { $0.filteringMode = .nearest }).then {
        $0.setScale(1.5)
        $0.position = CGPoint(x: width / 2, y: height / 2)
    }
    
    lazy var resultNode = ResultBoard(score: score).then {
        $0.zPosition = GamezPosition.result
        $0.position = CGPoint(x: width / 2, y: (height / 2) + 75)
    }
    
    lazy var bird = SKSpriteNode(texture: defaultBirdTexture.then { $0.filteringMode = .nearest }).then {
        $0.setScale(1.5)
        $0.zPosition = GamezPosition.bird
        $0.position = CGPoint(x: (width / 2), y: (height / 2) + 75)
        $0.physicsBody = SKPhysicsBody(circleOfRadius: $0.height / 2.0).then {
            $0.isDynamic = false
            $0.categoryBitMask = PhysicsCatagory.bird
            $0.collisionBitMask = PhysicsCatagory.land | PhysicsCatagory.pipe
            $0.contactTestBitMask = PhysicsCatagory.land | PhysicsCatagory.pipe
        }
    }
    
    let floatUpAndDown = SKAction.sequence([
        SKAction.moveBy(x: 0, y: 35, duration: 1.0),
        SKAction.moveBy(x: 0, y: -35, duration: 1.0)
    ])
    
    func setRandomBirdTextures() {
        let rand = Float.random(in: 0 ..< 1)
        for n in 0...2 {
            if rand < 0.33 {
                birdTextures[n] = Assets.shared.sprites.textureNamed("yellow-bird-\(n + 1)").then { $0.filteringMode = .nearest }
            } else if rand < 0.66 {
                birdTextures[n] = Assets.shared.sprites.textureNamed("red-bird-\(n + 1)").then { $0.filteringMode = .nearest }
            } else {
                birdTextures[n] = Assets.shared.sprites.textureNamed("blue-bird-\(n + 1)").then { $0.filteringMode = .nearest }
            }
        }
        let anim = SKAction.animate(with: [birdTextures[0], birdTextures[1], birdTextures[2], birdTextures[1]], timePerFrame: 0.1)
        bird.run(SKAction.repeatForever(anim))
    }
    
    lazy var ground = SKNode().then {
        $0.position = CGPoint(x: 0, y: groundTexture.height)
        $0.zPosition = GamezPosition.land
        $0.physicsBody = SKPhysicsBody(rectangleOf: CGSize(width: width, height: groundTexture.height * 2.0)).then {
            $0.isDynamic = false
            $0.categoryBitMask = PhysicsCatagory.land
        }
    }
    
    lazy var playButton = SKSpriteNode(texture: flappyplayButtonTexture.then { $0.filteringMode = .nearest }).then {
        $0.name = "play"
        $0.setScale(1.2)
        $0.position = CGPoint(x: (width / 2), y: (height / 2) - 115)
    }
    
    func setGravityAndPhysics() {
        physicsWorld.gravity = CGVector(dx: 0.0, dy: -12.0)
        physicsWorld.contactDelegate = self
    }
    
    func setGroundMoving() {
        let groundWidth = groundTexture.width * 2.0
        let moveGroundSprite = SKAction.moveBy(x: CGFloat(-groundWidth), y: 0, duration: TimeInterval(0.005 * groundWidth))
        let resetGroundSprite = SKAction.moveBy(x: groundWidth, y: 0, duration: 0.0)
        let moveGroundSpritesForever = SKAction.repeatForever(SKAction.sequence([moveGroundSprite, resetGroundSprite]))
        for i in 0..<2 + Int(width / groundWidth) {
            moving.addChild(SKSpriteNode(texture: groundTexture).then {
                $0.setScale(2.0)
                $0.position = CGPoint(x: CGFloat(i) * ($0.width - 1), y: $0.height / 2.0)
                $0.run(moveGroundSpritesForever)
            })
        }
    }
    
    func setRandomSkyTexture() {
        let rand = Float.random(in: 0 ..< 1)
        var skyTexture = rand < 0.5 ? nightTexture : dayTexture
        
        if #available(iOS 12.0, *) {
            if(adaptiveBackground && self.view?.traitCollection.userInterfaceStyle == .dark){
                skyTexture = nightTexture
            } else if(adaptiveBackground && self.view?.traitCollection.userInterfaceStyle == .light){
                skyTexture = dayTexture
            }
        }
        
        let skyWidth = skyTexture.width * 1.5
        let moveSkySprite = SKAction.moveBy(x: -skyWidth, y: 0, duration: TimeInterval(0.1 * skyWidth))
        let resetSkySprite = SKAction.moveBy(x: skyWidth, y: 0, duration: 0.0)
        let moveSkySpritesForever = SKAction.repeatForever(SKAction.sequence([moveSkySprite, resetSkySprite]))
        for i in 0..<2 + Int(width / skyWidth) {
            let spriteNode = SKSpriteNode(texture: skyTexture).then {
                $0.setScale(1.5)
                $0.zPosition = GamezPosition.sky
                $0.position = CGPoint(x: CGFloat(i) * ($0.width - 1), y: $0.height / 3.5 + groundTexture.height * 2.0)
                $0.run(moveSkySpritesForever)
            }
            if skyNodes.count < 2 + Int(width / skyWidth) {
                skyNodes.append(spriteNode)
            } else {
                skyNodes[i].removeFromParent()
                skyNodes[i] = spriteNode
            }
            moving.addChild(spriteNode)
        }
    }
    
    func spawnPipesForever() {
        let spawn = SKAction.run(spawnPipes)
        let delay = SKAction.wait(forDuration: 1.0)
        let spawnThenDelay = SKAction.sequence([spawn, delay])
        run(SKAction.repeatForever(spawnThenDelay))
    }
    
    var hasRan = false
    
    private func spawnPipes() {
        let height = UInt32(self.height / 4)
        let y = CGFloat(arc4random_uniform(height) + height)
        let pipeDown = SKSpriteNode(texture: pipeTextureDown).then {
            $0.setScale(2.0)
            $0.position = CGPoint(x: 0.0, y: y + $0.height + verticalPipeGap)
            $0.physicsBody = SKPhysicsBody(rectangleOf: $0.size).then {
                $0.isDynamic = false
                $0.categoryBitMask = PhysicsCatagory.pipe
                $0.contactTestBitMask = PhysicsCatagory.bird
            }
        }
        let pipeUp = SKSpriteNode(texture: pipeTextureUp).then {
            $0.setScale(2.0)
            $0.position = CGPoint(x: 0.0, y: y)
            $0.physicsBody = SKPhysicsBody(rectangleOf: $0.size).then {
                $0.isDynamic = false
                $0.categoryBitMask = PhysicsCatagory.pipe
                $0.contactTestBitMask = PhysicsCatagory.bird
            }
        }
        let contactNode = SKNode().then {
            $0.position = CGPoint(x: pipeDown.width - 70 + bird.width / 2, y: (self.height / 2) + 400)
            let size = CGSize(width: pipeUp.width, height: self.height)
            $0.physicsBody = SKPhysicsBody(rectangleOf: size).then {
                $0.isDynamic = false
                $0.categoryBitMask = PhysicsCatagory.score
                $0.contactTestBitMask = PhysicsCatagory.bird
            }
        }
        
        // the pipes move actions
        let distanceToMove = (width + 2.0 * pipeTextureUp.width) + 25
        let movePipes = SKAction.moveBy(x: -distanceToMove, y: 0.0, duration: TimeInterval(0.005 * distanceToMove))
        let removePipes = SKAction.removeFromParent()
        let movePipesAndRemove = SKAction.sequence([movePipes, removePipes])
        
        pipes.addChild(SKNode().then {
            $0.position = CGPoint(x: width + pipeTextureUp.width * 2, y: -352) // Pipe diff
            $0.zPosition = GamezPosition.pipe
            $0.addChild(pipeDown)
            $0.addChild(pipeUp)
            $0.addChild(contactNode)
            $0.run(movePipesAndRemove)
        })
    }
    
    override func didMove(to view: SKView) {
        playSounds = true
        haptics = true
        adaptiveBackground = true
        screenData.shared.height = height
        screenData.shared.width = width
        setGravityAndPhysics()
        setGroundMoving()
        setRandomSkyTexture()
        setRandomBirdTextures()
        spawnPipesForever()
        
        addChild(moving)
        moving.addChild(pipes)
        addChild(flappybird)
        addChild(bird)
        addChild(ground)
        addChild(playButton)
        
        score = 0
        moving.speed = 1
        bird.speed = 1
        pipes.setScale(0)
        bird.run(SKAction.repeatForever(floatUpAndDown), withKey: "float")
        
    }
    
    override func touchesBegan(_ touches: Set<UITouch>?, with event: UIEvent?) {
        let touch = touches?.first
        let touchedNodeName = atPoint(touch?.location(in: self) ?? CGPoint(x: 0, y: 0)).name
        
        if touchedNodeName == "play" && !GameScene.hitButton {
            GameScene.hitButton = true
            run(SKAction.sequence([
                SKAction.run { self.playSound(sound: self.swooshAction) },
                SKAction.run { self.playButton.setScale(1.15) },
                SKAction.wait(forDuration: 0.1),
                SKAction.run{if(self.haptics) {self.impact.impactOccurred()}},
                SKAction.run { self.playButton.setScale(1.2) },
                SKAction.run{self.flashScreen(color: UIColor.black, fadeInDuration: 0.25, peakAlpha: 1.0, fadeOutDuration: 0.25)},
                SKAction.wait(forDuration: 0.25)
            ]),
                completion: {
                    if self.afterGameOver {
                        self.resetScene()
                        self.afterGameOver = false
                    } else {
                        if self.bird.parent == nil {
                            self.addChild(self.bird)
                        }
                        self.flappybird.removeFromParent()
                        self.bird.removeAction(forKey: "float")
                        self.addChild(self.taptap)
                        self.addChild(self.getReady)
                        self.addChild(self.scoreLabelNode)
                        self.addChild(self.scoreLabelNodeInside)
                        self.bird.position = CGPoint(x: self.width / 2.5, y: self.height / 2)
                    }
                    self.bird.run(SKAction.repeatForever(self.floatUpAndDown), withKey: "float")
                    self.playButton.removeFromParent()
                    GameScene.hitButton = false
                    self.firstTouch = true
            }
            )
        } else if firstTouch {
            time = CFAbsoluteTimeGetCurrent()
            bird.removeAction(forKey: "float")
            taptap.run(SKAction.sequence([
                SKAction.scale(to: 0.0, duration: 0.1),
                SKAction.removeFromParent(),
                SKAction.scale(to: 1.5, duration: 0.0)
            ]))
            
            getReady.run(SKAction.sequence([
                SKAction.scale(to: 0.0, duration: 0.1),
                SKAction.removeFromParent(),
                SKAction.scale(to: 1.2, duration: 0.0)
            ]))
            pipes.setScale(1)
            
            bird.physicsBody?.isDynamic = true
            firstTouch = false
            playFlapSound = true
        }
        
        if playFlapSound {
            playSound(sound: flapAction)
        }
        touchAction()
    }
    
    public func keyboardFlapp() {
        touchesBegan(nil, with: nil)
    }
    
    override func update(_ currentTime: TimeInterval) {
        if hitGround { return }
        
        let birdRotation = bird.physicsBody!.velocity.dy * (bird.physicsBody!.velocity.dy < 0.4 ? 0.003 : 0.001)
        bird.run(SKAction.rotate(toAngle: min(max(-1.57, birdRotation), 0.6), duration: 0.08))
        if birdRotation < -0.7 {
            bird.speed = 2
        } else {
            bird.speed = 1
        }
    }
    
    func gameOver() {
        timeTook = CFAbsoluteTimeGetCurrent() - time //time = when tap tap was pressed
        gameOverDisplayed = true
        playFlapSound = false
        if(haptics){
            notification.notificationOccurred(.error)
        }
        flashScreen(color: UIColor.white, fadeInDuration: 0.1, peakAlpha: 0.9, fadeOutDuration: 0.25)
        
        bird.physicsBody?.isDynamic = false
        bird.physicsBody?.collisionBitMask = PhysicsCatagory.land
        bird.physicsBody?.isDynamic = true
        
        let anim = SKAction.animate(with: [birdTextures[0], birdTextures[1], birdTextures[2], birdTextures[1]], timePerFrame: 0.1)
        bird.run(SKAction.repeatForever(anim))
        
        playSound(sound: hitAction)
        run(SKAction.wait(forDuration: TimeInterval(UInt32(0.2))))
        playSound(sound: dieAction)
        
        gameover.setScale(0)
        addChild(gameover)
        run(SKAction.sequence([
            SKAction.wait(forDuration: 0.1),
            SKAction.run{self.scoreLabelNode.removeFromParent()},
            SKAction.run{self.scoreLabelNodeInside.removeFromParent()},
            SKAction.run{self.scaleTwice(node: self.gameover, firstScale: 1.0, firstScaleDuration: 0.1, secondScale: 1.25, secondScaleDuration: 0.1)},
        ]))
        moving.speed = 0
    }
    
    func addResultsAndButtons() {
        if canShowScore{
            resultNode.setScale(0)
            resultNode.score = score
            addChild(resultNode)
            scaleTwice(node: resultNode, firstScale: 1.0, firstScaleDuration: 0.1, secondScale: 1.25, secondScaleDuration: 0.1)
            
            playButton.setScale(0)
            addChild(playButton)
            scaleTwice(node: playButton, firstScale: 1.0, firstScaleDuration: 0.1, secondScale: 1.2, secondScaleDuration: 0.1)
            
            afterGameOver = true
        }
    }
    
    func resetScene() {
        pipes.removeAllChildren()
        resultNode.removeFromParent()
        gameover.removeFromParent()
        
        setRandomSkyTexture()
        setRandomBirdTextures()
        
        addChild(taptap)
        addChild(getReady)
        addChild(scoreLabelNode)
        addChild(scoreLabelNodeInside)
        scoreLabelNode.run(SKAction.scale(to: 1.0, duration: 0.0))
        scoreLabelNodeInside.run(SKAction.scale(to: 1.0, duration: 0.0))
        
        gameOverDisplayed = false
        hitGround = false
        pipes.setScale(0)
        score = 0
        moving.speed = 1
        bird.speed = 1
        bird.zRotation = 0.0
        bird.position = CGPoint(x: width / 2.5, y: height / 2)
        bird.physicsBody?.do {
            $0.isDynamic = false
            $0.velocity = CGVector(dx: 0, dy: 0)
            $0.collisionBitMask = PhysicsCatagory.land | PhysicsCatagory.pipe
        }
    }
    
    private func touchAction() {
        if moving.speed > 0 {
            if !(bird.position.y >= (self.frame.height + 20)) {
                bird.physicsBody?.velocity = CGVector(dx: 0, dy: 0)
                bird.physicsBody?.applyImpulse(CGVector(dx: 0, dy: 22))
            }
        }
    }
    
    func playSound(sound: SKAction) {
        if playSounds {
            DispatchQueue.main.async {
                self.run(sound)
            }
        }
    }
    
    func scaleTwice(node: SKNode, firstScale: CGFloat, firstScaleDuration: TimeInterval, secondScale: CGFloat, secondScaleDuration: TimeInterval) {
        node.run(SKAction.sequence([
            SKAction.scale(to: firstScale, duration: firstScaleDuration),
            SKAction.scale(to: secondScale, duration: secondScaleDuration)
        ]))
    }
    
    func flashScreen(color: UIColor, fadeInDuration: TimeInterval, peakAlpha: CGFloat, fadeOutDuration: TimeInterval){
        let flash = SKShapeNode(rect: CGRect(x: -5, y: -5, width: width + 10 ,height: height + 10))
        flash.zPosition = 7
        flash.fillColor = color
        flash.alpha = 0.0
        self.addChild(flash)
        
        flash.run(SKAction.sequence([
            SKAction.fadeAlpha(to: peakAlpha, duration: fadeInDuration),
            SKAction.fadeAlpha(to: 0.0, duration: fadeOutDuration),
            SKAction.removeFromParent()
        ]))
    }
}

extension GameScene: @preconcurrency SKPhysicsContactDelegate {
    func didBegin(_ contact: SKPhysicsContact) {
        if (bird.speed == 1 || bird.speed == 2) && !gameOverDisplayed && ((contact.bodyA.categoryBitMask & PhysicsCatagory.score) == PhysicsCatagory.score || (contact.bodyB.categoryBitMask & PhysicsCatagory.score) == PhysicsCatagory.score) {
            score += 1
            
            // MARK: SUPERBIRD
            
            if haptics {
                impact.impactOccurred()
            }
            
            self.playSound(sound: self.pointAction)
            
            scaleTwice(node: scoreLabelNode, firstScale: 1.5, firstScaleDuration: 0.1, secondScale: 1.0, secondScaleDuration: 0.1)
            scaleTwice(node: scoreLabelNodeInside, firstScale: 1.5, firstScaleDuration: 0.1, secondScale: 1.0, secondScaleDuration: 0.1)
        } else if !gameOverDisplayed && ((contact.bodyA.categoryBitMask & PhysicsCatagory.pipe) == PhysicsCatagory.pipe || (contact.bodyB.categoryBitMask & PhysicsCatagory.pipe) == PhysicsCatagory.pipe) {
            gameOver()
            bird.physicsBody?.velocity = CGVector(dx: 0, dy: 0)
            bird.physicsBody?.applyImpulse(CGVector(dx: 0, dy: 20))
        } else if !hitGround && (contact.bodyA.categoryBitMask & PhysicsCatagory.land) == PhysicsCatagory.land || (contact.bodyB.categoryBitMask & PhysicsCatagory.land) == PhysicsCatagory.land {
            hitGround = true
            bird.speed = 0.5
            
            if !gameOverDisplayed {
                gameOver()
            }
            
            bird.physicsBody?.velocity = CGVector(dx: 0, dy: 0)
            
            let addResultNode = SKAction.run {
                self.playSound(sound: self.swooshAction)
                self.addResultsAndButtons()
            }
            run(SKAction.sequence([SKAction.wait(forDuration: 0.8), SKAction.run { self.bird.speed = 0 }, SKAction.wait(forDuration: 0.2), addResultNode]))
        }
    }
}

// External display control removed.
