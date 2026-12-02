//
//  OnboardingView.swift
//  Squirrel
//
//  Created by PinkXaciD on 2024/03/13.
//

import SwiftUI

struct OnboardingView: View {
    @Environment(\.dismiss)
    private var dismiss
    @Environment(\.layoutDirection)
    private var layoutDirection
    
    @EnvironmentObject
    private var cdm: CoreDataModel
    
    @FetchRequest(sortDescriptors: [NSSortDescriptor(key: "name", ascending: true)], predicate: NSPredicate(format: "isShadowed = false"))
    private var categories: FetchedResults<CategoryEntity>
    
    @State private var screen: Int = 0
    @State private var selectedCurrency: String = UserDefaults.standard.string(forKey: UDKey.defaultCurrency.rawValue) ?? Locale.current.currencyCode ?? "USD"
    @State private var showOverlay: Bool = false
    @State private var transition: AnyTransition = .horizontalMoveForward
    
    let finalScreenNumber: Int = 4
    let addSampleData: Bool = false
    
    var continueButtonText: LocalizedStringKey {
        if screen == finalScreenNumber {
            return "Done"
        }
        
        if screen ==   2 && categories.isEmpty && addSampleData {
            return "Continue with sample data"
        }
        
        return "Continue"
    }
    
    var body: some View {
        GeometryReader { geometry in
            HStack(spacing: 0) {
                let sideSpacerWidth = (layoutDirection == .leftToRight ? geometry.safeAreaInsets.trailing : geometry.safeAreaInsets.leading)
                
                switch screen {
                case 0:
                    OnboardingWelcomeView(sideSpacerWidth: sideSpacerWidth)
                        .transition(transition)
                        .animation(.smooth, value: screen)
                case 1:
                    OnboardingCurrencyView(showOverlay: $showOverlay, selectedCurrency: $selectedCurrency, sideSpacerWidth: sideSpacerWidth)
                        .transition(transition)
                        .animation(.smooth, value: screen)
                case 2:
                    OnboardingCategoriesView(showOverlay: $showOverlay, screen: $screen, sideSpacerWidth: sideSpacerWidth)
                        .environmentObject(cdm)
                        .transition(transition)
                        .animation(.smooth, value: screen)
                case 3:
                    OnboardingCloudSyncView(sideSpacerWidth: sideSpacerWidth)
                        .tint(.orange)
                        .transition(transition)
                        .animation(.smooth, value: screen)
                case 4:
                    OnboardingGesturesTemplateView(sideSpacerWidth: sideSpacerWidth)
                        .transition(transition)
                        .animation(.smooth, value: screen)
                default:
                    EmptyView()
                }
            }
            .ignoresSafeArea(.container)
        }
        .overlay(alignment:.topLeading) {
            if screen > 1, showOverlay {
                if #available(iOS 26.0, *) {
                    newBackButton
                } else {
                    backButton
                }
            }
        }
        .overlay(alignment: .bottom) {
            ZStack(alignment: .bottom) {
                if showOverlay {
                    gradient
                        .frame(maxHeight: 80)
                        .transition(.move(edge: .bottom))
                        .zIndex(0)
                        .ignoresSafeArea(.container)
                    
                    continueButton
                        .padding(.horizontal, 30)
                        .zIndex(1)
                        .padding(.bottom, 30)
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                }
            }
            .animation(.smooth, value: showOverlay)
            .ignoresSafeArea(.keyboard)
        }
        .ignoresSafeArea(.container, edges: .vertical)
        .background {
            Color(uiColor: .systemGroupedBackground)
                .ignoresSafeArea()
        }
        .onAppear {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.7) {
                showOverlay = true
            }
        }
    }
    
    private var gradient: LinearGradient {
        let colors = [
            Color(uiColor: .systemGroupedBackground).opacity(0),
            Color(uiColor: .systemGroupedBackground)
        ]
        
//        let debugColors = [
//            Color.red,
//            Color.purple
//        ]
        
        return LinearGradient(colors: colors, startPoint: .top, endPoint: .center)
    }
    
    private var skipButton: some View {
        Button("Skip") {
            dismiss()
        }
        .padding(.vertical, 5)
    }
    
    private var backButton: some View {
        Button {
            backButtonAction()
        } label: {
            Label("Back", systemImage: "chevron.backward")
                .labelStyle(.titleOnly)
        }
        .tint(.orange)
        .accentColor(.orange)
        .transition(.opacity)
        .padding(.vertical, 9)
        .padding(.horizontal, 10)
        .contentShape(.hoverEffect, RoundedRectangle(cornerRadius: 5))
        .hoverEffect(.automatic)
        .background(Color(uiColor: .systemGroupedBackground).opacity(0.0001))
        .padding(8)
        .dynamicTypeSize(...DynamicTypeSize.xxLarge)
        .accessibilityShowsLargeContentViewer {
            Label("Back", systemImage: "chevron.backward")
        }
    }
    
    @available(iOS 26.0, *)
    private var newBackButton: some View {
        Button {
            backButtonAction()
        } label: {
            Label("Back", systemImage: "chevron.backward")
                .labelStyle(.titleOnly)
        }
        .tint(.orange)
        .accentColor(.orange)
        .transition(.opacity)
        .padding(.vertical, 9)
        .padding(.horizontal, 10)
        .buttonStyle(.glass)
        .hoverEffect(.automatic)
        .padding(12)
        .dynamicTypeSize(...DynamicTypeSize.xxLarge)
        .accessibilityShowsLargeContentViewer {
            Label("Back", systemImage: "chevron.backward")
        }
    }
    
    private var continueButton: some View {
        Button {
            continueButtonAction()
        } label: {
            continueButtonLabel
        }
        .frame(maxHeight: 50)
        .buttonStyle(.plain)
        .contentShape(.hoverEffect, Capsule())
        .hoverEffect(.automatic)
        .addLiquidGlass()
    }
    
    private var continueButtonLabel: some View {
        ZStack {
            Capsule()
                .foregroundColor(.orange)
            
            Text(continueButtonText)
                .foregroundColor(.white)
                .font(.body.bold())
        }
    }
    
    private func continueButtonAction() {
        transition = .horizontalMoveForward
        
        if screen == 1 {
            UserDefaults.standard.addCurrency(selectedCurrency)
            
            UserDefaults.standard.set(selectedCurrency, forKey: UDKey.defaultCurrency.rawValue)
            UserDefaults.standard.set(selectedCurrency, forKey: UDKey.defaultSelectedCurrency.rawValue)
            UserDefaults.standard.set(false, forKey: UDKey.separateCurrencies.rawValue)
            
            if let defaults = UserDefaults(suiteName: Vars.groupName) {
                defaults.set(selectedCurrency, forKey: "defaultCurrency")
                cdm.passSpendingsToSumWidget()
            }
        }
        
        if screen == 2 && categories.isEmpty && addSampleData {
            DispatchQueue.main.async {
                cdm.addTemplateData()
            }
        }
        
        if screen < finalScreenNumber {
            withAnimation {
                screen += 1
            }
        } else {
            dismiss()
        }
    }
    
    private func backButtonAction() {
        if screen > 1 {
            transition = .horizontalMoveBackward
            
            withAnimation {
                screen -= 1
            }
        }
    }
}

fileprivate extension View {
    @ViewBuilder
    func addLiquidGlass() -> some View {
        if #available(iOS 26, *) {
            self.glassEffect(.clear.interactive())
        } else {
            self
        }
    }
}

#if DEBUG
struct OnboardingViewPreviews: PreviewProvider {
    static var previews: some View {
        OnboardingPreview()
    }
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
