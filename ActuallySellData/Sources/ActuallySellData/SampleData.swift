import Foundation
import SwiftData

public struct SampleData {
    @MainActor
    public static func populate(context: ModelContext) {
        // Companies
        let acme = Company(name: "Acme Corp", domain: "acme.com", industry: "Technology")
        let globex = Company(name: "Globex Inc", domain: "globex.io", industry: "Finance")
        let initech = Company(name: "Initech", domain: "initech.com", industry: "Software")
        let waystar = Company(name: "Waystar Royco", domain: "waystar.com", industry: "Media")

        [acme, globex, initech, waystar].forEach { context.insert($0) }

        // Contacts
        let alice = Contact(firstName: "Alice", lastName: "Johnson", email: "alice@acme.com", phone: "+1 555-0101", jobTitle: "CTO", company: acme)
        let bob = Contact(firstName: "Bob", lastName: "Smith", email: "bob@globex.io", phone: "+1 555-0102", jobTitle: "VP Engineering", company: globex)
        let carol = Contact(firstName: "Carol", lastName: "Williams", email: "carol@initech.com", jobTitle: "Head of Product", company: initech)
        let dave = Contact(firstName: "Dave", lastName: "Brown", email: "dave@waystar.com", phone: "+1 555-0104", jobTitle: "Director of Operations", company: waystar)
        let eve = Contact(firstName: "Eve", lastName: "Davis", email: "eve@acme.com", jobTitle: "Engineering Manager", company: acme)

        [alice, bob, carol, dave, eve].forEach { context.insert($0) }

        // Get the default pipeline and stages
        let pipelineDescriptor = FetchDescriptor<Pipeline>(predicate: #Predicate { $0.isDefault })
        guard let pipeline = try? context.fetch(pipelineDescriptor).first else { return }
        let stages = pipeline.sortedStages

        guard stages.count >= 6 else { return }

        // Deals
        let deal1 = Deal(title: "Acme Enterprise License", value: 75000, expectedCloseDate: Calendar.current.date(byAdding: .day, value: 30, to: .now), stage: stages[2], pipeline: pipeline, company: acme)
        deal1.contacts = [alice, eve]
        deal1.probability = 60

        let deal2 = Deal(title: "Globex Platform Migration", value: 120000, expectedCloseDate: Calendar.current.date(byAdding: .day, value: 14, to: .now), stage: stages[3], pipeline: pipeline, company: globex)
        deal2.contacts = [bob]
        deal2.probability = 80

        let deal3 = Deal(title: "Initech Consulting", value: 25000, expectedCloseDate: Calendar.current.date(byAdding: .day, value: 60, to: .now), stage: stages[0], pipeline: pipeline, company: initech)
        deal3.contacts = [carol]
        deal3.probability = 20

        let deal4 = Deal(title: "Waystar Annual Contract", value: 200000, stage: stages[4], pipeline: pipeline, company: waystar)
        deal4.contacts = [dave]
        deal4.probability = 100
        deal4.isWon = true
        deal4.closedDate = Calendar.current.date(byAdding: .day, value: -7, to: .now)

        let deal5 = Deal(title: "Acme Pilot Program", value: 15000, stage: stages[1], pipeline: pipeline, company: acme)
        deal5.contacts = [alice]
        deal5.probability = 40

        [deal1, deal2, deal3, deal4, deal5].forEach { context.insert($0) }

        // Tasks
        let task1 = TaskItem(title: "Follow up with Alice on proposal", dueDate: Calendar.current.date(byAdding: .day, value: 1, to: .now), priority: .high, contact: alice, deal: deal1)
        let task2 = TaskItem(title: "Prepare demo for Globex team", dueDate: Calendar.current.date(byAdding: .day, value: 3, to: .now), priority: .high, contact: bob, deal: deal2)
        let task3 = TaskItem(title: "Send pricing sheet to Carol", dueDate: .now, priority: .medium, contact: carol, deal: deal3)
        let task4 = TaskItem(title: "Schedule quarterly review with Waystar", dueDate: Calendar.current.date(byAdding: .day, value: 7, to: .now), priority: .low, contact: dave)
        let task5 = TaskItem(title: "Update CRM notes for Acme pilot", priority: .low, deal: deal5)

        [task1, task2, task3, task4, task5].forEach { context.insert($0) }

        // Notes
        let note1 = Note(title: "Acme Meeting Notes", body: "Discussed enterprise requirements. They need SSO integration and custom reporting. Alice will send tech specs by Friday.", contact: alice, deal: deal1)
        let note2 = Note(title: "Globex Migration Timeline", body: "Bob confirmed Q2 timeline. They want to start with staging environment first. Budget approved by finance team.", contact: bob, deal: deal2)
        let note3 = Note(title: "Waystar Contract Renewal", body: "Annual contract renewed at 15% increase. Dave mentioned expansion to APAC region next year.", contact: dave, company: waystar)

        [note1, note2, note3].forEach { context.insert($0) }

        // Activities
        let activities: [Activity] = [
            Activity(type: .meeting, summary: "Discovery call with Acme team", contact: alice, deal: deal1, company: acme),
            Activity(type: .email, summary: "Sent proposal to Globex", contact: bob, deal: deal2, company: globex),
            Activity(type: .call, summary: "Follow-up call with Carol", contact: carol, deal: deal3, company: initech),
            Activity(type: .completed, summary: "Waystar deal closed won", contact: dave, deal: deal4, company: waystar),
            Activity(type: .stageChange, summary: "Acme deal moved to Proposal", deal: deal1, company: acme),
        ]
        activities.forEach { context.insert($0) }

        // Tags
        let enterprise = Tag(name: "Enterprise", color: "#3B82F6")
        let priority = Tag(name: "Priority", color: "#EF4444")
        let newBusiness = Tag(name: "New Business", color: "#22C55E")

        [enterprise, priority, newBusiness].forEach { context.insert($0) }

        try? context.save()
    }
}
