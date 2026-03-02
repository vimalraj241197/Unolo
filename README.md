# Photo Listing App (iOS)

## Project Overview
This project is an iOS application built to efficiently display a large dataset (5000+ photo records) with pagination, offline caching, and smooth UI updates.  
The focus is on performance, scalability, and clean data handling using Core Data.

---

## Requirements Covered
- Fetch photos from a remote API
- Store all data locally using Core Data
- Load data in batches of 20 items (pagination / lazy loading)
- Avoid duplicate records
- Load data from local DB on subsequent launches
- Edit and delete items with instant UI updates
- Maintain smooth scrolling without UI lag

---

## Features Implemented

### Pagination (Lazy Loading)
- Loads data in batches of 20 items
- Automatically loads next page when scrolling near the bottom
- Forward-only pagination for smooth UX
- Previously loaded pages remain in memory

### Offline-First Approach
- First launch: API → Core Data
- Subsequent launches: Core Data only
- No repeated API calls when data exists locally

### Core Data Integration
- Background context for insert/update/delete
- View context for UI fetches
- Batch delete supported
- Proper context merging

### List & Detail Screens
- List screen displays paginated photos
- Detail screen supports Edit and Delete
- Only affected rows are updated or removed
- No full table reloads

---

## Architecture & Data Flow

API  
↓  
Core Data (Background Context)  
↓  
Core Data (View Context)  
↓  
ViewModel  
↓  
ViewController (UITableView)

---

## Core Data Model

Entity: PhotoEntity

- id: Int64
- albumId: Int64
- title: String
- url: String
- thumbnailUrl: String

---

## Additional Feature
Local Notification with Sound  
- Audio alert triggered 15 minutes before pickup time  
- Cancelled if the trip starts early  
- Works in background / terminated state  

---

## Tech Stack
- Language: Swift
- UI: UIKit
- Persistence: Core Data
- Architecture: MVVM-style
- Networking: URLSession
- Concurrency: Core Data Background Contexts
- Notifications: UNUserNotificationCenter

---

## How to Run
1. Open the project in Xcode
2. Run on iOS 14+ simulator or device
3. Internet required only for first launch

---

## Notes
This project demonstrates real-world iOS development practices including pagination, offline storage, and efficient UI updates.
