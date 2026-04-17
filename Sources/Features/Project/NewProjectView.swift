import SwiftUI

struct NewProjectView: View {
    @EnvironmentObject var appState: AppState
    @Environment(\.dismiss) private var dismiss
    @State private var projectName: String = "MyDocument"
    @State private var selectedTemplate: ProjectManager.ProjectTemplate?
    @State private var showError = false
    @State private var errorMessage = ""

    private let templates = ProjectManager.templates

    var body: some View {
        VStack(spacing: 0) {
            header
            Divider()
            content
            Divider()
            footer
        }
        .frame(width: 560, height: 480)
        .alert("Error", isPresented: $showError) {
            Button("OK") {}
        } message: {
            Text(errorMessage)
        }
    }

    private var header: some View {
        VStack(spacing: 4) {
            Text("New LaTeX Project")
                .font(.title2.weight(.semibold))
            Text("Choose a template and name for your project")
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
        .padding(.vertical, 16)
    }

    private var content: some View {
        VStack(spacing: 16) {
            HStack {
                Text("Project Name:")
                    .frame(width: 100, alignment: .trailing)
                TextField("Project name", text: $projectName)
                    .textFieldStyle(.roundedBorder)
            }
            .padding(.horizontal, 24)

            ScrollView {
                LazyVGrid(columns: [
                    GridItem(.adaptive(minimum: 140), spacing: 12)
                ], spacing: 12) {
                    ForEach(templates) { template in
                        TemplateCard(
                            template: template,
                            isSelected: selectedTemplate?.id == template.id,
                            onSelect: { selectedTemplate = template }
                        )
                    }
                }
                .padding(20)
            }
        }
        .padding(.top, 8)
    }

    private var footer: some View {
        HStack {
            Spacer()
            Button("Cancel") { dismiss() }
                .keyboardShortcut(.cancelAction)
            Button("Create") { createProject() }
                .keyboardShortcut(.defaultAction)
                .disabled(projectName.isEmpty || selectedTemplate == nil)
        }
        .padding(16)
    }

    private func createProject() {
        guard let template = selectedTemplate else { return }

        guard let parentURL = appState.projectManager.selectSaveLocation(suggestedName: projectName) else { return }

        do {
            let projectURL = try appState.projectManager.createProject(
                name: projectName,
                at: parentURL,
                template: template
            )
            appState.openProjectAt(projectURL)
            dismiss()
        } catch {
            errorMessage = error.localizedDescription
            showError = true
        }
    }
}

struct TemplateCard: View {
    let template: ProjectManager.ProjectTemplate
    let isSelected: Bool
    let onSelect: () -> Void

    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: template.icon)
                .font(.system(size: 28, weight: .light))
                .foregroundColor(isSelected ? .white : .accentColor)

            Text(template.name)
                .font(.system(size: 13, weight: .medium))
                .foregroundColor(isSelected ? .white : .primary)

            Text(template.description)
                .font(.system(size: 10))
                .foregroundColor(isSelected ? .white.opacity(0.8) : .secondary)
                .multilineTextAlignment(.center)
                .lineLimit(2)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .padding(.horizontal, 8)
        .background(
            RoundedRectangle(cornerRadius: 10)
                .fill(isSelected ? Color.accentColor : Color(nsColor: .controlBackgroundColor))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 10)
                .stroke(isSelected ? Color.accentColor : Color(nsColor: .separatorColor), lineWidth: 1)
        )
        .contentShape(Rectangle())
        .onTapGesture(perform: onSelect)
    }
}
