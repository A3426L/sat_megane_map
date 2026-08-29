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
    var body: some View {
        MapReader { proxy in
            Map{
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
                        
                        if let coordinate = proxy.convert(position.location, from: .local){
                            print("タップ: \(coordinate)")
                            pendingLocation = PendingLocation(coordinate: coordinate)
                            
                        }
                    }
            )
        }
        .sheet(item: $pendingLocation) { Location in
            Text("ここに登録画面を作る")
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


#Preview {
    ContentView()
}
