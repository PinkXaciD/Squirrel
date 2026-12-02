//
//  AddReturnView.swift
//  Squirrel
//
//  Created by PinkXaciD on 2023/11/30.
//

import SwiftUI

struct AddReturnView: View {
    @Environment(\.dismiss)
    private var dismiss
    
    @AppStorage(UDKey.color.rawValue)
    private var tint: TintColor = .orange
    
    var spending: SpendingEntity
    
    @StateObject
    private var vm: AddReturnViewModel
    
    enum Field {
        case amount, name
    }
    
    @FocusState
    private var focusedField: Field?
    
    var body: some View {
        NavigationView {
            List {
                mainSection
                
                commentSection
                
                addFullButton
            }
            .toolbar {
                leadingToolbar
                
                trailingToolbar
            }
            .toolbar { // Top padding for the iPhone Duo
                ToolbarItem(placement: .title) {
                    Rectangle()
                        .opacity(0)
                }
            }
            .addKeyboardToolbar(showToolbar: focusedField != nil && UIDevice.current.isIPhone) {
                clearFocus()
            }
            .onAppear {
                focusedField = .amount
            }
            .navigationBarTitleDisplayMode(.inline)
        }
    }
    
    private var header: some View {
        VStack(alignment: .center, spacing: 8) {
            if vm.currency != spending.wrappedCurrency {
                Text(vm.doubleAmount.formatted(.currency(code: spending.wrappedCurrency)))
                    .font(.system(.title, design: .rounded).bold())
                    .opacity(0.8)
                    .transition(.opacity)
                    .padding(.bottom, 20)
            }
            
            TextField("Amount", text: $vm.amount)
                .focused($focusedField, equals: .amount)
                .currencyFormatted($vm.amount, currencyCode: vm.currency)
                .spendingAmountTextFieldStyle()
            
            CurrencySelector(currency: $vm.currency, spacer: false)
                .font(.body)
        }
        .textCase(nil)
        .foregroundColor(tint.getColor())
        .frame(maxWidth: .infinity)
        .listRowInsets(.init(top: 10, leading: 0, bottom: 40, trailing: 0))
    }
    
    private var mainSection: some View {
        Section(header: header) {
            DatePicker("Date", selection: $vm.date, in: spending.wrappedDate...Date.now)
        }
    }
    
    private var commentSection: some View {
        Section {
            if #available(iOS 16.0, *) {
                TextField("Comment", text: $vm.name, axis: .vertical)
                    .focused($focusedField, equals: .name)
            } else {
                TextField("Comment", text: $vm.name)
                    .focused($focusedField, equals: .name)
            }
        } header: {
            Text("Comment")
        }
    }
    
    private var addFullButton: some View {
        Section {
            Button("Return full amount") {
                vm.addFull()
            }
            .disabled(spending.amountWithReturns == 0 || (Double(truncating: NumberFormatter.standard.number(from: vm.amount) ?? 0)) == spending.amountWithReturns)
        }
    }
    
    private var textFieldOverlay: some View {
        RoundedRectangle(cornerRadius: 10)
            .stroke(Color(uiColor: UIColor.secondarySystemGroupedBackground), lineWidth: 1)
    }
    
    private var trailingToolbar: ToolbarItem<Void, some View> {
        ToolbarItem(placement: .confirmationAction) {
            Button {
                vm.done()
                dismiss()
            } label: {
                Label("Add", systemImage: "checkmark")
            }
            .disabled(vm.validate())
            .labelStyle(toolbarLabelStyle)
        }
    }
    
    private var leadingToolbar: ToolbarItem<Void, some View> {
        ToolbarItem(placement: .cancellationAction) {
            Button {
                dismiss()
            } label: {
                Label("Cancel", systemImage: "xmark")
            }
            .labelStyle(toolbarLabelStyle)
        }
    }
}

extension AddReturnView {
    internal init(spending: SpendingEntity, cdm: CoreDataModel, rvm: RatesViewModel) {
        self.spending = spending
        self._vm = .init(wrappedValue: .init(spending: spending, cdm: cdm, rvm: rvm))
    }
    
    private func clearFocus() {
        focusedField = .none
    }
}
