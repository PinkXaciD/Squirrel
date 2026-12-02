//
//  OnboardingCategoriesView.swift
//  Squirrel
//
//  Created by PinkXaciD on 2024/03/13.
//

import SwiftUI
import Beige

struct OnboardingCategoriesView: View {
    @Environment(\.colorScheme)
    private var colorScheme
    @Environment(\.colorSchemeContrast)
    private var colorSchemeContrast
    
    @Binding
    var showOverlay: Bool
    @Binding
    var screen: Int
    
    @EnvironmentObject
    private var cdm: CoreDataModel
    
    @FetchRequest(sortDescriptors: [NSSortDescriptor(key: "name", ascending: true)], predicate: NSPredicate(format: "isShadowed == false"))
    var categories: FetchedResults<CategoryEntity>
    
    @State
    private var presentImportSheet: Bool = false
    
    let sideSpacerWidth: CGFloat
    
    private var topPadding: CGFloat {
        if #available(iOS 26.0, *) {
            return 50
        }
        
        return 40
    }
    
    var usedColors: [OKLCH] {
        var result = Set<OKLCH>()
        
        for category in categories {
            result.insert(category.resolveColor(colorScheme: colorScheme, increaseContrast: colorSchemeContrast).oklch())
        }
        
        let resultArray = result.sorted { val1, val2 in
            val1.h < val2.h
        }
        
        return resultArray
    }
    
    var unusedColors: [Double] {
        if usedColors.isEmpty {
            return []
        }
        
        var lastHue: Double = 0
        var result: [Double] = []
        
        for color in usedColors {
            guard color.h != lastHue, color.h - lastHue > 5 else {
                continue
            }
            
            result.append((color.h - lastHue) / 2 + lastHue)
            lastHue = color.h
        }
        
        if lastHue <= 355, !result.isEmpty {
            result.append((360 - lastHue) / 2 + lastHue)
        }
        
        return result
    }
    
    var body: some View {
        GeometryReader { geometry in
            HStack(spacing: 0) {
                NavigationView {
                    VStack(spacing: 0) {
                        header
                            .padding(.horizontal)
                            .padding(.top)
                            .padding(.top, topPadding)
                            .padding(.bottom, 10)
                        
                        List {
                            addSection
                            
                            categoriesSection
                            
    //                        Button("Add Template Data") {
    //                            cdm.addTemplateData()
    //                        }
                        }
                        .frame(width: geometry.size.width - sideSpacerWidth)
                        .fileImporter(isPresented: $presentImportSheet, allowedContentTypes: [.json]) { result in
                            importJSON(result)
                        }
                        .navigationBarHidden(true)
                        .overlay(alignment: .top) {
                            LinearGradient(
                                colors: [Color(uiColor: .systemGroupedBackground), Color(uiColor: .systemGroupedBackground).opacity(0)],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                            .frame(width: geometry.size.width - 20, height: 20)
                        }
                        .safeAreaInset(edge: .bottom) {
                            EmptyView()
                                .frame(height: 60)
                        }
                    }
                    .background {
                        Color(uiColor: .systemGroupedBackground)
                            .ignoresSafeArea()
                    }
                }
                .tint(.orange)
                
                Spacer()
            }
        }
    }
    
    private var header: some View {
        OnboardingHeaderView(header: "Add categories", description: "You can add categories later in settings")
    }
    
    private var addSection: some View {
        Section {
            NavigationLink("Add category") {
                AddCategoryView(selectedCategory: .constant(.init()), insert: false, colors: usedColors, unusedColors: unusedColors, oklch: OKLCH(lightness: colorScheme.colorLightness, chroma: CategoryColorValues.chroma))
                    .onAppear {
                        withAnimation {
                            showOverlay = false
                        }
                    }
                    .onDisappear {
                        withAnimation {
                            showOverlay = true
                        }
                    }
                    .tint(.orange)
            }
        }
    }
    
    private var categoriesSection: some View {
        Section {
            if categories.isEmpty {
                Button("Import existing data") {
                    presentImportSheet.toggle()
                }
                .tint(.orange)
            }
            
            ForEach(categories) { category in
                HStack {
                    Image(systemName: "circle.fill")
                        .font(.title)
                        .foregroundColor(Color[category.color ?? ""])
                    
                    Text(category.name ?? "Error")
                        .padding(.vertical)
                }
            }
        }
    }
    
    private func importJSON(_ result: Result<URL, Error>) {
        switch result {
        case .success(let url):
            if let imported = cdm.importJSON(url) {
                switch imported {
                case 0:
                    HapticManager.shared.notification(.error)
                default:
                    HapticManager.shared.notification(.success)
                    withAnimation {
                        screen += 1
                    }
                }
            }
        case .failure(let failure):
            ErrorType(error: failure).publish()
        }
    }
}
