//
//  CategorySelector.swift
//  Squirrel
//
//  Created by PinkXaciD on 2023/07/13.
//

import SwiftUI
import Beige

struct CategorySelector: View {
    @Environment(\.dismiss)
    private var dismiss
    @Environment(\.colorScheme)
    private var colorScheme
    @Environment(\.colorSchemeContrast)
    private var colorSchemeContrast
    
    @EnvironmentObject
    private var cdm: CoreDataModel
    
    @Binding
    var selectedCategory: CategoryEntity?
    
    let categories: FetchedResults<CategoryEntity>
    @State private var editCategories: Bool = false
    @State private var showOther: Bool = false
    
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
        
        let favorites = categories.filter { $0.isFavorite }
        
        Menu {
            if favorites.isEmpty {
                if #available(iOS 16.0, *) { // This type of styling is supported from iOS 16
                    Button {} label: {
                        Text("Your favorite categories will be shown here")
                        
                        Text("You can add category to favorites from settings.")
                    }
                } else {
                    Text("No favorite categories. You can add them from settings.")
                }
            } else {
                Picker("Favorite categories", selection: $selectedCategory) {
                    ForEach(favorites) { category in
                        Text(category.name ?? "Error")
                            .tag(category)
                    }
                }
                .pickerStyle(.inline)
            }
                
            if !categories.isEmpty {
                Divider()
                
                showOtherButton
            }
            
            Divider()
            
            addNewButton
        } label: {
            Spacer()
            
            Text(selectedCategory?.name ?? "Select Category")
                .multilineTextAlignment(.trailing)
        }
        .background {
            Group {
                NavigationLink(isActive: $editCategories) {
                    AddCategoryView(
                        selectedCategory: $selectedCategory,
                        insert: true,
                        colors: usedColors,
                        unusedColors: unusedColors,
                        oklch: OKLCH(lightness: colorScheme.colorLightness, chroma: CategoryColorValues.chroma)
                    )
                    .environmentObject(cdm)
                } label: {
                    EmptyView()
                }
                
                NavigationLink(isActive: $showOther) {
                    OtherCategorySelector(selectedCategory: $selectedCategory, categories: categories, usedColors: usedColors, unusedColors: unusedColors, colorScheme: colorScheme)
                        .environmentObject(cdm)
                } label: {
                    EmptyView()
                }
            }
            .disabled(true)
            .opacity(0)
        }
    }
    
    private var showOtherButton: some View {
        Button {
            showOther.toggle()
        } label: {
            HStack {
                Text("Other")
                Spacer()
                Image(systemName: "chevron.forward")
            }
        }
    }
    
    private var addNewButton: some View {
        Button {
            editCategories.toggle()
        } label: {
            HStack {
                Text("Add new")
                Spacer()
                Image(systemName: "chevron.forward")
            }
        }
    }
}

fileprivate struct OtherCategorySelector: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var cdm: CoreDataModel
    @Binding var selectedCategory: CategoryEntity?
    
    let categories: FetchedResults<CategoryEntity>
    let usedColors: [OKLCH]
    let unusedColors: [Double]
    let colorScheme: ColorScheme
    
    @State private var search: String = ""
    
    var body: some View {
        Group {
            let searchResult = searchFunc(search)
            
            if searchResult.isEmpty {
                CustomContentUnavailableView.search(search.trimmingCharacters(in: .whitespacesAndNewlines))
            } else {
                List {
                    ForEach(searchFunc(search)) { category in
                        makeButton(category)
                    }
                    
                    addNewSection
                }
            }
        }
        .searchable(text: $search, placement: getSearchBarPlacement(), prompt: "Search by name")
        .navigationTitle("Other")
        .navigationBarTitleDisplayMode(.inline)
    }
    
    private var addNewSection: some View {
        Section {
            NavigationLink {
                AddCategoryView(
                    selectedCategory: $selectedCategory,
                    insert: true,
                    colors: usedColors,
                    unusedColors: unusedColors,
                    oklch: OKLCH(lightness: colorScheme.colorLightness, chroma: CategoryColorValues.chroma)
                )
                .environmentObject(cdm)
            } label: {
                Text("Add new")
            }

        }
    }
    
    private func getSearchBarPlacement() -> SearchFieldPlacement {
        if #available(iOS 26.0, *) {
            return .automatic
        }
        
        return .navigationBarDrawer(displayMode: .always)
    }
    
    private func searchFunc(_ searchString: String) -> [CategoryEntity] {
        let trimmedSearch = searchString.trimmingCharacters(in: .whitespacesAndNewlines)
        
        if trimmedSearch.isEmpty {
            return categories.map { $0 }
        }
        
        return categories.filter { category in
            category.name?.localizedCaseInsensitiveContains(trimmedSearch) ?? false
        }
    }
    
    private func makeButton(_ category: CategoryEntity) -> some View {
        Button {
            self.selectedCategory = category
            dismiss()
        } label: {
            HStack {
                Image(systemName: "circle.fill")
                    .font(.title)
                    .foregroundColor(Color[category.color ?? "nil"])
                
                Text(category.name ?? "Error")
                    .foregroundColor(.primary)
                
                Spacer()
                
                Image(systemName: "checkmark")
                    .font(.body.bold())
                    .opacity(self.selectedCategory?.id == category.id ? 1 : 0)
            }
        }
    }
}

//struct CategorySelector_Previews: PreviewProvider {
//    static var previews: some View {
//        @State var category: UUID = UUID()
//        CategorySelector(selectedCategory: $category)
//            .environmentObject(CoreDataModel())
//    }
//}
