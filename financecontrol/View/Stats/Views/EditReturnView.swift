//
//  EditReturnView.swift
//  financecontrol
//
//  Created by PinkXaciD on R 5/12/05.
//

import SwiftUI

struct EditReturnView: View {
    @Environment(\.dismiss) private var dismiss
    
    @AppStorage(UDKey.color.rawValue)
    private var tint: TintColor = .orange
    
    @EnvironmentObject
    private var cdm: CoreDataModel
    
    @StateObject
    private var vm: EditReturnViewModel
    
    var spending: SpendingEntity
    
    @State
    private var showConfirmationDialog: Bool = false
    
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
                
                deleteButton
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
                .onAppear {
                    focusedField = .amount
                }
            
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
            DatePicker("Date", selection: $vm.date, in: spending.wrappedDate...Date.now);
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
    
    private var deleteButton: some View {
        Section {
            Button("Delete", role: .destructive) {
                showConfirmationDialog.toggle()
            }
            .confirmationDialog("Delete this return?", isPresented: $showConfirmationDialog, titleVisibility: .visible) {
                Button("Delete", role: .destructive) {
                    dismiss()
                    cdm.deleteReturn(spendingReturn: vm.returnEntity)
                }
            } message: {
                Text("You can't undo this action.")
            }
        }
    }
    
    private var trailingToolbar: ToolbarItem<Void, some View> {
        ToolbarItem(placement: .confirmationAction) {
            Button {
                dismiss()
                vm.editFromSpending(spending: spending)
            } label: {
                Label("Save", systemImage: "checkmark")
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
    
    private var keyboardToolbar: ToolbarItemGroup<some View> {
        hideKeyboardToolbar {
            clearFocus()
        }
    }
}

extension EditReturnView {
    init(returnEntity: ReturnEntity, spending: SpendingEntity, cdm: CoreDataModel, rvm: RatesViewModel) {
        self.spending = spending
        self._vm = .init(wrappedValue: .init(returnEntity: returnEntity, cdm: cdm, rvm: rvm))
    }
    
    private func clearFocus() {
        focusedField = .none
    }
}

