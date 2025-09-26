    //
    //  CategoryMgtView.swift
    //  NameCard
    //
    //  Created by YiJou  on 2025/9/23.
    //

import SwiftUI
import SwiftData

struct CategoryMgtView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \ContactCategory.name) private var categories: [ContactCategory]
    @State private var showingNewAddCategory = false
    @State private var showingNewDeleteAlert = false
    @State private var categoryToDelete: ContactCategory?
    
    let people = Person.sampleData
    
    var teachersSorted: [Person] {
        people.filter { $0.type == .teacher }.sorted { $0.name < $1.name }
    }
    
    var studentsSorted: [Person] {
        people.filter { $0.type == .student }.sorted { $0.name < $1.name }
    }
    
    var body: some View {
        NavigationStack {
            List {
                Section("Teachers") {
                    ForEach(teachersSorted) { person in
                        NavigationLink(destination: PersonDetailView(person: person)) {
                            PersonRowView(person: person)
                        }
                    }
                }
                
                Section("Students") {
                    ForEach(studentsSorted) { person in
                        NavigationLink(destination: PersonDetailView(person: person)) {
                            PersonRowView(person: person)
                        }
                    }
                }
                
                Section {
                    ForEach(categories) { category in
                        NavigationLink(destination: CategoryContactsView(category: category)) {
                            HStack{
                                Text(category.name)
                                Spacer()
                                Text("\(category.contacts.count)")
                                    .foregroundStyle(.secondary)
                                    .font(.caption)
                            }
                        }
                    }
                    
                    .onDelete(perform: deleteNewCategory)
                    
                    if categories.isEmpty {
                        Text("No categories yet.")
                            .foregroundStyle(.secondary)
                    }
                    
                } header: {
                    HStack{
                        Text("CONTACTS")
                        Spacer()
                        Button(action: {
                            showingNewAddCategory = true
                        }) {
                            Image(systemName: "plus.circle.fill")
                                .foregroundStyle(.blue)
                                .font(.title3)
                        }
                    }
                }
            }
            .navigationTitle("Directory")
            .sheet(isPresented: $showingNewAddCategory) {
                AddNewCategoryView()
            }
            .alert("Delete Category", isPresented: $showingNewDeleteAlert) {
                Button("Cancel", role: .cancel) {
                    categoryToDelete = nil
                }
                Button("Delete", role: .destructive){
                    if let category = categoryToDelete {
                        deleteNewCategory(category)
                    }
                }
            } message: {
                Text("Are you sure you want to delete \(categoryToDelete?.name ?? "")?")
            }
        }
    }
    
    private func deleteNewCategory(at offsets: IndexSet) {
        for index in offsets {
            categoryToDelete = categories[index]
            showingNewDeleteAlert = true
        }
    }
    
    private func deleteNewCategory(_ category: ContactCategory) {
        modelContext.delete(category)
        
        try? modelContext.save()
        
        categoryToDelete = nil
    }
}

struct AddNewCategoryView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    
    @State private var newCategoryName: String = ""
    @State private var showingAlert: Bool = false
    @State private var alertMessage = ""
    
    var body: some View {
        NavigationStack{
            VStack{
                Text("Category Name")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                TextField("Enter Category Name", text: $newCategoryName)
                    .padding()
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                    .font(.body)
                
            }
            .padding(.horizontal)
            .padding(.top)
            
            Spacer()
            
            
                .navigationTitle(Text("Add New Category"))
                .navigationBarTitleDisplayMode(.inline)
                .toolbar{
                    ToolbarItem(placement: .navigationBarLeading) {
                        Button("Cancel"){
                            dismiss()
                        }
                    }
                    ToolbarItem(placement: .navigationBarTrailing) {
                        Button("Save"){
                            saveNewCategory()
                        }
                    }
                }
        }
    }
    
    private func saveNewCategory() {
        let newCategory = ContactCategory(
            id: UUID(),
            name: newCategoryName
        )
        
        modelContext.insert(newCategory)
        
        try? modelContext.save()
        
        dismiss()
    }
}

struct CategoryContactsView: View {
    let category: ContactCategory
    
    var body: some View {
        List{
            ForEach(category.contacts.sorted { $0.name < $1.name }) { contact in
                VStack(alignment: .leading) {
                    Text(contact.name)
                        .font(.headline)
                    if !contact.title.isEmpty {
                        Text(contact.title)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
                .padding(.vertical, 4)
            }
        }
        .navigationTitle(category.name)
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    CategoryMgtView()
}
