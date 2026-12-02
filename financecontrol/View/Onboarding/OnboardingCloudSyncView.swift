//
//  OnboardingCloudSyncView.swift
//  Squirrel
//
//  Created by PinkXaciD on 2025/01/10.
//

import SwiftUI

struct OnboardingCloudSyncView: View {
    @Environment(\.layoutDirection)
    private var layoutDirection
    
    @EnvironmentObject
    private var kvsManager: CloudKitKVSManager
    
    let sideSpacerWidth: CGFloat
    
    private let showHeader: Bool
    
    private var topPadding: CGFloat {
        if #available(iOS 26.0, *) {
            return 50
        }
        
        return 40
    }
    
    init(showHeader: Bool = true, sideSpacerWidth: CGFloat) {
        self.showHeader = showHeader
        self.sideSpacerWidth = sideSpacerWidth
    }
    
    var body: some View {
        HStack(spacing: 0) {
            if layoutDirection == .rightToLeft {
                Rectangle()
                    .fill(Color(uiColor: .systemGroupedBackground))
                    .frame(maxHeight: .infinity)
                    .frame(width: sideSpacerWidth)
            }
            
            VStack(alignment: .leading) {
                if showHeader{
                    OnboardingHeaderView(header: "iCloud sync", description: "You can change this later in settings")
                        .padding(.top, topPadding)
                }
                
                Spacer()
                
                CloudSyncView()
            }
            .padding()
            .padding(.bottom, 60)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background {
                ZStack {
                    Color(uiColor: .systemGroupedBackground)
                        .ignoresSafeArea(.all)
                }
            }
            
            if layoutDirection == .leftToRight {
                Rectangle()
                    .fill(Color(uiColor: .systemGroupedBackground))
                    .frame(maxHeight: .infinity)
                    .frame(width: sideSpacerWidth)
            }
        }
    }
}

struct CloudSyncView: View {
    @EnvironmentObject
    private var kvsManager: CloudKitKVSManager
    
    @ObservedObject
    private var ckManager = CloudKitManager.shared
    
    private var padding: CGFloat {
        if #available(iOS 26.0, *) {
            return 16
        }
        
        return 11
    }
    
    var body: some View {
        ICloudLogoAnimatedView(isEnabled: kvsManager.iCloudSync)
            .frame(maxWidth: .infinity)
            .padding(.bottom, 40)
        
        Button {
            kvsManager.iCloudSync.toggle()
            
            HapticManager.shared.impact(.rigid)
        } label: {
            Text(kvsManager.iCloudSync ? "Disable iCloud sync" : "Enable iCloud sync")
                .font(.body)
                .foregroundColor(ckManager.accountStatus != .available ? .secondary : .orange)
                .padding(.horizontal)
                .padding(.vertical, padding)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background {
                    RoundedRectangle(cornerRadius: Self.listCornerRadius)
                        .fill(Color(uiColor: .secondarySystemGroupedBackground))
                }
        }
        .disabled(ckManager.accountStatus != .available)
        .buttonStyle(.plain)
        
        if ckManager.accountStatus != .available {
            Text("sign-in-to-icloud-key")
                .font(.footnote)
                .foregroundStyle(.red)
                .padding(.horizontal)
                .padding(.top, 1)
                .accessibilityShowsLargeContentViewer()
        }
        
        Text("Your data will be stored in your iCloud storage. We don't have access to your data.")
            .font(.footnote)
            .foregroundStyle(.secondary)
            .padding(.horizontal)
            .padding(.top, 1)
            .accessibilityShowsLargeContentViewer()
        
        Spacer()
    }
}

#if DEBUG
#Preview("Cloud") {
    OnboardingCloudSyncView(sideSpacerWidth: 0)
}

#Preview("Main") {
    OnboardingPreview()
}

fileprivate struct OnboardingPreview: View {
    @State var showSheet: Bool = true
    
    var body: some View {
        NavigationView {
            Button {
                showSheet.toggle()
            } label: {
                Rectangle()
                    .foregroundColor(.secondary)
            }
        }
        .sheet(isPresented: $showSheet) {
            OnboardingView()
                .environmentObject(CoreDataModel())
                .accentColor(.orange)
        }
    }
}
#endif
