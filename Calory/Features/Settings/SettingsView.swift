import SwiftUI

struct SettingsView: View {
    private let appSettings: AppSettings
    
    init(appSettings: AppSettings) {
        self.appSettings = appSettings
    }
    
    var body: some View {
        @Bindable var settings = appSettings
        
        Form {
            Section {
                Picker(.settingsDayStartHourTitle, selection: $settings.dayStartHour) {
                    ForEach(DayStartSetting.allowedHours, id: \.self) { hour in
                        Text(label(for: hour)).tag(hour)
                    }
                }
            } footer: {
                Text(.settingsDayStartHourDescription)
            }
        }
        .navigationTitle(.settingsTitle)
    }
}

#Preview {
    let dependencies = AppDependencies.preview()
    
    SettingsView(
        appSettings: dependencies.appSettings
    )
}
