import SwiftUI
import PhotosUI

private enum AssistantTab: String, CaseIterable, Identifiable {
    case fishing = "Câu cá"
    case bugs = "Bắt bọ"
    case mining = "Đập đá"
    case cards = "Thẻ"

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .fishing: return "fish"
        case .bugs: return "ladybug"
        case .mining: return "pickaxe"
        case .cards: return "rectangle.stack"
        }
    }
}

struct ContentView: View {
    @AppStorage("assistant.enabled.fishing") private var fishingEnabled = false
    @AppStorage("assistant.enabled.bugs") private var bugsEnabled = false
    @AppStorage("assistant.enabled.mining") private var miningEnabled = false
    @AppStorage("assistant.enabled.cards") private var cardsEnabled = false

    @AppStorage("filter.green") private var greenEnabled = true
    @AppStorage("filter.blue") private var blueEnabled = true
    @AppStorage("filter.purple") private var purpleEnabled = true
    @AppStorage("filter.gold") private var goldEnabled = true
    @AppStorage("filter.avoidAntTrap") private var avoidAntTrap = true
    @AppStorage("filter.keepPurpleBug") private var keepPurpleBug = true

    @State private var selectedTab: AssistantTab = .fishing
    @State private var selectedPhoto: PhotosPickerItem?
    @State private var previewImage: UIImage?
    @State private var showingInfo = false

    var body: some View {
        NavigationStack {
            VStack(spacing: 18) {
                header

                HStack(spacing: 8) {
                    ForEach(AssistantTab.allCases) { tab in
                        Button {
                            selectedTab = tab
                        } label: {
                            VStack(spacing: 7) {
                                Image(systemName: tab.icon)
                                    .font(.system(size: 17, weight: .semibold))
                                Text(tab.rawValue)
                                    .font(.caption.weight(.semibold))
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .foregroundStyle(selectedTab == tab ? .black : .white.opacity(0.75))
                            .background(selectedTab == tab ? Color.cyan : Color.white.opacity(0.07))
                            .clipShape(RoundedRectangle(cornerRadius: 14))
                        }
                        .buttonStyle(.plain)
                    }
                }

                ScrollView {
                    VStack(alignment: .leading, spacing: 14) {
                        sectionTitle
                        settingsCard

                        PhotosPicker(selection: $selectedPhoto, matching: .images) {
                            Label("Chọn ảnh màn hình để thử nhận diện", systemImage: "photo")
                                .font(.subheadline.weight(.semibold))
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.cyan.opacity(0.15))
                                .foregroundStyle(.cyan)
                                .clipShape(RoundedRectangle(cornerRadius: 14))
                        }

                        if let previewImage {
                            Image(uiImage: previewImage)
                                .resizable()
                                .scaledToFit()
                                .clipShape(RoundedRectangle(cornerRadius: 14))
                            Text("Ảnh đã tải vào ứng dụng. Bản này chưa tự phân tích hoặc thao tác trong game.")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }

                        infoCard
                    }
                    .padding(.bottom, 24)
                }
            }
            .padding(.horizontal, 18)
            .padding(.top, 12)
            .background(Color(red: 0.035, green: 0.045, blue: 0.075).ignoresSafeArea())
            .toolbar(.hidden, for: .navigationBar)
            .task(id: selectedPhoto) {
                guard let selectedPhoto,
                      let data = try? await selectedPhoto.loadTransferable(type: Data.self),
                      let image = UIImage(data: data) else { return }
                previewImage = image
            }
            .alert("Giới hạn bản v1.0", isPresented: $showingInfo) {
                Button("Đã hiểu", role: .cancel) { }
            } message: {
                Text("Ứng dụng hiện là công cụ độc lập để lưu bộ lọc và xem ảnh. iOS không cho ứng dụng thông thường tự đọc màn hình hoặc điều khiển Play Together ở nền.")
            }
        }
    }

    private var header: some View {
        HStack(alignment: .center) {
            VStack(alignment: .leading, spacing: 5) {
                Text("PLAY TOGETHER")
                    .font(.system(size: 22, weight: .black, design: .rounded))
                    .tracking(1.2)
                Text("ASSISTANT • v1.0")
                    .font(.caption2.weight(.bold))
                    .tracking(2)
                    .foregroundStyle(.cyan)
            }
            Spacer()
            Image(systemName: "gamecontroller.fill")
                .font(.system(size: 23))
                .foregroundStyle(.cyan)
                .padding(13)
                .background(Color.cyan.opacity(0.12))
                .clipShape(RoundedRectangle(cornerRadius: 15))
        }
        .foregroundStyle(.white)
    }

    private var sectionTitle: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(selectedTab.rawValue)
                    .font(.title2.bold())
                Text(descriptionForSelectedTab)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            Text("THIẾT LẬP")
                .font(.system(size: 9, weight: .heavy))
                .tracking(1.5)
                .foregroundStyle(.cyan)
        }
        .foregroundStyle(.white)
        .padding(.top, 5)
    }

    private var descriptionForSelectedTab: String {
        switch selectedTab {
        case .fishing: return "Tùy chỉnh bộ lọc và lưu lựa chọn câu cá"
        case .bugs: return "Thiết lập màu nền bọ và quy tắc giữ bọ"
        case .mining: return "Tùy chọn hỗ trợ theo dõi hoạt động đập đá"
        case .cards: return "Theo dõi loại thẻ muốn ưu tiên"
        }
    }

    @ViewBuilder
    private var settingsCard: some View {
        VStack(spacing: 0) {
            switch selectedTab {
            case .fishing:
                ToggleRow(title: "Bật cấu hình câu cá", subtitle: "Chỉ lưu trạng thái thiết lập", isOn: $fishingEnabled)
                Divider().overlay(.white.opacity(0.08))
                ToggleRow(title: "Ưu tiên bóng cá xanh", isOn: $blueEnabled)
                ToggleRow(title: "Ưu tiên bóng cá vàng", isOn: $goldEnabled)
            case .bugs:
                ToggleRow(title: "Bật cấu hình bắt bọ", subtitle: "Chỉ lưu trạng thái thiết lập", isOn: $bugsEnabled)
                Divider().overlay(.white.opacity(0.08))
                ToggleRow(title: "Lọc nền xanh", isOn: $greenEnabled)
                ToggleRow(title: "Lọc nền xanh dương", isOn: $blueEnabled)
                ToggleRow(title: "Lọc nền tím", isOn: $purpleEnabled)
                ToggleRow(title: "Bỏ qua bẫy kiến", isOn: $avoidAntTrap)
                ToggleRow(title: "Giữ lại bọ nền tím", isOn: $keepPurpleBug)
            case .mining:
                ToggleRow(title: "Bật cấu hình đập đá", subtitle: "Chỉ lưu trạng thái thiết lập", isOn: $miningEnabled)
                Divider().overlay(.white.opacity(0.08))
                Label("Theo dõi vị trí đá: chưa khả dụng", systemImage: "location.slash")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(16)
                Label("Tự bảo quản: chưa khả dụng", systemImage: "shippingbox")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(16)
            case .cards:
                ToggleRow(title: "Bật cấu hình thẻ", subtitle: "Chỉ lưu trạng thái thiết lập", isOn: $cardsEnabled)
                Divider().overlay(.white.opacity(0.08))
                ToggleRow(title: "Ưu tiên thẻ xanh", isOn: $blueEnabled)
                ToggleRow(title: "Ưu tiên thẻ vàng", isOn: $goldEnabled)
            }
        }
        .padding(.horizontal, 15)
        .background(Color.white.opacity(0.055))
        .clipShape(RoundedRectangle(cornerRadius: 18))
    }

    private var infoCard: some View {
        HStack(alignment: .top, spacing: 11) {
            Image(systemName: "info.circle.fill")
                .foregroundStyle(.cyan)
            VStack(alignment: .leading, spacing: 5) {
                Text("Bản thử nghiệm độc lập")
                    .font(.subheadline.bold())
                    .foregroundStyle(.white)
                Text("Các công tắc chỉ lưu tùy chọn trong ứng dụng. Không có auto-câu, auto-bắt, auto-bán, teleport hay điều khiển game.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Button("Xem giới hạn kỹ thuật") { showingInfo = true }
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.cyan)
                    .padding(.top, 3)
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.cyan.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }
}

private struct ToggleRow: View {
    let title: String
    var subtitle: String? = nil
    @Binding var isOn: Bool

    var body: some View {
        Toggle(isOn: $isOn) {
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(.white)
                if let subtitle {
                    Text(subtitle)
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .tint(.cyan)
        .padding(.vertical, 12)
    }
}
