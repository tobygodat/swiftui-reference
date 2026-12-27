import SwiftUI

struct Page: Identifiable {
    let id: Int
    let font: Font
    let samples: [String]
}

/// Ordinary strings of our own, one page for each font. Only the size of each whole string is recorded.
private let pages: [Page] = [
    Page(id: 0, font: Font.largeTitle, samples: [
        "Summary", "Journal", "18:05", "Portfolio", "Welcome", "86 kg", "Recipes", "€640.75", "Nice work", "Garden",
        "Hi, Zoe", "Focus", "Round 9", "My trips",
    ]),
    Page(id: 1, font: Font.title, samples: [
        "Summary", "Journal", "18:05", "Portfolio", "Welcome", "86 kg", "Recipes", "€640.75", "Nice work", "Garden",
        "Hi, Zoe", "Focus", "Round 9", "My trips",
    ]),
    Page(id: 2, font: Font.title2, samples: [
        "Welcome back, Priya", "My account", "Payment methods", "Visa ending in 4471", "Set as default",
        "Thursday, October 9", "11:20 PM", "Tonight's schedule", "Create a reminder", "Remind me later",
        "Are you sure?", "Discard draft", "Subtotal", "Shipping and handling", "Estimated tax: $12.36", "Place order",
        "Hourly forecast", "Rain expected by noon", "Wind 14 km/h", "Humidity 71%",
    ]),
    Page(id: 3, font: Font.title3, samples: [
        "Rain expected by noon", "Wind 14 km/h", "Humidity 71%", "Trending topics", "Follow", "1,206 followers",
        "Edited yesterday", "Load more comments", "Camera access is off", "Open system settings", "Storage almost full",
        "54.2 GB of 64 GB used", "Manage subscriptions", "Restore purchases", "Unlock everything", "Beginner yoga",
        "45 min, moderate", "Calories burned", "Weekly summary", "Personal best!",
    ]),
    Page(id: 4, font: Font.headline, samples: [
        "Calories burned", "Weekly summary", "Personal best!", "Distance: 5.27 km", "Pause", "Resume run", "Finish",
        "Saved for later", "Reading list", "Chapter 7: The Harbor", "Page 118 of 402", "Adjust text size", "Bookmarks",
        "Highlights", "Family sharing", "Add another child", "Bus 42 towards Market Square", "Arrives in 6 min",
        "Platform 3", "Change route",
    ]),
    Page(id: 5, font: Font.subheadline, samples: [
        "Arrives in 6 min", "Platform 3", "Change route", "Avoid highways", "Parking available", "Leave a tip",
        "Split the bill", "Your guests: 5", "Scan the receipt", "Categories", "Transport", "Eating out",
        "Balance on 30 June", "£1,075.60", "Send money", "Request sent", "Pending approval", "Approve", "Decline",
        "Draft invoice",
    ]),
    Page(id: 6, font: Font.body, samples: [
        "Approve", "Decline", "Draft invoice", "Client name", "Project timeline", "Milestone reached",
        "Overdue by 2 days", "Team workspace", "Quick actions", "Duplicate", "Move to folder", "Untitled document",
        "Import contacts", "Mute conversation", "Voice memo", "Recording 00:37", "Low power mode", "Find my keys",
        "Bluetooth", "Nearby devices",
    ]),
    Page(id: 7, font: Font.callout, samples: [
        "Find my keys", "Bluetooth", "Nearby devices", "Update available", "Install tonight", "Learn more",
        "HELP CENTER", "Frequently asked questions", "Report a problem", "Thanks for your feedback", "Log out",
        "Welcome back, Priya", "My account", "Payment methods", "Visa ending in 4471", "Set as default",
        "Thursday, October 9", "11:20 PM", "Tonight's schedule", "Create a reminder",
    ]),
    Page(id: 8, font: Font.footnote, samples: [
        "11:20 PM", "Tonight's schedule", "Create a reminder", "Remind me later", "Are you sure?", "Discard draft",
        "Subtotal", "Shipping and handling", "Estimated tax: $12.36", "Place order", "Hourly forecast",
        "Rain expected by noon", "Wind 14 km/h", "Humidity 71%", "Trending topics", "Follow", "1,206 followers",
        "Edited yesterday", "Load more comments", "Camera access is off",
    ]),
    Page(id: 9, font: Font.caption, samples: [
        "Edited yesterday", "Load more comments", "Camera access is off", "Open system settings", "Storage almost full",
        "54.2 GB of 64 GB used", "Manage subscriptions", "Restore purchases", "Unlock everything", "Beginner yoga",
        "45 min, moderate", "Calories burned", "Weekly summary", "Personal best!", "Distance: 5.27 km", "Pause",
        "Resume run", "Finish", "Saved for later", "Reading list",
    ]),
    Page(id: 10, font: Font.caption2, samples: [
        "Finish", "Saved for later", "Reading list", "Chapter 7: The Harbor", "Page 118 of 402", "Adjust text size",
        "Bookmarks", "Highlights", "Family sharing", "Add another child", "Bus 42 towards Market Square",
        "Arrives in 6 min", "Platform 3", "Change route", "Avoid highways", "Parking available", "Leave a tip",
        "Split the bill", "Your guests: 5", "Scan the receipt",
    ]),
    Page(id: 11, font: Font.largeTitle.weight(.bold), samples: [
        "Summary", "Journal", "18:05", "Portfolio", "Welcome", "86 kg", "Recipes", "€640.75", "Nice work", "Garden",
        "Hi, Zoe", "Focus", "Round 9", "My trips",
    ]),
    Page(id: 12, font: Font.title.weight(.bold), samples: [
        "Summary", "Journal", "18:05", "Portfolio", "Welcome", "86 kg", "Recipes", "€640.75", "Nice work", "Garden",
        "Hi, Zoe", "Focus", "Round 9", "My trips",
    ]),
    Page(id: 13, font: Font.title2.weight(.bold), samples: [
        "Split the bill", "Your guests: 5", "Scan the receipt", "Categories", "Transport", "Eating out",
        "Balance on 30 June", "£1,075.60", "Send money", "Request sent", "Pending approval", "Approve", "Decline",
        "Draft invoice", "Client name", "Project timeline", "Milestone reached", "Overdue by 2 days", "Team workspace",
        "Quick actions",
    ]),
    Page(id: 14, font: Font.title3.weight(.semibold), samples: [
        "Overdue by 2 days", "Team workspace", "Quick actions", "Duplicate", "Move to folder", "Untitled document",
        "Import contacts", "Mute conversation", "Voice memo", "Recording 00:37", "Low power mode", "Find my keys",
        "Bluetooth", "Nearby devices", "Update available", "Install tonight", "Learn more", "HELP CENTER",
        "Frequently asked questions", "Report a problem",
    ]),
    Page(id: 15, font: Font.body.weight(.medium), samples: [
        "HELP CENTER", "Frequently asked questions", "Report a problem", "Thanks for your feedback", "Log out",
        "Welcome back, Priya", "My account", "Payment methods", "Visa ending in 4471", "Set as default",
        "Thursday, October 9", "11:20 PM", "Tonight's schedule", "Create a reminder", "Remind me later",
        "Are you sure?", "Discard draft", "Subtotal", "Shipping and handling", "Estimated tax: $12.36",
    ]),
    Page(id: 16, font: Font.body.weight(.semibold), samples: [
        "Subtotal", "Shipping and handling", "Estimated tax: $12.36", "Place order", "Hourly forecast",
        "Rain expected by noon", "Wind 14 km/h", "Humidity 71%", "Trending topics", "Follow", "1,206 followers",
        "Edited yesterday", "Load more comments", "Camera access is off", "Open system settings", "Storage almost full",
        "54.2 GB of 64 GB used", "Manage subscriptions", "Restore purchases", "Unlock everything",
    ]),
    Page(id: 17, font: Font.body.weight(.bold), samples: [
        "Manage subscriptions", "Restore purchases", "Unlock everything", "Beginner yoga", "45 min, moderate",
        "Calories burned", "Weekly summary", "Personal best!", "Distance: 5.27 km", "Pause", "Resume run", "Finish",
        "Saved for later", "Reading list", "Chapter 7: The Harbor", "Page 118 of 402", "Adjust text size", "Bookmarks",
        "Highlights", "Family sharing",
    ]),
    Page(id: 18, font: Font.callout.weight(.semibold), samples: [
        "Bookmarks", "Highlights", "Family sharing", "Add another child", "Bus 42 towards Market Square",
        "Arrives in 6 min", "Platform 3", "Change route", "Avoid highways", "Parking available", "Leave a tip",
        "Split the bill", "Your guests: 5", "Scan the receipt", "Categories", "Transport", "Eating out",
        "Balance on 30 June", "£1,075.60", "Send money",
    ]),
    Page(id: 19, font: Font.subheadline.weight(.medium), samples: [
        "Balance on 30 June", "£1,075.60", "Send money", "Request sent", "Pending approval", "Approve", "Decline",
        "Draft invoice", "Client name", "Project timeline", "Milestone reached", "Overdue by 2 days", "Team workspace",
        "Quick actions", "Duplicate", "Move to folder", "Untitled document", "Import contacts", "Mute conversation",
        "Voice memo",
    ]),
    Page(id: 20, font: Font.subheadline.weight(.semibold), samples: [
        "Import contacts", "Mute conversation", "Voice memo", "Recording 00:37", "Low power mode", "Find my keys",
        "Bluetooth", "Nearby devices", "Update available", "Install tonight", "Learn more", "HELP CENTER",
        "Frequently asked questions", "Report a problem", "Thanks for your feedback", "Log out", "Welcome back, Priya",
        "My account", "Payment methods", "Visa ending in 4471",
    ]),
    Page(id: 21, font: Font.footnote.weight(.medium), samples: [
        "My account", "Payment methods", "Visa ending in 4471", "Set as default", "Thursday, October 9", "11:20 PM",
        "Tonight's schedule", "Create a reminder", "Remind me later", "Are you sure?", "Discard draft", "Subtotal",
        "Shipping and handling", "Estimated tax: $12.36", "Place order", "Hourly forecast", "Rain expected by noon",
        "Wind 14 km/h", "Humidity 71%", "Trending topics",
    ]),
    Page(id: 22, font: Font.footnote.weight(.semibold), samples: [
        "Wind 14 km/h", "Humidity 71%", "Trending topics", "Follow", "1,206 followers", "Edited yesterday",
        "Load more comments", "Camera access is off", "Open system settings", "Storage almost full",
        "54.2 GB of 64 GB used", "Manage subscriptions", "Restore purchases", "Unlock everything", "Beginner yoga",
        "45 min, moderate", "Calories burned", "Weekly summary", "Personal best!", "Distance: 5.27 km",
    ]),
    Page(id: 23, font: Font.caption.weight(.medium), samples: [
        "Weekly summary", "Personal best!", "Distance: 5.27 km", "Pause", "Resume run", "Finish", "Saved for later",
        "Reading list", "Chapter 7: The Harbor", "Page 118 of 402", "Adjust text size", "Bookmarks", "Highlights",
        "Family sharing", "Add another child", "Bus 42 towards Market Square", "Arrives in 6 min", "Platform 3",
        "Change route", "Avoid highways",
    ]),
    Page(id: 24, font: Font.caption.weight(.semibold), samples: [
        "Platform 3", "Change route", "Avoid highways", "Parking available", "Leave a tip", "Split the bill",
        "Your guests: 5", "Scan the receipt", "Categories", "Transport", "Eating out", "Balance on 30 June",
        "£1,075.60", "Send money", "Request sent", "Pending approval", "Approve", "Decline", "Draft invoice",
        "Client name",
    ]),
    Page(id: 25, font: Font.caption2.weight(.semibold), samples: [
        "Decline", "Draft invoice", "Client name", "Project timeline", "Milestone reached", "Overdue by 2 days",
        "Team workspace", "Quick actions", "Duplicate", "Move to folder", "Untitled document", "Import contacts",
        "Mute conversation", "Voice memo", "Recording 00:37", "Low power mode", "Find my keys", "Bluetooth",
        "Nearby devices", "Update available",
    ]),
    Page(id: 26, font: .system(size: 8), samples: [
        "Bluetooth", "Nearby devices", "Update available", "Install tonight", "Learn more", "HELP CENTER",
        "Frequently asked questions", "Report a problem", "Thanks for your feedback", "Log out", "Welcome back, Priya",
        "My account", "Payment methods", "Visa ending in 4471", "Set as default", "Thursday, October 9", "11:20 PM",
        "Tonight's schedule", "Create a reminder", "Remind me later",
    ]),
    Page(id: 27, font: .system(size: 12), samples: [
        "Tonight's schedule", "Create a reminder", "Remind me later", "Are you sure?", "Discard draft", "Subtotal",
        "Shipping and handling", "Estimated tax: $12.36", "Place order", "Hourly forecast", "Rain expected by noon",
        "Wind 14 km/h", "Humidity 71%", "Trending topics", "Follow", "1,206 followers", "Edited yesterday",
        "Load more comments", "Camera access is off", "Open system settings",
    ]),
    Page(id: 28, font: .system(size: 13, weight: .semibold), samples: [
        "Load more comments", "Camera access is off", "Open system settings", "Storage almost full",
        "54.2 GB of 64 GB used", "Manage subscriptions", "Restore purchases", "Unlock everything", "Beginner yoga",
        "45 min, moderate", "Calories burned", "Weekly summary", "Personal best!", "Distance: 5.27 km", "Pause",
        "Resume run", "Finish", "Saved for later", "Reading list", "Chapter 7: The Harbor",
    ]),
    Page(id: 29, font: .system(size: 16, weight: .bold), samples: [
        "Saved for later", "Reading list", "Chapter 7: The Harbor", "Page 118 of 402", "Adjust text size", "Bookmarks",
        "Highlights", "Family sharing", "Add another child", "Bus 42 towards Market Square", "Arrives in 6 min",
        "Platform 3", "Change route", "Avoid highways", "Parking available", "Leave a tip", "Split the bill",
        "Your guests: 5", "Scan the receipt", "Categories",
    ]),
    Page(id: 30, font: .system(size: 19), samples: [
        "Your guests: 5", "Scan the receipt", "Categories", "Transport", "Eating out", "Balance on 30 June",
        "£1,075.60", "Send money", "Request sent", "Pending approval", "Approve", "Decline", "Draft invoice",
        "Client name", "Project timeline", "Milestone reached", "Overdue by 2 days", "Team workspace", "Quick actions",
        "Duplicate",
    ]),
    Page(id: 31, font: .system(size: 20, weight: .bold), samples: [
        "Team workspace", "Quick actions", "Duplicate", "Move to folder", "Untitled document", "Import contacts",
        "Mute conversation", "Voice memo", "Recording 00:37", "Low power mode", "Find my keys", "Bluetooth",
        "Nearby devices", "Update available", "Install tonight", "Learn more", "HELP CENTER",
        "Frequently asked questions", "Report a problem", "Thanks for your feedback",
    ]),
    Page(id: 32, font: .system(size: 26, weight: .semibold), samples: [
        "Frequently asked questions", "Report a problem", "Thanks for your feedback", "Log out", "Welcome back, Priya",
        "My account", "Payment methods", "Visa ending in 4471", "Set as default", "Thursday, October 9", "11:20 PM",
        "Tonight's schedule", "Create a reminder", "Remind me later", "Are you sure?", "Discard draft", "Subtotal",
        "Shipping and handling", "Estimated tax: $12.36", "Place order",
    ]),
    Page(id: 33, font: .system(size: 32), samples: [
        "Summary", "Journal", "18:05", "Portfolio", "Welcome", "86 kg", "Recipes", "€640.75", "Nice work", "Garden",
        "Hi, Zoe", "Focus", "Round 9", "My trips",
    ]),
    Page(id: 34, font: .system(size: 44, weight: .bold), samples: [
        "Summary", "Journal", "18:05", "Portfolio", "Welcome", "86 kg", "Recipes", "€640.75", "Nice work", "Garden",
        "Hi, Zoe",
    ]),
    Page(id: 35, font: .system(size: 54), samples: [
        "Focus", "Round 9", "My trips", "Summary", "Journal", "18:05", "Portfolio", "Welcome",
    ]),
    Page(id: 36, font: .system(size: 64, weight: .heavy), samples: [
        "86 kg", "Recipes", "€640.75", "Nice work", "Garden", "Hi, Zoe", "Focus", "Round 9",
    ]),
    Page(id: 37, font: .system(.body, design: .rounded), samples: [
        "Shipping and handling", "Estimated tax: $12.36", "Place order", "Hourly forecast", "Rain expected by noon",
        "Wind 14 km/h", "Humidity 71%", "Trending topics", "Follow", "1,206 followers", "Edited yesterday",
        "Load more comments", "Camera access is off", "Open system settings", "Storage almost full",
        "54.2 GB of 64 GB used", "Manage subscriptions", "Restore purchases", "Unlock everything", "Beginner yoga",
    ]),
    Page(id: 38, font: .system(size: 34, weight: .bold, design: .rounded), samples: [
        "My trips", "Summary", "Journal", "18:05", "Portfolio", "Welcome", "86 kg", "Recipes", "€640.75", "Nice work",
        "Garden", "Hi, Zoe", "Focus", "Round 9",
    ]),
    Page(id: 39, font: .system(.body, design: .monospaced), samples: [
        "Restore purchases", "Unlock everything", "Beginner yoga", "45 min, moderate", "Calories burned",
        "Weekly summary", "Personal best!", "Distance: 5.27 km", "Pause", "Resume run", "Finish", "Saved for later",
        "Reading list", "Chapter 7: The Harbor", "Page 118 of 402", "Adjust text size", "Bookmarks", "Highlights",
        "Family sharing", "Add another child",
    ]),
    Page(id: 40, font: .system(size: 22, design: .serif), samples: [
        "Highlights", "Family sharing", "Add another child", "Bus 42 towards Market Square", "Arrives in 6 min",
        "Platform 3", "Change route", "Avoid highways", "Parking available", "Leave a tip", "Split the bill",
        "Your guests: 5", "Scan the receipt", "Categories", "Transport", "Eating out", "Balance on 30 June",
        "£1,075.60", "Send money", "Request sent",
    ]),
    Page(id: 41, font: Font.body.italic(), samples: [
        "£1,075.60", "Send money", "Request sent", "Pending approval", "Approve", "Decline", "Draft invoice",
        "Client name", "Project timeline", "Milestone reached", "Overdue by 2 days", "Team workspace", "Quick actions",
        "Duplicate", "Move to folder", "Untitled document", "Import contacts", "Mute conversation", "Voice memo",
        "Recording 00:37",
    ]),
]

struct TextCheck: View {
    @State private var page = 0

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Button("Next page") { page += 1 }
            ForEach(pages[page].samples, id: \.self) { sample in
                Text(sample).font(pages[page].font).fixedSize()
            }
        }
    }
}
