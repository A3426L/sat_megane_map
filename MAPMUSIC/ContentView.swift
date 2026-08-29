import SwiftUI
import MapKit //地図を使うためにつける！

//　ピン一個分のデータをまとめた箱
struct PinItem: Identifiable {
    let id = UUID() // 自動で一意なID
    let coordinate: CLLocationCoordinate2D //緯度・経度
    //    let Name: String//曲名
    //    let Author: String//作者
    //    let Comment: String//一言コメント
}

//　曲一本分のデータ
struct SongPin: Identifiable {
    let id = UUID()
    let coordinate: CLLocationCoordinate2D
    let title: String //曲名
    let artist: String //アーティスト名
}

struct PendingLocation: Identifiable {
    let id = UUID()
    let coordinate: CLLocationCoordinate2D
}


struct ContentView: View {
    @State private var songPins: [SongPin] = [
        SongPin(coordinate: .init(latitude: 35.681, longitude: 139.767),title: "テスト曲", artist: "テスト歌手")
    ]
    @State private var pendingLocation: PendingLocation?
    
    @State private var selectedPinID: SongPin.ID?   // タップされたピンのID
    @State private var selectedPin: SongPin?         // 詳細画面に渡すデータ
    
    var body: some View {
        MapReader { proxy in
            Map(selection: $selectedPinID) {
                ForEach(songPins) { pin in
                    Marker(pin.title,
                           systemImage: "music.note",
                           coordinate: pin.coordinate)
                    .tint(.purple)
                }
            }
            .simultaneousGesture(
                SpatialTapGesture()
                    .onEnded { position in
                        let tapPoint = position.location
                        
                        // タップ地点に近いピンがあるか探す
                        if let tappedPin = songPins.first(where: { pin in
                            guard let pinPoint = proxy.convert(pin.coordinate, to: .local) else { return false }
                            let distance = hypot(tapPoint.x - pinPoint.x, tapPoint.y - pinPoint.y)
                            return distance < 30
                            //30ポイント以内なら「そのピンをタップした」とみなす
                        }) {
                            // ピンをタップ → 詳細
                            selectedPin = tappedPin
                        } else if let coordinate = proxy.convert(tapPoint, from: .local){
                            // それ以外 → 登録
                            pendingLocation = PendingLocation(coordinate: coordinate)
                        }
                    }
            )
        }
        .sheet(item: $selectedPin) { pin in
            SongDetailView(pin: pin)
                .presentationDetents([.medium])
        }
        .sheet(item: $pendingLocation) { Location in
            //ここで下で作った画面を呼び出してる！
            //下の画面は位置情報と曲のリストを知らないので教えてあげるためにそれぞれを渡してるよ！
            SongResisterView(songPins: $songPins, coordinate: Location.coordinate)
                .presentationDetents([.medium])
        }
        
    }
}


struct ModalView: View {
    @Binding var isShowingModal: Bool
    
    var body: some View {
        VStack {
            Text("モーダル画面です")
                .font(.title)
                .fontWeight(.bold)
                .padding()
            
            Button(action: {
                isShowingModal = false
            }) {
                Text("閉じる")
                    .padding()
                    .background(Color.gray)
                    .foregroundColor(.white)
                    .cornerRadius(10)
            }
        }
    }
}

// ここがtapしたときに表示される画面を作る場所
struct SongResisterView: View {
    
    // 入力したタイトル、アーティスト、曲のリンクを保存するために定義しておく！
    @State private var title = ""
    @State private var artist = ""
    @State private var songUrl = ""
    
    //マップ上全体に表示しているピンを保存しておく場所をここ(SongResisterView)
    @Binding var songPins: [SongPin]
    
    //タップした位置の情報をこの画面に持ってくるために書いてるよ！
    let coordinate: CLLocationCoordinate2D
    
    var body: some View {
        NavigationStack {
            VStack {
                Form {
                    Section("この場所に登録する曲") {
                        TextField("曲名", text: $title)
                        TextField("アーティスト名",text: $artist)
                        TextField("曲のurl", text: $songUrl)
                    }
                }
                //navigationStackを使うと右上などにボタンを配置できるよ！
                .navigationTitle(Text("曲登録"))
                .toolbar {
                    ToolbarItem(placement: .navigationBarTrailing) {
                        //songPinsという配列に今の情報をappend(加える)ことで上のmap全体を表示するところが更新されるよ！
                        Button("登録") {
                            songPins.append(SongPin(
                                coordinate: coordinate,
                                title: title,
                                artist: artist
                            ))
                        }
                        .disabled(title.isEmpty)
                    }
                }
            }
        }
    }
}

// ピンをタップしたときに出す、情報を見るだけの画面
struct SongDetailView: View {
    // 表示する曲のデータ
    let pin: SongPin
    
    var body: some View {
        NavigationStack {
            Form {
                Section("登録されている曲") {
                    LabeledContent("曲名", value: pin.title)
                    LabeledContent("アーティスト名", value: pin.artist)
                }
            }
            .navigationTitle(Text("曲の詳細"))
        }
    }
}

#Preview {
    ContentView()
}
