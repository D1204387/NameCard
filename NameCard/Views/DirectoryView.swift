    //
    //  DirectoryView.swift
    //  NameCard
    //
    //  Created by YiJou  on 2025/9/22.
    //

import SwiftUI
import SwiftData

struct DirectoryView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \ContactCategory.name) private var categories: [ContactCategory]
    @Query(sort: \StoredContact.name) private var contacts: [StoredContact]
    
    @State private var showingAddContact = false
    @State private var showingAddCategory = false
    
    let people = Person.sampleData // 直接存取靜態屬性
    
    var teacherSorted: [Person] {
        people.filter { $0.type == .teacher}.sorted { $0.name < $1.name }
    }
    
    var studentSorted: [Person] {
        people.filter { $0.type == .student}.sorted { $0.name < $1.name }
    }
    
    var body: some View {
        NavigationStack {
            List {
                    // Teachers Section
                Section("Teachers") {
                    ForEach(teacherSorted) { person in
                        NavigationLink(destination: PersonDetailView(person: person)) {
                            PersonRowView(person: person)
                        }
                    }
                }
                    // Students Section
                Section("Students") {
                    ForEach(studentSorted) { person in
                        NavigationLink(destination: PersonDetailView(person: person)) {
                            PersonRowView(person: person)
                        }
                    }
                }
                    // Contacts Section
                Section("Contacts") {
                        // 顯示所有聯絡人
                    ForEach(contacts.sorted(by: {$0.name < $1.name})) { contact in
                        NavigationLink(destination: ContactDetailView(contact: contact)) {
                            ContactRowView(contact: contact)
                        }
                    }
                    .onDelete(perform: deleteContacts)
                    
                        // 如果沒有聯絡人，顯示提示
                    if contacts.isEmpty {
                        Text("No contacts yet.")
                            .foregroundStyle(.secondary)
                            .padding(.vertical, 8)
                    }
                }
            }
            .navigationTitle("Directory")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {showingAddContact = true}){
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingAddContact) {
                AddContactView()
            }
        }
    }
    
    private func deleteContacts(_ offsets: IndexSet) {
        for index in offsets {
            let sortedContacts = contacts.sorted(by: { $0.name < $1.name })
            modelContext.delete(sortedContacts[index])
        }
    }
}

struct ContactRowView: View {
    let contact: StoredContact
    
    var body: some View {
        HStack {
            Text(contact.name)
                .font(.headline)
            Spacer()
            Image(systemName: "person.crop.rectangle")
                .foregroundStyle(.blue)
        }
        .padding(.vertical, 2)
    }
}

struct ContactDetailView: View {
    @Environment(\.modelContext) private var modelContext
    
    let contact: StoredContact
    @State private var showingEditContact = false
    
    var body: some View {
        Form {
            Section {
                LabeledContent("Name", value: contact.name)
                
                if !contact.title.isEmpty {
                    LabeledContent("Title", value: contact.title)
                }
                
                if !contact.email.isEmpty {
                    LabeledContent("Email") {
                        Text(contact.email)
                            .foregroundStyle(.blue)
                    }
                }
                
                if let category = contact.category {
                    LabeledContent("Category", value: category.name)
                }
            }
        }
        
        .navigationTitle(contact.name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button("Edit") {
                    showingEditContact = true
                }
            }
        }
        .sheet(isPresented: $showingEditContact) {
            NavigationStack {
                EditContactView(contact: contact)
            }
        }
    }
}

struct AddContactView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Query private var categories: [ContactCategory]
    
    @State private var name = ""
    @State private var title = ""
    @State private var email = ""
    @State private var selectedCategory: ContactCategory?
    @State private var showingAddCategory = false
    
    var body: some View {
        NavigationStack{
            Form {
                Section(header: Text("Contact Information")) {
                    TextField("Name", text: $name)
                    TextField("Title", text: $title)
                    TextField("Email", text: $email)
                }
                
                Section("Category") {
                    Picker("Category", selection: $selectedCategory) {
                        Text("None").tag(nil as ContactCategory?)
                        ForEach(categories) { category in
                            Text(category.name).tag(category as ContactCategory?)
                        }
                    }
                    Button("Add Category") {
                        showingAddCategory = true
                    }
                }
            }
            .navigationTitle("Add Contact")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar{
                ToolbarItem(placement: .navigationBarLeading){
                    Button("Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing){
                    Button("Save") {
                        saveContact()
                    }
                    .disabled(name.isEmpty)
                }
            }
            .sheet(isPresented: $showingAddCategory) {
                AddCategoryView()
            }
        }
    }
    
    private func saveContact() {
        let newContact = StoredContact(
            id: UUID(),
            name: name,
            title: title,
            email: email
        )
        newContact.category = selectedCategory
        
        modelContext.insert(newContact)
        
        do{
            try modelContext.save()
        } catch {
            print("Failed to save contact: \(error)")
        }
        dismiss()
    }
}


struct EditContactView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Query private var categories: [ContactCategory]
    
    let contact: StoredContact
    @State private var name: String
    @State private var title: String
    @State private var email: String
    @State private var selectedCategory: ContactCategory?
    @State private var showingDeleteAlert = false
    
    init(contact: StoredContact){
        self.contact = contact
        _name = State(initialValue: contact.name)
        _title = State(initialValue: contact.title)
        _email = State(initialValue: contact.email)
        _selectedCategory = State(initialValue: contact.category)
    }
    
    var body: some View {
        Form {
            Section("Contact Information") {
                TextField("Name", text: $name)
                TextField("Title", text: $title)
                TextField("Email", text: $email)
            }
            
            Section("Category") {
                Picker("Category", selection: $selectedCategory) {
                    Text("None").tag(nil as ContactCategory?)
                    ForEach(categories) { category in
                        Text(category.name)
                            .tag(category as ContactCategory?)
                    }
                }
            }
            
            Section {
                Button(role: .destructive) {
                    showingDeleteAlert = true
                } label: {
                    HStack {
                        Spacer()
                        Text("Delete Contact")
                        Spacer()
                    }
                }
            }
        }
        .navigationTitle("Edit Contact")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar{
            ToolbarItem(placement: .navigationBarLeading) {
                Button("Cancel"){
                    dismiss()
                }
            }
            
            ToolbarItem(placement: .navigationBarTrailing) {
                Button("Save"){
                    updateContact()
                }
                .disabled(name.isEmpty)
            }
        }
        .alert("Delete Contact", isPresented: $showingDeleteAlert) {
            Button("Cancel", role: .cancel) {}
            Button("Delete", role: .destructive) {
                deleteContact()
            }
        } message: {
            Text("Are you sure you want to delete this contact?")
        }
    }
    
    private func updateContact() {
        contact.name = name
        contact.title = title
        contact.email = email
        contact.category = selectedCategory
        
        do {
            try modelContext.save()
        } catch {
            print("Failed to update contact: \(error)")
        }
        dismiss()
    }
    
    private func deleteContact() {
        modelContext.delete(contact)
        
        do {
            try modelContext.save()
        } catch {
            print("Failed to delete contact: \(error)")
        }
        dismiss()
    }
}

struct AddCategoryView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    
    @State private var categoryName = ""
    
    var body: some View {
        NavigationStack {
            Form {
                Section("Category Name") {
                    TextField("Enter category Name", text: $categoryName)
                }
            }
            .navigationTitle("New Category")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        saveCategory()
                    }
                    .disabled(categoryName.isEmpty)
                }
            }
        }
    }
    
    private func saveCategory() {
        let newCategory = ContactCategory(
            id: UUID(),
            name: categoryName
        )
        
        modelContext.insert(newCategory)
        
        do {
            try modelContext.save()
        } catch {
            print("Failed to save category: \(error)")
        }
        
        dismiss()
    }
}

#Preview {
    DirectoryView()
        .modelContainer(for: [StoredContact.self, ContactCategory.self], inMemory: true)
}
