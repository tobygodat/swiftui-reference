import SwiftUI

struct Page: Identifiable {
    let id: Int
    let font: Font
    let samples: [String]
}

/// Ordinary strings of our own, one page for each font. Only the size of each whole string is recorded.
private let pages: [Page] = [
    Page(id: 0, font: .system(size: 9), samples: [
        "12 items in your cart", "Total: $148.90", "Privacy and security", "Remove from library", "Search for a city",
        "Wednesday, March 14", "8:45 AM", "Good morning, Hannah", "Daily step goal", "7,482 of 10,000 steps",
        "Start a new workout", "Battery at 63%", "Upload failed. Try again", "Recently played", "Quarterly report",
        "Join the waiting list", "Flight BA 219 to Lisbon", "Gate closes in 25 min", "Reply to Jonathan",
        "SAVE CHANGES",
    ]),
    Page(id: 1, font: .system(size: 10), samples: [
        "Recently played", "Quarterly report", "Join the waiting list", "Flight BA 219 to Lisbon",
        "Gate closes in 25 min", "Reply to Jonathan", "SAVE CHANGES", "Terms of use", "Keep me signed in",
        "Average heart rate", "132 bpm", "Invite your friends", "This cannot be undone", "Weather for the weekend",
        "Low 9°, high 17°", "Chocolate chip cookies", "Serves 4 to 6 people", "Empty the trash?", "Yes, delete it",
        "Playlist by Marcus",
    ]),
    Page(id: 2, font: .system(size: 14), samples: [
        "Weather for the weekend", "Low 9°, high 17°", "Chocolate chip cookies", "Serves 4 to 6 people",
        "Empty the trash?", "Yes, delete it", "Playlist by Marcus", "New message", "Your trial ends soon",
        "Compare all plans", "$9.99 per month", "Buy tickets", "View on map", "0.8 miles away", "Open until 10 PM",
        "Write a review", "Very helpful", "Photo library", "Choose a background", "Monthly budget",
    ]),
    Page(id: 3, font: .system(size: 18), samples: [
        "0.8 miles away", "Open until 10 PM", "Write a review", "Very helpful", "Photo library", "Choose a background",
        "Monthly budget", "Groceries", "Rent and utilities", "Left to spend: $320", "Language & region",
        "Automatic updates", "Version 2.14.0 (381)", "Contact support", "What's new", "Don't show again",
        "Version history", "Exercise 3 of 12", "Hold for 30 seconds", "Next lesson",
    ]),
    Page(id: 4, font: .system(size: 24), samples: [
        "Contact support", "What's new", "Don't show again", "Version history", "Exercise 3 of 12",
        "Hold for 30 seconds", "Next lesson", "Vocabulary quiz", "Correct!", "Streak: 21 days", "Tap to unlock",
        "Face the camera", "Meeting with Olivia", "Conference room B", "Add a note", "Unread", "Archive",
        "Jump to latest", "Turn on dark mode", "Export as PDF",
    ]),
    Page(id: 5, font: .system(size: 30), samples: [
        "Today", "Inbox (3)", "72°", "Library", "Good evening", "$1,249.50", "Breathe in", "Hello, Sam", "Overview",
        "Workouts", "10:42", "Travel plans", "Your week", "Level 5",
    ]),
    Page(id: 6, font: .system(size: 36), samples: [
        "Discover", "Bravo!", "Today", "Inbox (3)", "72°", "Library", "Good evening", "$1,249.50", "Breathe in",
        "Hello, Sam", "Overview", "Workouts", "10:42", "Travel plans",
    ]),
    Page(id: 7, font: .system(size: 40), samples: [
        "Your week", "Level 5", "Discover", "Bravo!", "Today", "Inbox (3)", "72°", "Library", "Good evening",
        "$1,249.50", "Breathe in",
    ]),
    Page(id: 8, font: .system(size: 48), samples: [
        "Hello, Sam", "Overview", "Workouts", "10:42", "Travel plans", "Your week", "Level 5", "Discover", "Bravo!",
        "Today", "Inbox (3)",
    ]),
    Page(id: 9, font: .system(size: 60), samples: [
        "72°", "Library", "Good evening", "$1,249.50", "Breathe in", "Hello, Sam", "Overview", "Workouts",
    ]),
    Page(id: 10, font: .system(size: 72), samples: [
        "10:42", "Travel plans", "Your week", "Level 5", "Discover", "Bravo!", "Today", "Inbox (3)",
    ]),
    Page(id: 11, font: .system(size: 10, weight: .medium), samples: [
        "Conference room B", "Add a note", "Unread", "Archive", "Jump to latest", "Turn on dark mode", "Export as PDF",
        "Paste a link here", "Name on card", "Expires 09/28", "Billing address", "Same as shipping", "Track package",
        "Out for delivery", "Rate your driver", "Pickup at 6:30", "Waiting for Wi-Fi", "Offline", "3 devices connected",
        "Living room lamp",
    ]),
    Page(id: 12, font: .system(size: 14, weight: .medium), samples: [
        "Out for delivery", "Rate your driver", "Pickup at 6:30", "Waiting for Wi-Fi", "Offline", "3 devices connected",
        "Living room lamp", "Bedtime routine", "Volume", "Kitchen timer", "Reset password", "Check your email",
        "We sent a code to your phone", "Resend in 0:45", "Explore nearby", "Museums", "Quiet cafés", "Hidden gems",
        "Book a table", "Table for two",
    ]),
    Page(id: 13, font: .system(size: 14, weight: .semibold), samples: [
        "Resend in 0:45", "Explore nearby", "Museums", "Quiet cafés", "Hidden gems", "Book a table", "Table for two",
        "Water the plants", "Every other Friday", "Due tomorrow", "High priority", "Completed", "Assign to me",
        "Settings", "Edit profile", "No results found", "Sign in to continue", "Last updated 5 minutes ago",
        "Notifications", "Add to favorites",
    ]),
    Page(id: 14, font: .system(size: 18, weight: .medium), samples: [
        "Settings", "Edit profile", "No results found", "Sign in to continue", "Last updated 5 minutes ago",
        "Notifications", "Add to favorites", "Mark all as read", "Order #48213", "Delivery on Tuesday",
        "Share this recipe", "12 items in your cart", "Total: $148.90", "Privacy and security", "Remove from library",
        "Search for a city", "Wednesday, March 14", "8:45 AM", "Good morning, Hannah", "Daily step goal",
    ]),
    Page(id: 15, font: .system(size: 18, weight: .semibold), samples: [
        "Privacy and security", "Remove from library", "Search for a city", "Wednesday, March 14", "8:45 AM",
        "Good morning, Hannah", "Daily step goal", "7,482 of 10,000 steps", "Start a new workout", "Battery at 63%",
        "Upload failed. Try again", "Recently played", "Quarterly report", "Join the waiting list",
        "Flight BA 219 to Lisbon", "Gate closes in 25 min", "Reply to Jonathan", "SAVE CHANGES", "Terms of use",
        "Keep me signed in",
    ]),
    Page(id: 16, font: .system(size: 18, weight: .bold), samples: [
        "Join the waiting list", "Flight BA 219 to Lisbon", "Gate closes in 25 min", "Reply to Jonathan",
        "SAVE CHANGES", "Terms of use", "Keep me signed in", "Average heart rate", "132 bpm", "Invite your friends",
        "This cannot be undone", "Weather for the weekend", "Low 9°, high 17°", "Chocolate chip cookies",
        "Serves 4 to 6 people", "Empty the trash?", "Yes, delete it", "Playlist by Marcus", "New message",
        "Your trial ends soon",
    ]),
    Page(id: 17, font: .system(size: 24, weight: .semibold), samples: [
        "Chocolate chip cookies", "Serves 4 to 6 people", "Empty the trash?", "Yes, delete it", "Playlist by Marcus",
        "New message", "Your trial ends soon", "Compare all plans", "$9.99 per month", "Buy tickets", "View on map",
        "0.8 miles away", "Open until 10 PM", "Write a review", "Very helpful", "Photo library", "Choose a background",
        "Monthly budget", "Groceries", "Rent and utilities",
    ]),
    Page(id: 18, font: .system(size: 24, weight: .bold), samples: [
        "Write a review", "Very helpful", "Photo library", "Choose a background", "Monthly budget", "Groceries",
        "Rent and utilities", "Left to spend: $320", "Language & region", "Automatic updates", "Version 2.14.0 (381)",
        "Contact support", "What's new", "Don't show again", "Version history", "Exercise 3 of 12",
        "Hold for 30 seconds", "Next lesson", "Vocabulary quiz", "Correct!",
    ]),
    Page(id: 19, font: .system(size: 30, weight: .bold), samples: [
        "72°", "Library", "Good evening", "$1,249.50", "Breathe in", "Hello, Sam", "Overview", "Workouts", "10:42",
        "Travel plans", "Your week", "Level 5", "Discover", "Bravo!",
    ]),
    Page(id: 20, font: .system(size: 36, weight: .bold), samples: [
        "Today", "Inbox (3)", "72°", "Library", "Good evening", "$1,249.50", "Breathe in", "Hello, Sam", "Overview",
        "Workouts", "10:42", "Travel plans", "Your week", "Level 5",
    ]),
    Page(id: 21, font: .system(size: 48, weight: .bold), samples: [
        "Discover", "Bravo!", "Today", "Inbox (3)", "72°", "Library", "Good evening", "$1,249.50", "Breathe in",
        "Hello, Sam", "Overview",
    ]),
    Page(id: 22, font: .system(size: 60, weight: .bold), samples: [
        "Workouts", "10:42", "Travel plans", "Your week", "Level 5", "Discover", "Bravo!", "Today",
    ]),
    Page(id: 23, font: .system(size: 48, weight: .light), samples: [
        "Inbox (3)", "72°", "Library", "Good evening", "$1,249.50", "Breathe in", "Hello, Sam", "Overview", "Workouts",
        "10:42", "Travel plans",
    ]),
    Page(id: 24, font: .system(size: 72, weight: .thin), samples: [
        "Your week", "Level 5", "Discover", "Bravo!", "Today", "Inbox (3)", "72°", "Library",
    ]),
    Page(id: 25, font: .system(size: 24, weight: .heavy), samples: [
        "Don't show again", "Version history", "Exercise 3 of 12", "Hold for 30 seconds", "Next lesson",
        "Vocabulary quiz", "Correct!", "Streak: 21 days", "Tap to unlock", "Face the camera", "Meeting with Olivia",
        "Conference room B", "Add a note", "Unread", "Archive", "Jump to latest", "Turn on dark mode", "Export as PDF",
        "Paste a link here", "Name on card",
    ]),
    Page(id: 26, font: .system(size: 40, weight: .black), samples: [
        "Good evening", "$1,249.50", "Breathe in", "Hello, Sam", "Overview", "Workouts", "10:42", "Travel plans",
        "Your week", "Level 5", "Discover",
    ]),
    Page(id: 27, font: .system(.body, design: .rounded), samples: [
        "Unread", "Archive", "Jump to latest", "Turn on dark mode", "Export as PDF", "Paste a link here",
        "Name on card", "Expires 09/28", "Billing address", "Same as shipping", "Track package", "Out for delivery",
        "Rate your driver", "Pickup at 6:30", "Waiting for Wi-Fi", "Offline", "3 devices connected", "Living room lamp",
        "Bedtime routine", "Volume",
    ]),
    Page(id: 28, font: .system(.headline, design: .rounded), samples: [
        "Pickup at 6:30", "Waiting for Wi-Fi", "Offline", "3 devices connected", "Living room lamp", "Bedtime routine",
        "Volume", "Kitchen timer", "Reset password", "Check your email", "We sent a code to your phone",
        "Resend in 0:45", "Explore nearby", "Museums", "Quiet cafés", "Hidden gems", "Book a table", "Table for two",
        "Water the plants", "Every other Friday",
    ]),
    Page(id: 29, font: .system(size: 14, weight: .semibold, design: .rounded), samples: [
        "Museums", "Quiet cafés", "Hidden gems", "Book a table", "Table for two", "Water the plants",
        "Every other Friday", "Due tomorrow", "High priority", "Completed", "Assign to me", "Settings", "Edit profile",
        "No results found", "Sign in to continue", "Last updated 5 minutes ago", "Notifications", "Add to favorites",
        "Mark all as read", "Order #48213",
    ]),
    Page(id: 30, font: .system(size: 28, weight: .bold, design: .rounded), samples: [
        "Bravo!", "Today", "Inbox (3)", "72°", "Library", "Good evening", "$1,249.50", "Breathe in", "Hello, Sam",
        "Overview", "Workouts", "10:42", "Travel plans", "Your week",
    ]),
    Page(id: 31, font: .system(size: 48, weight: .bold, design: .rounded), samples: [
        "Level 5", "Discover", "Bravo!", "Today", "Inbox (3)", "72°", "Library", "Good evening", "$1,249.50",
        "Breathe in", "Hello, Sam",
    ]),
    Page(id: 32, font: .system(.body, design: .monospaced), samples: [
        "No results found", "Sign in to continue", "Last updated 5 minutes ago", "Notifications", "Add to favorites",
        "Mark all as read", "Order #48213", "Delivery on Tuesday", "Share this recipe", "12 items in your cart",
        "Total: $148.90", "Privacy and security", "Remove from library", "Search for a city", "Wednesday, March 14",
        "8:45 AM", "Good morning, Hannah", "Daily step goal", "7,482 of 10,000 steps", "Start a new workout",
    ]),
    Page(id: 33, font: .system(size: 13, design: .monospaced), samples: [
        "Search for a city", "Wednesday, March 14", "8:45 AM", "Good morning, Hannah", "Daily step goal",
        "7,482 of 10,000 steps", "Start a new workout", "Battery at 63%", "Upload failed. Try again", "Recently played",
        "Quarterly report", "Join the waiting list", "Flight BA 219 to Lisbon", "Gate closes in 25 min",
        "Reply to Jonathan", "SAVE CHANGES", "Terms of use", "Keep me signed in", "Average heart rate", "132 bpm",
    ]),
    Page(id: 34, font: .system(size: 15, weight: .semibold, design: .monospaced), samples: [
        "Gate closes in 25 min", "Reply to Jonathan", "SAVE CHANGES", "Terms of use", "Keep me signed in",
        "Average heart rate", "132 bpm", "Invite your friends", "This cannot be undone", "Weather for the weekend",
        "Low 9°, high 17°", "Chocolate chip cookies", "Serves 4 to 6 people", "Empty the trash?", "Yes, delete it",
        "Playlist by Marcus", "New message", "Your trial ends soon", "Compare all plans", "$9.99 per month",
    ]),
    Page(id: 35, font: .system(size: 40, weight: .bold, design: .monospaced), samples: [
        "Overview", "Workouts", "10:42", "Travel plans", "Your week", "Level 5", "Discover", "Bravo!", "Today",
        "Inbox (3)", "72°",
    ]),
    Page(id: 36, font: .system(.body, design: .serif), samples: [
        "Empty the trash?", "Yes, delete it", "Playlist by Marcus", "New message", "Your trial ends soon",
        "Compare all plans", "$9.99 per month", "Buy tickets", "View on map", "0.8 miles away", "Open until 10 PM",
        "Write a review", "Very helpful", "Photo library", "Choose a background", "Monthly budget", "Groceries",
        "Rent and utilities", "Left to spend: $320", "Language & region",
    ]),
    Page(id: 37, font: .system(.title, design: .serif), samples: [
        "Library", "Good evening", "$1,249.50", "Breathe in", "Hello, Sam", "Overview", "Workouts", "10:42",
        "Travel plans", "Your week", "Level 5", "Discover", "Bravo!", "Today",
    ]),
    Page(id: 38, font: .system(size: 32, weight: .bold, design: .serif), samples: [
        "Inbox (3)", "72°", "Library", "Good evening", "$1,249.50", "Breathe in", "Hello, Sam", "Overview", "Workouts",
        "10:42", "Travel plans", "Your week", "Level 5", "Discover",
    ]),
    Page(id: 39, font: Font.body.italic(), samples: [
        "Photo library", "Choose a background", "Monthly budget", "Groceries", "Rent and utilities",
        "Left to spend: $320", "Language & region", "Automatic updates", "Version 2.14.0 (381)", "Contact support",
        "What's new", "Don't show again", "Version history", "Exercise 3 of 12", "Hold for 30 seconds", "Next lesson",
        "Vocabulary quiz", "Correct!", "Streak: 21 days", "Tap to unlock",
    ]),
    Page(id: 40, font: Font.title3.italic(), samples: [
        "Exercise 3 of 12", "Hold for 30 seconds", "Next lesson", "Vocabulary quiz", "Correct!", "Streak: 21 days",
        "Tap to unlock", "Face the camera", "Meeting with Olivia", "Conference room B", "Add a note", "Unread",
        "Archive", "Jump to latest", "Turn on dark mode", "Export as PDF", "Paste a link here", "Name on card",
        "Expires 09/28", "Billing address",
    ]),
    Page(id: 41, font: .system(size: 14, weight: .semibold).italic(), samples: [
        "Jump to latest", "Turn on dark mode", "Export as PDF", "Paste a link here", "Name on card", "Expires 09/28",
        "Billing address", "Same as shipping", "Track package", "Out for delivery", "Rate your driver",
        "Pickup at 6:30", "Waiting for Wi-Fi", "Offline", "3 devices connected", "Living room lamp", "Bedtime routine",
        "Volume", "Kitchen timer", "Reset password",
    ]),
]

struct TextSizes: View {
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
