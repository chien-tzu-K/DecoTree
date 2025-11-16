import SwiftUI
import WebKit
import AVKit
import AVFoundation

struct Fruit: Identifiable {
    let id = UUID()
    let imageName: String
    var x: CGFloat
    var y: CGFloat
    let speed: CGFloat
}

struct CollectedFruit: Identifiable {
    let id = UUID()
    let imageName: String
    var position: CGPoint
}

struct ContentView: View {
    @State private var fruits: [Fruit] = []
    @State private var basketX: CGFloat = UIScreen.main.bounds.width / 2
    @State private var score: Int = 0
    @State private var gameOver: Bool = false

    @State private var collectedFruits: [CollectedFruit] = []

    let basketHeight: CGFloat = 30
    let fruitSize: CGFloat = 40
    let fruitImageNames = ["零件1", "零件2", "零件3", "零件4", "零件5", "零件6", "零件7"]

    @State private var gameTimer: Timer?
    @State private var dropTimer: Timer?
    
    // intro 狀態
    @State private var showingIntro: Bool = true
    @State private var introStep: Int = 1   // 1: intro1, 2: intro2
    // 新增：intro3 狀態
    @State private var showingIntro3: Bool = false
    // 新增：控制 Button4 是否被按下後顯示 Xmas
    @State private var showXmas: Bool = false
    // 新增：Xmas 放大比例
    @State private var xmasScale: CGFloat = 1.0
    // 新增：控制是否允許拖曳裝飾品（顯示 Xmas 後禁用）
    @State private var canDragDecorations: Bool = true
    // 新增：顯示下雪 GIF
    @State private var showSnow: Bool = false
    // 新增：背景音樂播放器
    @State private var bgmPlayer: AVAudioPlayer?
    

    // 自訂顏色 #e1c8a2
    private var accentGold: Color {
        Color(red: 0xE1/255.0, green: 0xC8/255.0, blue: 0xA2/255.0)
    }
    
    var body: some View {
        GeometryReader { geo in
            ZStack {
                if showingIntro {
                    if introStep == 1 {
                        // Intro1 畫面
                        ZStack {
                            Image("intro1")
                                .resizable()
                                .scaledToFill()
                                .ignoresSafeArea()
                                .offset(x: -23, y: -1)
                            VStack {
                                Spacer()
                                Button(action: {
                                    introStep = 2
                                }) {
                                    Image("Button1")
                                        .resizable()
                                        .aspectRatio(contentMode: .fit)
                                        .frame(width: geo.size.width * 0.5, height: 60)
                                        .shadow(radius: 8)
                                }
                                .frame(maxWidth: .infinity)
                                .padding(.bottom, geo.size.height * 0.08)
                            }
                            .frame(maxWidth: .infinity)
                        }
                    } else if introStep == 2 {
                        // Intro2 畫面：intro2 填滿整個背景，並往左微移
                        ZStack {
                            Image("intro2")
                                .resizable()
                                .scaledToFill()
                                .ignoresSafeArea()
                                .offset(x: -10)
                            VStack {
                                Spacer()
                                // 調整行距：標題與兩行說明之間拉寬
                                VStack(spacing: 16) {
                                    Text("接下飾品們！")
                                        .font(.custom("GenSenRoundedTW-H", size: 34))
                                        .foregroundColor(.white)
                                        .bold()
                                        .shadow(color: .black.opacity(0.6), radius: 4, x: 0, y: 2)
                                        .multilineTextAlignment(.center)
                                    VStack(spacing: 6) {
                                        Text("搜集滿15個飾品")
                                        Text("並裝飾你的聖誕樹吧！")
                                    }
                                    .font(.custom("GenSenRoundedTW-M", size: 22))
                                    .foregroundColor(accentGold)
                                    .bold()
                                    .shadow(color: .black.opacity(0.6), radius: 4, x: 0, y: 2)
                                    .multilineTextAlignment(.center)
                                }
                                .offset(y: -15)
                                Spacer()
                                Button(action: {
                                    showingIntro = false
                                    basketX = geo.size.width / 2
                                    score = 0
                                    fruits = []
                                    collectedFruits = []
                                    gameOver = false
                                    showXmas = false
                                    xmasScale = 1.0
                                    canDragDecorations = true
                                    showSnow = false
                                    startGame(geo: geo)
                                }) {
                                    Image("Button2")
                                        .resizable()
                                        .aspectRatio(contentMode: .fit)
                                        .frame(width: geo.size.width * 0.5, height: 60)
                                        .shadow(radius: 8)
                                }
                                .frame(maxWidth: .infinity)
                                .offset(y: -300)
                            }
                            .frame(maxWidth: .infinity)
                        }
                    }
                } else if showingIntro3 {
                    // Intro3 畫面：純色背景 #961e23
                    ZStack {
                        Color(red: 150/255, green: 30/255, blue: 35/255)
                            .ignoresSafeArea()
                        VStack(spacing: 16) {
                            Spacer().frame(height: geo.size.height * 0.08)
                            
                            Image("Congrats")
                                .resizable()
                                .scaledToFit()
                                .frame(width: geo.size.width * 0.7)
                                .shadow(radius: 6)
                            
                            Image("Elf")
                                .resizable()
                                .scaledToFit()
                                // 稍微放大 Elf
                                .frame(width: geo.size.width * 0.58)
                                .shadow(radius: 6)
                            
                            // 兩行文字之間行距稍微增加，並下移一點
                            VStack(spacing: 10) {
                                Text("恭喜完成！")
                                    .font(.custom("GenSenRoundedTW-H", size: 34))
                                    .foregroundColor(.white)
                                    .bold()
                                    .shadow(color: .black.opacity(0.4), radius: 3, x: 0, y: 2)
                                    .multilineTextAlignment(.center)
                                Text("快來一起裝飾聖誕樹吧！")
                                    .font(.custom("GenSenRoundedTW-M", size: 22))
                                    .foregroundColor(accentGold)
                                    .bold()
                                    .shadow(color: .black.opacity(0.4), radius: 3, x: 0, y: 2)
                                    .multilineTextAlignment(.center)
                            }
                            .padding(.top, 14)
                            
                            Spacer()
                            
                            Button(action: {
                                showingIntro3 = false
                                gameOver = true
                                showXmas = false
                                xmasScale = 1.0
                                canDragDecorations = true
                                showSnow = false
                            }) {
                                Image("Button2")
                                    .resizable()
                                    .aspectRatio(contentMode: .fit)
                                    .frame(width: geo.size.width * 0.5, height: 60)
                                    .shadow(radius: 8)
                            }
                            .padding(.bottom, geo.size.height * 0.1)
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                    }
                } else {
                    // 主遊戲畫面
                    ZStack(alignment: .topLeading) {
                        // 影片背景
                        LoopingVideoBackgroundView(videoName: "bgCrop", fileExtension: "mp4")
                            .ignoresSafeArea()

                        // 左上角 Button3+Score：聖誕樹出現時不顯示
                        if !gameOver {
                            ZStack {
                                Image("Button3")
                                    .resizable()
                                    .aspectRatio(contentMode: .fit)
                                    .frame(width: 200, height: 100)
                                Text("\(score)")
                                    .font(.custom("GenSenRoundedTW-H", size: 28))
                                    .foregroundColor(.white)
                                    .bold()
                                    .offset(y: 12)
                            }
                            .padding([.top, .leading], 20)
                            .offset(x: -40)
                        }
                        
                        // 其餘原有內容
                        VStack {
                            Spacer()
                        }
                        if !gameOver {
                            ForEach(fruits) { fruit in
                                Image(fruit.imageName)
                                    .resizable()
                                    .aspectRatio(contentMode: .fit)
                                    .frame(width: fruitSize, height: fruitSize)
                                    .position(x: fruit.x, y: fruit.y)
                                    .animation(.linear(duration: 0.02), value: fruit.y)
                            }
                            let basketWidth = geo.size.width / 3
                            Image("Basket")
                                .resizable()
                                .aspectRatio(contentMode: .fit)
                                .frame(width: basketWidth, height: nil)
                                .position(x: basketX, y: geo.size.height - basketHeight)
                                .gesture(
                                    DragGesture().onChanged { value in
                                        let minX = basketWidth / 2
                                        let maxX = geo.size.width - basketWidth / 2
                                        basketX = min(max(value.location.x, minX), maxX)
                                    }
                                )
                        }
                        if gameOver {
                            // 聖誕樹畫面
                            Color.black.opacity(0.0)
                            
                            // Xmas/Button4 以 overlay 固定在畫面頂部中央，不參與排版
                            if showXmas {
                                Image("Xmas")
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width: 180)
                                    .scaleEffect(xmasScale)
                                    .animation(.easeOut(duration: 0.35), value: xmasScale)
                                    .onAppear { xmasScale = 1.25 }
                                    .position(x: geo.size.width / 2, y: 90) // 稍微上移
                            } else {
                                Button {
                                    showXmas = true
                                    xmasScale = 1.0
                                    canDragDecorations = false // 禁止裝飾品拖曳
                                    showSnow = true            // 顯示下雪 GIF
                                    switchBGM(to: "JingleBellsCrop")
                                } label: {
                                    Image("Button4")
                                        .resizable()
                                        .scaledToFit()
                                        .frame(width: 180)
                                        .scaleEffect(1.5) // Button4 放大 1.5 倍
                                }
                                .position(x: geo.size.width / 2, y: 90) // 與 Xmas 對齊位置
                            }
                            
                            VStack {
                                Spacer()
                                ZStack {
                                    Image("聖誕樹")
                                        .resizable()
                                        .aspectRatio(contentMode: .fit)
                                        .frame(width: geo.size.width * 1.05)
                                        .offset(y: 80)
                                    // 飾品可否拖曳由 canDragDecorations 控制
                                    ForEach($collectedFruits) { $cf in
                                        Image(cf.imageName)
                                            .resizable()
                                            .aspectRatio(contentMode: .fit)
                                            .frame(width: fruitSize, height: fruitSize)
                                            .position(x: cf.position.x, y: cf.position.y)
                                            .gesture(
                                                DragGesture()
                                                    .onChanged { value in
                                                        cf.position = value.location
                                                    }
                                            )
                                            .allowsHitTesting(canDragDecorations)
                                    }
                                }
                                Spacer()
                            }
                        }
                    }
                }

                // 最上層覆蓋 Snow.gif（不阻擋觸控）
                if showSnow {
                    SnowGIFView(gifName: "Snow")
                        .ignoresSafeArea()
                        .allowsHitTesting(false)
                        .transition(.opacity)
                }
            }
            .onAppear {
                // App 一進入就播放 BGM（避免重複初始化）
                startBGM()
            }
            .onDisappear {
                stopGame()
                // 視需求停止 BGM（若要全程播放可保留）
                // stopBGM()
            }
            .onChange(of: score) { newScore in
                if newScore == 15 && !gameOver {
                    stopGame()
                    showingIntro3 = true
                }
            }
        }
    }

    func startGame(geo: GeometryProxy) {
        score = 0
        fruits = []
        collectedFruits = []
        gameOver = false
        showingIntro3 = false
        showXmas = false
        xmasScale = 1.0
        canDragDecorations = true
        showSnow = false

        // 這裡不再啟動 BGM，改由 .onAppear 啟動
        // startBGM()

        gameTimer = Timer.scheduledTimer(withTimeInterval: 0.02, repeats: true) { _ in
            updateFruits(geo: geo)
        }
        dropTimer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { _ in
            addFruits(geo: geo)
        }
    }

    func stopGame() {
        gameTimer?.invalidate()
        gameTimer = nil
        dropTimer?.invalidate()
        dropTimer = nil
        // 若希望結束遊戲時停止 BGM，取消註解下一行
        // stopBGM()
    }

    private func startBGM() {
        guard bgmPlayer == nil else {
            if bgmPlayer?.isPlaying == false {
                bgmPlayer?.play()
            }
            return
        }
        guard let url = Bundle.main.url(forResource: "DecoMusic", withExtension: "mp3") else {
            print("DecoMusic.mp3 not found in bundle")
            return
        }
        do {
            let player = try AVAudioPlayer(contentsOf: url)
            player.numberOfLoops = -1 // 無限循環
            player.volume = 0.8       // 可自行調整音量
            player.prepareToPlay()
            player.play()
            bgmPlayer = player
        } catch {
            print("Failed to init AVAudioPlayer: \(error)")
        }
    }

    private func stopBGM() {
        bgmPlayer?.stop()
        bgmPlayer = nil
    }
    
    // 新增：切換背景音樂的方法
    private func switchBGM(to fileName: String) {
        bgmPlayer?.stop()
        bgmPlayer = nil
        guard let url = Bundle.main.url(forResource: fileName, withExtension: "mp3") else {
            print("\(fileName).mp3 not found in bundle")
            return
        }
        do {
            let player = try AVAudioPlayer(contentsOf: url)
            player.numberOfLoops = -1 // 無限循環
            player.volume = 0.8
            player.prepareToPlay()
            player.play()
            bgmPlayer = player
        } catch {
            print("Failed to init AVAudioPlayer: \(error)")
        }
    }

    func addFruits(geo: GeometryProxy) {
        let fruitsToAdd = Int.random(in: 1...2)
        for _ in 0..<fruitsToAdd {
            let randomX = CGFloat.random(in: fruitSize/2...(geo.size.width - fruitSize/2))
            let randomImage = fruitImageNames.randomElement()!
            let randomSpeed = CGFloat.random(in: 3...8)
            let newFruit = Fruit(imageName: randomImage, x: randomX, y: fruitSize/2, speed: randomSpeed)
            fruits.append(newFruit)
        }
    }

    func updateFruits(geo: GeometryProxy) {
        let basketWidth = geo.size.width / 3
        var toRemove: [UUID] = []
        for i in fruits.indices {
            fruits[i].y += fruits[i].speed
            if fruits[i].y >= geo.size.height - basketHeight - fruitSize/2 {
                if abs(fruits[i].x - basketX) < basketWidth/2 {
                    score += 1
                    let treeWidth = geo.size.width * 0.7
                    let treeHeight = geo.size.width * 1.05
                    let yOffset = treeHeight / 2 + 80
                    let idx = collectedFruits.count
                    let count = CGFloat(max(collectedFruits.count + 1, 1))
                    let spacing = treeWidth / count
                    let xBase = (geo.size.width - treeWidth) / 2 + spacing / 2
                    let x = xBase + CGFloat(idx) * spacing
                    let newCF = CollectedFruit(imageName: fruits[i].imageName, position: CGPoint(x: x, y: yOffset))
                    collectedFruits.append(newCF)
                }
                toRemove.append(fruits[i].id)
            }
        }
        fruits.removeAll { fruit in
            toRemove.contains(fruit.id)
        }
    }
}

// 簡易 GIF 播放器（使用 WKWebView 載入 Bundle 內的 GIF）
struct SnowGIFView: UIViewRepresentable {
    let gifName: String

    func makeUIView(context: Context) -> WKWebView {
        let webView = WKWebView(frame: .zero)
        webView.scrollView.isScrollEnabled = false
        webView.isOpaque = false
        webView.backgroundColor = .clear
        webView.scrollView.backgroundColor = .clear
        webView.isUserInteractionEnabled = false

        if let url = Bundle.main.url(forResource: gifName, withExtension: "gif") {
            // 使用 <img> 讓 GIF 置中且填滿（保持比例），背景透明
            let html = """
            <html><head><meta name="viewport" content="initial-scale=1, maximum-scale=1, user-scalable=no">
            <style>
            html,body { margin:0; padding:0; background:transparent; height:100%; overflow:hidden; }
            img { width:100%; height:100%; object-fit:cover; }
            </style></head>
            <body>
            <img src="\(url.absoluteString)" />
            </body></html>
            """
            webView.loadHTMLString(html, baseURL: url.deletingLastPathComponent())
        }
        return webView
    }

    func updateUIView(_ uiView: WKWebView, context: Context) {
        // no-op
    }
}

// 循環背景影片（以 AVPlayer 循環播放 bgCrop）
struct LoopingVideoBackgroundView: UIViewRepresentable {
    let videoName: String
    let fileExtension: String

    func makeUIView(context: Context) -> PlayerView {
        let view = PlayerView()
        if let url = Bundle.main.url(forResource: videoName, withExtension: fileExtension) {
            let playerItem = AVPlayerItem(url: url)
            let player = AVQueuePlayer(items: [playerItem])
            let looper = AVPlayerLooper(player: player, templateItem: playerItem)
            context.coordinator.player = player
            context.coordinator.looper = looper

            view.playerLayer.player = player
            view.playerLayer.videoGravity = .resizeAspectFill
            player.isMuted = true
            player.play()
        }
        return view
    }

    func updateUIView(_ uiView: PlayerView, context: Context) {
        // 無需更新
    }

    func makeCoordinator() -> Coordinator {
        Coordinator()
    }

    final class Coordinator {
        var player: AVQueuePlayer?
        var looper: AVPlayerLooper?
    }

    final class PlayerView: UIView {
        override static var layerClass: AnyClass { AVPlayerLayer.self }
        var playerLayer: AVPlayerLayer { layer as! AVPlayerLayer }
    }
}

#Preview {
    ContentView()
}
