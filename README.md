# OneEntry: Shopping online on SwiftUI

## Overview

This mobile application demonstrates the capabilities of OneEntry CMS.
We have created an online store, fully using OneEntry CMS on the Swift UI platform for iOS.

The app provides a complete immersion in the shopping process using all the necessary e-commerce features.
Users can start by registering an account and explore the extensive, flexible product catalog, which is equipped with powerful search capabilities, advanced filtering and organizational tools.
In the application, you can add products to favorites and to the cart, and status management is performed on the server, ensuring data consistency between sessions.

## Features

All interactions with OneEntry CMS in this application are implemented using the OneEntry SDK for Swift, which ensures smooth integration and efficient data processing. Most of the application content is editable directly through the CMS, which provides flexibility and makes it easy to update data without having to make changes at the application code level. This approach uses OneEntry's powerful content management features to support dynamic and customizable user interaction.

The application is developed using SwiftUI, which provides a modern and responsive design. Push notifications are integrated and can be configured directly through OneEntry CMS, which simplifies real-time user interaction.

### Main functions
- User Creation: Register users through various providers (email, phone) and manage the storage of their data.
- User Activation: Activate accounts through confirmation, for example, using an email code.
- State management: Server-side state management is implemented to ensure data consistency between sessions.
- Efficient store catalog: Supports an unlimited number of products in the catalog with convenient management.
- Dynamic catalog update: Catalog changes can be performed directly through the CMS.
- Advanced Filtering: Use powerful filters to easily search and sort products.
- Editable block content: The user can customize the block content directly through the CMS.
- Product Recommendations: Display of alternative and related products.
- Feedback forms: Integration with anti-spam protection for safe interaction with users.
- Order and purchase creation: Secure payment processing using Stripe is implemented.
- Order History: View all the user's past transactions.
- Event notifications: Sending notifications about news, promotions or other events via CMS.
- Modern design: Responsive and user-friendly interface designed with SwiftUI.

This application demonstrates the powerful capabilities of OneEntry CMS and provides a convenient tool for managing e-commerce.

| Blocks                                  | Products                                      | Account Management                                      |
|-----------------------------------------|-----------------------------------------------|---------------------------------------------------------|
| ![image_home](./assets/screen_home.png) | ![image_product](./assets/screen_product.png) | ![image_registration](./assets/screen_registration.png) |

## Project Architecture

The project is organized using pseudo-modules (modules are represented as folders, not actual independent components). This approach allows for logical structuring of the code without adding complexities related to Xcode’s modular system.

All pseudo-modules can be found in the `Features` folder.

### Example of Module Structure

```shell
├── Features
│   ├── AsyncImage
│   ├── Catalog
│   ├── Common
│   ├── Favorites
│   ├── Home
```

Each module implements the MVVM architectural pattern:
- Model — entities and data.
- View — user interface built with SwiftUI.
- ViewModel — business logic related to the view.

Some modules may also include a Receivers folder, which contains data loaders used on the initial loading screen (e.g., for initializing data or preparing content).

### Example of Module Architecture

```shell
├── Catalog
│   ├── Entities       # Data models (Model)
│   ├── Receivers      # Logic for loading data for the splash screen (optional)
│   ├── View           # Views (SwiftUI.View)
│   │   └── Modifiers  # View modifiers (SwiftUI.ViewModifier)
│   └── ViewModel      # ViewModel with display logic (Foundation.ObservableObject)
```

## Project Setup and Launch Instructions

To ensure the application works correctly, the following prerequisites are required:
1. A configured OneEntry CMS for managing app content:
   - A linked Stripe account for processing payments.
2.	A Firebase account with FCM service configured.
3.	Google Recaptcha for verifying feedback forms against bots.

### Connecting Firebase and OneEntry CMS

After setting up the admin panel and Firebase, these services need to be integrated into the project.
Refer to the [Firebase setup guide](https://firebase.google.com/docs/ios/setup) for instructions on integrating Firebase.

To configure OneEntry CMS and Google Recaptcha, follow these steps to set up the project:

#### Create `Configuration.xcconfig`

![screen_xcconfig](./assets/screen_xcconfig.png)

Contents of `Configuration.xcconfig`:

```
ONEENTRY_DOMAIN = // Domain name of the OneEntry project
ONEENTRY_API_KEY = // API key for the project

RECAPTCHA_KEY = // API key for Google Recaptcha
```

#### Add Configuration.xcconfig to the Build

![screen_configurations](./assets/screen_configurations.png)
