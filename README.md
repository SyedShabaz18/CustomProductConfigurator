Documentation Link:https://docs.google.com/document/d/18hry-VhYUZv_KAKb73uYusyTCH5Ea2nu/edit?usp=sharing&ouid=105825599514020738362&rtpof=true&sd=true

GitHub URL:https://github.com/SyedShabaz18/CustomProductConfigurator                                                                                                                          
Video Demo Link:https://drive.google.com/file/d/1Xf9B_YZM0SAlMMwmv314suhBVF_FNIm2/view?usp=sharing

# Custom Product Configurator

A Salesforce-based product configuration application built using **Apex, Lightning Web Components (LWC), and Salesforce DX**. The project is designed to help sales representatives explore configurable products, calculate pricing, and validate product compatibility through a guided interface.

---

## Overview

The Custom Product Configurator aims to simplify the process of building customized product configurations within Salesforce.

It combines structured product data, Apex business logic, and a Lightning Web Component interface to support product selection and configuration workflows.

The application focuses on:

- Retrieving active configurable products.
- Calculating configuration prices based on selected products and quantities.
- Validating product selections against compatibility rules.
- Providing a custom Lightning interface for product configuration.

## Key Features

- **Product Management:** Custom Salesforce objects for maintaining configurable products and related configuration information.
- **Active Product Retrieval:** Apex service method to retrieve active products.
- **Dynamic Price Calculation:** Server-side Apex logic to calculate the total price using selected product IDs and quantities.
- **Compatibility Validation:** Apex validation logic to check selected products against defined compatibility rules.
- **Custom User Interface:** Lightning Web Component (LWC) for the product configuration experience.
- **Metadata-Driven Development:** Salesforce objects, fields, Apex classes, and Lightning components maintained as source files.

## Technology Stack

| Technology | Purpose |
|---|---|
| Salesforce Platform | Application platform |
| Apex | Backend business logic |
| Lightning Web Components | Custom user interface |
| Salesforce DX | Source-driven development |
| Salesforce CLI | Deployment and org management |
| Visual Studio Code | Development environment |
| Git & GitHub | Version control and source management |

## Project Architecture

The application follows a simple Salesforce development architecture:

```text
Custom Product Configurator
│
├── Lightning Web Component
│   └── productConfigurator
│       ├── productConfigurator.html
│       ├── productConfigurator.js
│       └── productConfigurator.js-meta.xml
│
├── Apex Classes
│   ├── ProductConfigurationService.cls
│   └── ProductConfigurationServiceTest.cls
│
└── Custom Salesforce Objects
    ├── Configurable Product
    ├── Product Configuration
    ├── Configuration Item
    ├── Configuration Line Item
    ├── Configuration Recommendation
    ├── Compatibility Rule
    ├── Bundle Product
    └── Product Bundle
```

## Apex Service

The `ProductConfigurationService` class contains the primary server-side business logic.

| Method | Description |
|---|---|
| `getActiveProducts()` | Retrieves active configurable products. |
| `calculateTotalPrice(productIds, quantities)` | Calculates the total price for selected products and their quantities. |
| `validateCompatibility(productIds)` | Validates selected products against configured compatibility rules. |

## Project Structure

```text
CustomProductConfigurator/
│
├── config/
├── force-app/
│   └── main/
│       └── default/
│           ├── classes/
│           │   ├── ProductConfigurationService.cls
│           │   └── ProductConfigurationServiceTest.cls
│           │
│           ├── lwc/
│           │   └── productConfigurator/
│           │       ├── productConfigurator.html
│           │       ├── productConfigurator.js
│           │       └── productConfigurator.js-meta.xml
│           │
│           └── objects/
│
├── scripts/
├── sfdx-project.json
└── README.md
```

## Setup and Installation

### Prerequisites

- Salesforce Developer Edition or another suitable Salesforce development org.
- Salesforce CLI.
- Visual Studio Code.
- Salesforce Extension Pack.
- Git.

### 1. Clone the Repository

```bash
git clone https://github.com/SyedShabaz18/CustomProductConfigurator.git
```

### 2. Navigate to the Project

```bash
cd CustomProductConfigurator
```

### 3. Authorize Your Salesforce Org

```bash
sf org login web
```

Follow the browser instructions to authorize your Salesforce development org.

### 4. Deploy the Project

```bash
sf project deploy start --source-dir force-app/main/default
```

### 5. Open Your Salesforce Org

```bash
sf org open
```

## Testing

The project includes an Apex test class:

`ProductConfigurationServiceTest.cls`

It is intended to test the Apex service functionality and its business logic.

Run the Apex test class using:

```bash
sf apex run test --class-names ProductConfigurationServiceTest --result-format human --wait 10
```

Test execution results should be verified in the target Salesforce org.

## Future Enhancements

Potential enhancements for the application include:

- Advanced product recommendation workflows.
- Enhanced configuration persistence and management.
- More detailed compatibility validation.
- Improved user experience and configuration summaries.
- Additional automated test coverage.

## Project Information

**Project Name:** Custom Product Configurator

**Platform:** Salesforce

**Project Category:** Custom Development (Apex, LWC, Integrations)

**Developer:** Syed Shabaz

---

## License

This project is intended for educational and portfolio purposes.

---

**Built with Salesforce Apex, Lightning Web Components, and Salesforce DX.**
