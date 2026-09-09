import SwiftUI
import MapKit //地図を使うためにつける！
import SwiftData

//　ピン一個分のデータをまとめた箱
struct PinItem: Identifiable {
    let id = UUID() // 自動で一意なID
    let coordinate: CLLocationCoordinate2D //緯度・経度
    //    let Name: String//曲名
    //    let Author: String//作者
    //    let Comment: String//一言コメント
}

struct PendingLocation: Identifiable {
    let id = UUID()
    let coordinate: CLLocationCoordinate2D
}


struct ContentView: View {
    @Query(sort: \SongPin.createdAt) private var songPins: [SongPin]
    
    @State private var pendingLocation: PendingLocation?
    
    @State private var selectedPinID: SongPin.ID?   // タップされたピンのID
    @State private var selectedPin: SongPin?         // 詳細画面に渡すデータ
    
    var body: some View {
        MapReader { proxy in
            Map {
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
        .sheet(item: $pendingLocation) { location in
            //ここで下で作った画面を呼び出してる！
            //下の画面は位置情報と曲のリストを知らないので教えてあげるためにそれぞれを渡してるよ！
            SongResisterView(coordinate: location.coordinate)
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
    
    //データを書き込むための窓口。アプリ側の .modelContainer から降ってくる
     @Environment(\.modelContext) private var context
     //登録し終わったらこの画面を閉じるために使う
     @Environment(\.dismiss) private var dismiss
    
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
                            let pin = SongPin(
                                title: title,
                                artist: artist,
                                songURL: songUrl,
                                coordinate: coordinate
                            )
                            context.insert(pin)
                            dismiss()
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
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationStack {
            Form {
                Section("登録されている曲") {
                    LabeledContent("曲名", value: pin.title)
                    LabeledContent("アーティスト名", value: pin.artist)
                    
                    if let link = pin.songLink {
                        Link(destination: link) {
                            HStack {
                                Label("曲を開く", systemImage: "arrow.up.right.square")
                                Spacer()
                                Text(link.host ?? "")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        }
                    } else if !pin.songURL.isEmpty {
                        // 保存はされているが開けない文字列だった場合
                        LabeledContent("url", value: pin.songURL)
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .navigationTitle(Text("曲の詳細"))
            .toolbar {
                //右上に置く。左上にしたいときは .topBarLeading
                ToolbarItem(placement: .topBarTrailing) {
                    Button(role: .destructive) {
                        context.delete(pin)
                        dismiss()
                    } label: {
                        Image(systemName: "trash")
                    }
                }
            }
        }
    }
}

#Preview {
    ContentView()
}
