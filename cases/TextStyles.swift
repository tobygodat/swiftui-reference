import SwiftUI

struct Page: Identifiable {
    let id: Int
    let font: Font
    let samples: [String]
}

/// Ordinary strings of our own, one page for each font. Only the size of each whole string is recorded.
private let pages: [Page] = [
    Page(id: 0, font: Font.largeTitle, samples: [
        "Today", "Inbox (3)", "72°", "Library", "Good evening", "$1,249.50", "Breathe in", "Hello, Sam", "Overview",
        "Workouts", "10:42", "Travel plans", "Your week", "Level 5",
    ]),
    Page(id: 1, font: Font.title, samples: [
        "Discover", "Bravo!", "Today", "Inbox (3)", "72°", "Library", "Good evening", "$1,249.50", "Breathe in",
        "Hello, Sam", "Overview", "Workouts", "10:42", "Travel plans",
    ]),
    Page(id: 2, font: Font.title2, samples: [
        "Settings", "Edit profile", "No results found", "Sign in to continue", "Last updated 5 minutes ago",
        "Notifications", "Add to favorites", "Mark all as read", "Order #48213", "Delivery on Tuesday",
        "Share this recipe", "12 items in your cart", "Total: $148.90", "Privacy and security", "Remove from library",
        "Search for a city", "Wednesday, March 14", "8:45 AM", "Good morning, Hannah", "Daily step goal",
    ]),
    Page(id: 3, font: Font.title3, samples: [
        "7,482 of 10,000 steps", "Start a new workout", "Battery at 63%", "Upload failed. Try again", "Recently played",
        "Quarterly report", "Join the waiting list", "Flight BA 219 to Lisbon", "Gate closes in 25 min",
        "Reply to Jonathan", "SAVE CHANGES", "Terms of use", "Keep me signed in", "Average heart rate", "132 bpm",
        "Invite your friends", "This cannot be undone", "Weather for the weekend", "Low 9°, high 17°",
        "Chocolate chip cookies",
    ]),
    Page(id: 4, font: Font.headline, samples: [
        "Serves 4 to 6 people", "Empty the trash?", "Yes, delete it", "Playlist by Marcus", "New message",
        "Your trial ends soon", "Compare all plans", "$9.99 per month", "Buy tickets", "View on map", "0.8 miles away",
        "Open until 10 PM", "Write a review", "Very helpful", "Photo library", "Choose a background", "Monthly budget",
        "Groceries", "Rent and utilities", "Left to spend: $320",
    ]),
    Page(id: 5, font: Font.subheadline, samples: [
        "Language & region", "Automatic updates", "Version 2.14.0 (381)", "Contact support", "What's new",
        "Don't show again", "Version history", "Exercise 3 of 12", "Hold for 30 seconds", "Next lesson",
        "Vocabulary quiz", "Correct!", "Streak: 21 days", "Tap to unlock", "Face the camera", "Meeting with Olivia",
        "Conference room B", "Add a note", "Unread", "Archive",
    ]),
    Page(id: 6, font: Font.body, samples: [
        "Jump to latest", "Turn on dark mode", "Export as PDF", "Paste a link here", "Name on card", "Expires 09/28",
        "Billing address", "Same as shipping", "Track package", "Out for delivery", "Rate your driver",
        "Pickup at 6:30", "Waiting for Wi-Fi", "Offline", "3 devices connected", "Living room lamp", "Bedtime routine",
        "Volume", "Kitchen timer", "Reset password",
    ]),
    Page(id: 7, font: Font.callout, samples: [
        "Check your email", "We sent a code to your phone", "Resend in 0:45", "Explore nearby", "Museums",
        "Quiet cafés", "Hidden gems", "Book a table", "Table for two", "Water the plants", "Every other Friday",
        "Due tomorrow", "High priority", "Completed", "Assign to me", "Settings", "Edit profile", "No results found",
        "Sign in to continue", "Last updated 5 minutes ago",
    ]),
    Page(id: 8, font: Font.footnote, samples: [
        "Notifications", "Add to favorites", "Mark all as read", "Order #48213", "Delivery on Tuesday",
        "Share this recipe", "12 items in your cart", "Total: $148.90", "Privacy and security", "Remove from library",
        "Search for a city", "Wednesday, March 14", "8:45 AM", "Good morning, Hannah", "Daily step goal",
        "7,482 of 10,000 steps", "Start a new workout", "Battery at 63%", "Upload failed. Try again", "Recently played",
    ]),
    Page(id: 9, font: Font.caption, samples: [
        "Quarterly report", "Join the waiting list", "Flight BA 219 to Lisbon", "Gate closes in 25 min",
        "Reply to Jonathan", "SAVE CHANGES", "Terms of use", "Keep me signed in", "Average heart rate", "132 bpm",
        "Invite your friends", "This cannot be undone", "Weather for the weekend", "Low 9°, high 17°",
        "Chocolate chip cookies", "Serves 4 to 6 people", "Empty the trash?", "Yes, delete it", "Playlist by Marcus",
        "New message",
    ]),
    Page(id: 10, font: Font.caption2, samples: [
        "Your trial ends soon", "Compare all plans", "$9.99 per month", "Buy tickets", "View on map", "0.8 miles away",
        "Open until 10 PM", "Write a review", "Very helpful", "Photo library", "Choose a background", "Monthly budget",
        "Groceries", "Rent and utilities", "Left to spend: $320", "Language & region", "Automatic updates",
        "Version 2.14.0 (381)", "Contact support", "What's new",
    ]),
    Page(id: 11, font: Font.largeTitle.weight(.bold), samples: [
        "Your week", "Level 5", "Discover", "Bravo!", "Today", "Inbox (3)", "72°", "Library", "Good evening",
        "$1,249.50", "Breathe in", "Hello, Sam", "Overview", "Workouts",
    ]),
    Page(id: 12, font: Font.title.weight(.bold), samples: [
        "10:42", "Travel plans", "Your week", "Level 5", "Discover", "Bravo!", "Today", "Inbox (3)", "72°", "Library",
        "Good evening", "$1,249.50", "Breathe in", "Hello, Sam",
    ]),
    Page(id: 13, font: Font.title.weight(.semibold), samples: [
        "Overview", "Workouts", "10:42", "Travel plans", "Your week", "Level 5", "Discover", "Bravo!", "Today",
        "Inbox (3)", "72°", "Library", "Good evening", "$1,249.50",
    ]),
    Page(id: 14, font: Font.title2.weight(.bold), samples: [
        "Don't show again", "Version history", "Exercise 3 of 12", "Hold for 30 seconds", "Next lesson",
        "Vocabulary quiz", "Correct!", "Streak: 21 days", "Tap to unlock", "Face the camera", "Meeting with Olivia",
        "Conference room B", "Add a note", "Unread", "Archive", "Jump to latest", "Turn on dark mode", "Export as PDF",
        "Paste a link here", "Name on card",
    ]),
    Page(id: 15, font: Font.title2.weight(.semibold), samples: [
        "Expires 09/28", "Billing address", "Same as shipping", "Track package", "Out for delivery", "Rate your driver",
        "Pickup at 6:30", "Waiting for Wi-Fi", "Offline", "3 devices connected", "Living room lamp", "Bedtime routine",
        "Volume", "Kitchen timer", "Reset password", "Check your email", "We sent a code to your phone",
        "Resend in 0:45", "Explore nearby", "Museums",
    ]),
    Page(id: 16, font: Font.title3.weight(.bold), samples: [
        "Quiet cafés", "Hidden gems", "Book a table", "Table for two", "Water the plants", "Every other Friday",
        "Due tomorrow", "High priority", "Completed", "Assign to me", "Settings", "Edit profile", "No results found",
        "Sign in to continue", "Last updated 5 minutes ago", "Notifications", "Add to favorites", "Mark all as read",
        "Order #48213", "Delivery on Tuesday",
    ]),
    Page(id: 17, font: Font.title3.weight(.semibold), samples: [
        "Share this recipe", "12 items in your cart", "Total: $148.90", "Privacy and security", "Remove from library",
        "Search for a city", "Wednesday, March 14", "8:45 AM", "Good morning, Hannah", "Daily step goal",
        "7,482 of 10,000 steps", "Start a new workout", "Battery at 63%", "Upload failed. Try again", "Recently played",
        "Quarterly report", "Join the waiting list", "Flight BA 219 to Lisbon", "Gate closes in 25 min",
        "Reply to Jonathan",
    ]),
    Page(id: 18, font: Font.body.weight(.light), samples: [
        "SAVE CHANGES", "Terms of use", "Keep me signed in", "Average heart rate", "132 bpm", "Invite your friends",
        "This cannot be undone", "Weather for the weekend", "Low 9°, high 17°", "Chocolate chip cookies",
        "Serves 4 to 6 people", "Empty the trash?", "Yes, delete it", "Playlist by Marcus", "New message",
        "Your trial ends soon", "Compare all plans", "$9.99 per month", "Buy tickets", "View on map",
    ]),
    Page(id: 19, font: Font.body.weight(.medium), samples: [
        "0.8 miles away", "Open until 10 PM", "Write a review", "Very helpful", "Photo library", "Choose a background",
        "Monthly budget", "Groceries", "Rent and utilities", "Left to spend: $320", "Language & region",
        "Automatic updates", "Version 2.14.0 (381)", "Contact support", "What's new", "Don't show again",
        "Version history", "Exercise 3 of 12", "Hold for 30 seconds", "Next lesson",
    ]),
    Page(id: 20, font: Font.body.weight(.semibold), samples: [
        "Vocabulary quiz", "Correct!", "Streak: 21 days", "Tap to unlock", "Face the camera", "Meeting with Olivia",
        "Conference room B", "Add a note", "Unread", "Archive", "Jump to latest", "Turn on dark mode", "Export as PDF",
        "Paste a link here", "Name on card", "Expires 09/28", "Billing address", "Same as shipping", "Track package",
        "Out for delivery",
    ]),
    Page(id: 21, font: Font.body.weight(.bold), samples: [
        "Rate your driver", "Pickup at 6:30", "Waiting for Wi-Fi", "Offline", "3 devices connected", "Living room lamp",
        "Bedtime routine", "Volume", "Kitchen timer", "Reset password", "Check your email",
        "We sent a code to your phone", "Resend in 0:45", "Explore nearby", "Museums", "Quiet cafés", "Hidden gems",
        "Book a table", "Table for two", "Water the plants",
    ]),
    Page(id: 22, font: Font.callout.weight(.medium), samples: [
        "Every other Friday", "Due tomorrow", "High priority", "Completed", "Assign to me", "Settings", "Edit profile",
        "No results found", "Sign in to continue", "Last updated 5 minutes ago", "Notifications", "Add to favorites",
        "Mark all as read", "Order #48213", "Delivery on Tuesday", "Share this recipe", "12 items in your cart",
        "Total: $148.90", "Privacy and security", "Remove from library",
    ]),
    Page(id: 23, font: Font.callout.weight(.semibold), samples: [
        "Search for a city", "Wednesday, March 14", "8:45 AM", "Good morning, Hannah", "Daily step goal",
        "7,482 of 10,000 steps", "Start a new workout", "Battery at 63%", "Upload failed. Try again", "Recently played",
        "Quarterly report", "Join the waiting list", "Flight BA 219 to Lisbon", "Gate closes in 25 min",
        "Reply to Jonathan", "SAVE CHANGES", "Terms of use", "Keep me signed in", "Average heart rate", "132 bpm",
    ]),
    Page(id: 24, font: Font.subheadline.weight(.medium), samples: [
        "Invite your friends", "This cannot be undone", "Weather for the weekend", "Low 9°, high 17°",
        "Chocolate chip cookies", "Serves 4 to 6 people", "Empty the trash?", "Yes, delete it", "Playlist by Marcus",
        "New message", "Your trial ends soon", "Compare all plans", "$9.99 per month", "Buy tickets", "View on map",
        "0.8 miles away", "Open until 10 PM", "Write a review", "Very helpful", "Photo library",
    ]),
    Page(id: 25, font: Font.subheadline.weight(.semibold), samples: [
        "Choose a background", "Monthly budget", "Groceries", "Rent and utilities", "Left to spend: $320",
        "Language & region", "Automatic updates", "Version 2.14.0 (381)", "Contact support", "What's new",
        "Don't show again", "Version history", "Exercise 3 of 12", "Hold for 30 seconds", "Next lesson",
        "Vocabulary quiz", "Correct!", "Streak: 21 days", "Tap to unlock", "Face the camera",
    ]),
    Page(id: 26, font: Font.subheadline.weight(.bold), samples: [
        "Meeting with Olivia", "Conference room B", "Add a note", "Unread", "Archive", "Jump to latest",
        "Turn on dark mode", "Export as PDF", "Paste a link here", "Name on card", "Expires 09/28", "Billing address",
        "Same as shipping", "Track package", "Out for delivery", "Rate your driver", "Pickup at 6:30",
        "Waiting for Wi-Fi", "Offline", "3 devices connected",
    ]),
    Page(id: 27, font: Font.footnote.weight(.medium), samples: [
        "Living room lamp", "Bedtime routine", "Volume", "Kitchen timer", "Reset password", "Check your email",
        "We sent a code to your phone", "Resend in 0:45", "Explore nearby", "Museums", "Quiet cafés", "Hidden gems",
        "Book a table", "Table for two", "Water the plants", "Every other Friday", "Due tomorrow", "High priority",
        "Completed", "Assign to me",
    ]),
    Page(id: 28, font: Font.footnote.weight(.semibold), samples: [
        "Settings", "Edit profile", "No results found", "Sign in to continue", "Last updated 5 minutes ago",
        "Notifications", "Add to favorites", "Mark all as read", "Order #48213", "Delivery on Tuesday",
        "Share this recipe", "12 items in your cart", "Total: $148.90", "Privacy and security", "Remove from library",
        "Search for a city", "Wednesday, March 14", "8:45 AM", "Good morning, Hannah", "Daily step goal",
    ]),
    Page(id: 29, font: Font.footnote.weight(.bold), samples: [
        "7,482 of 10,000 steps", "Start a new workout", "Battery at 63%", "Upload failed. Try again", "Recently played",
        "Quarterly report", "Join the waiting list", "Flight BA 219 to Lisbon", "Gate closes in 25 min",
        "Reply to Jonathan", "SAVE CHANGES", "Terms of use", "Keep me signed in", "Average heart rate", "132 bpm",
        "Invite your friends", "This cannot be undone", "Weather for the weekend", "Low 9°, high 17°",
        "Chocolate chip cookies",
    ]),
    Page(id: 30, font: Font.caption.weight(.medium), samples: [
        "Serves 4 to 6 people", "Empty the trash?", "Yes, delete it", "Playlist by Marcus", "New message",
        "Your trial ends soon", "Compare all plans", "$9.99 per month", "Buy tickets", "View on map", "0.8 miles away",
        "Open until 10 PM", "Write a review", "Very helpful", "Photo library", "Choose a background", "Monthly budget",
        "Groceries", "Rent and utilities", "Left to spend: $320",
    ]),
    Page(id: 31, font: Font.caption.weight(.semibold), samples: [
        "Language & region", "Automatic updates", "Version 2.14.0 (381)", "Contact support", "What's new",
        "Don't show again", "Version history", "Exercise 3 of 12", "Hold for 30 seconds", "Next lesson",
        "Vocabulary quiz", "Correct!", "Streak: 21 days", "Tap to unlock", "Face the camera", "Meeting with Olivia",
        "Conference room B", "Add a note", "Unread", "Archive",
    ]),
    Page(id: 32, font: Font.caption.weight(.bold), samples: [
        "Jump to latest", "Turn on dark mode", "Export as PDF", "Paste a link here", "Name on card", "Expires 09/28",
        "Billing address", "Same as shipping", "Track package", "Out for delivery", "Rate your driver",
        "Pickup at 6:30", "Waiting for Wi-Fi", "Offline", "3 devices connected", "Living room lamp", "Bedtime routine",
        "Volume", "Kitchen timer", "Reset password",
    ]),
    Page(id: 33, font: Font.caption2.weight(.medium), samples: [
        "Check your email", "We sent a code to your phone", "Resend in 0:45", "Explore nearby", "Museums",
        "Quiet cafés", "Hidden gems", "Book a table", "Table for two", "Water the plants", "Every other Friday",
        "Due tomorrow", "High priority", "Completed", "Assign to me", "Settings", "Edit profile", "No results found",
        "Sign in to continue", "Last updated 5 minutes ago",
    ]),
    Page(id: 34, font: Font.caption2.weight(.semibold), samples: [
        "Notifications", "Add to favorites", "Mark all as read", "Order #48213", "Delivery on Tuesday",
        "Share this recipe", "12 items in your cart", "Total: $148.90", "Privacy and security", "Remove from library",
        "Search for a city", "Wednesday, March 14", "8:45 AM", "Good morning, Hannah", "Daily step goal",
        "7,482 of 10,000 steps", "Start a new workout", "Battery at 63%", "Upload failed. Try again", "Recently played",
    ]),
]

struct TextStyles: View {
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
