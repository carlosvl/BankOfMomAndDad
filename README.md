# Bank of Mom & Dad - iOS App

A SwiftUI-based iOS application for tracking children's money, managing multiple sub-accounts, and handling weekly allowances.

## Features

### 🧒 Child Management
- Add multiple children with custom avatars (emojis)
- Individual profiles for each child
- Track total balance across all accounts

### 💰 Sub-Account System  
- Multiple accounts per child (Main Account, Savings, etc.)
- Each child automatically gets a main account
- Add custom sub-accounts for specific purposes

### 📊 Transaction Tracking
- Record deposits, withdrawals, and transfers
- Full transaction history with timestamps
- Transaction categories with visual icons

### 💵 Weekly Allowance System
- Set up automatic weekly allowances
- Choose specific day of the week for payments
- Automatic processing when app launches
- Manual allowance processing option

### 📱 Modern iOS Design
- SwiftUI-based interface
- Dark/Light mode support
- iPhone and iPad compatible
- Clean, intuitive user experience

## Technical Features

- **Core Data** for persistent storage
- **SwiftUI** for modern UI
- Automatic allowance processing
- Currency formatting
- Sample data for previews

## Project Structure

```
BankOfMomAndDad/
├── BankOfMomAndDad/
│   ├── BankOfMomAndDadApp.swift       # Main app entry point
│   ├── ContentView.swift              # Root view
│   ├── Persistence.swift              # Core Data stack
│   ├── Models/                        # Core Data models
│   │   ├── Child.swift               
│   │   ├── SubAccount.swift          
│   │   ├── Allowance.swift           
│   │   └── Transaction.swift         
│   ├── Views/                         # SwiftUI views
│   │   ├── ChildrenListView.swift    # Main dashboard
│   │   ├── ChildDetailView.swift     # Child details
│   │   ├── AddChildView.swift        # Add new child
│   │   ├── SubAccountView.swift      # Add sub-account
│   │   ├── TransactionView.swift     # Add transaction
│   │   └── AllowanceView.swift       # Manage allowances
│   ├── Assets.xcassets/              # App icons & assets
│   └── Preview Content/              # Preview data
└── BankOfMomAndDad.xcdatamodeld/     # Core Data model
```

## Getting Started

1. Open `BankOfMomAndDad.xcodeproj` in Xcode
2. Select your target device/simulator
3. Build and run the project
4. Add your first child to get started!

## Usage

### Adding a Child
1. Tap the "+" button in the top-right corner
2. Enter the child's name and select an avatar
3. Set an initial balance (optional)
4. Configure weekly allowance (optional)
5. Tap "Save"

### Managing Accounts
- Each child automatically gets a "Main Account"
- Add sub-accounts for savings, toys, etc.
- Transfer money between accounts
- View transaction history

### Allowances
- Set up weekly allowances that deposit automatically
- Choose the day of the week for payments
- Process allowances manually when needed
- View allowance history

## Core Data Model

- **Child**: Main entity representing each child
- **SubAccount**: Individual accounts under each child
- **Transaction**: Financial transactions (deposits, withdrawals, transfers)
- **Allowance**: Weekly allowance configuration

## Requirements

- iOS 17.0+
- Xcode 15.0+
- SwiftUI

## License

This project is created as a demonstration and learning tool. Feel free to use and modify as needed.
