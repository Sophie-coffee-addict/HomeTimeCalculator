//
//  ContentView.swift
//  HomeTimeCalculator
//
//  Created by Sophie Cao on 26/06/2026.
//

import SwiftUI

struct ContentView: View {
    @State private var startTime = Calendar.current.date(
        bySettingHour: 8,
        minute: 30,
        second: 0,
        of: Date()
    ) ?? Date()
    @State private var lunchMinutes = 30
    @State private var commuteMinutes = 40
    @State private var gymMinutes = 0
    
    private let workDurationHours: Int = 8
    
    private var isWorkingFromHome: Binding<Bool> {
        Binding<Bool>(
            get: { commuteMinutes == 0 },
            set: { isWFH in
                if isWFH {
                    commuteMinutes = 0
                    gymMinutes = 80
                } else {
                    if commuteMinutes == 0 { commuteMinutes = 40 }
                    gymMinutes = 0
                }
            }
        )
    }
    
    private var finishTime: Date {
        let totalMinutes = (workDurationHours * 60) + 30 + lunchMinutes + commuteMinutes + gymMinutes
        return Calendar.current.date(byAdding: .minute, value: totalMinutes, to: startTime) ?? startTime
    }
    
    var body: some View {
        NavigationStack {
            Form {
                Section("Work Day") {
                    DatePicker("Start time", selection: $startTime, displayedComponents: .hourAndMinute)
                    Text("Work duration: \(workDurationHours)h")
                    Stepper("Lunch break: \(lunchMinutes) min", value: $lunchMinutes, in: 0...120)
                        .accessibilityLabel("Lunch break")
                        .accessibilityValue("\(lunchMinutes) minutes")
                    Toggle(
                        "Working from home",
                        isOn: isWorkingFromHome
                    )
                    
                    if commuteMinutes == 0 {
                        Text("Commute: 0 min")
                    } else {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Commute: \(commuteMinutes) min")
                            Slider(
                                value: Binding(
                                    get: { Double(commuteMinutes) },
                                    set: { commuteMinutes = Int($0.rounded()) }
                                ),
                                in: 1...180,
                                step: 1
                            )
                            .accessibilityLabel("Commute time")
                            .accessibilityValue("\(commuteMinutes) minutes")
                        }
                    }
                    
                    if commuteMinutes == 0 {
                        Stepper("Gym: \(gymMinutes) min", value: $gymMinutes, in: 0...180)
                            .accessibilityLabel("Gym time")
                            .accessibilityValue("\(gymMinutes) minutes")
                    } else {
                        Text("No gym today")
                    }
                }
                
                Section("You finish at") {
                    Text(finishTime, style: .time)
                        .font(.system(size: 42, weight: .bold, design: .rounded))
                        .frame(maxWidth: .infinity, alignment: .center)
                }
                
                Section {
                    HStack {
                        Spacer()
                        Button("Set start to now") {
                            startTime = Date()
                        }
                        .fontWeight(.semibold)
                        .foregroundStyle(.white)
                        .padding(.horizontal, 20)
                        .padding(.vertical, 10)
                        .background(Color.blue)
                        .clipShape(Capsule())
                        Spacer()
                    }
                    .listRowBackground(Color.clear)
                }
            }
            .navigationTitle("Home Time Calculator")
        }
    }
}

#Preview {
    ContentView()
}
