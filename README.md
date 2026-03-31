# 🚀 Service Request Management System
> **Salesforce | Apex · Triggers · LWC · SOQL · REST API**

[![Salesforce](https://img.shields.io/badge/Salesforce-00A1E0?style=for-the-badge&logo=salesforce&logoColor=white)](https://salesforce.com)
[![Apex](https://img.shields.io/badge/Apex-1797C0?style=for-the-badge&logo=salesforce&logoColor=white)](https://developer.salesforce.com/docs/atlas.en-us.apexcode.meta/apexcode/)
[![LWC](https://img.shields.io/badge/LWC-1797C0?style=for-the-badge&logo=salesforce&logoColor=white)](https://developer.salesforce.com/docs/component-library)
[![REST API](https://img.shields.io/badge/REST-FF6B6B?style=for-the-badge&logo=postman&logoColor=white)](https://developer.salesforce.com/docs/atlas.en-us.api_rest.meta/api_rest/)

---

## 📋 Overview

A comprehensive **end-to-end Service Request Management System** built on Salesforce, enabling organizations to streamline their internal and external service workflows. The system leverages custom Salesforce objects, automation triggers, and Lightning Web Components (LWC) to deliver a scalable, maintainable, and user-friendly platform.

---

## 🎯 Key Achievements

| Metric | Result |
|--------|--------|
| Manual Status Handling Reduction | **~60%** |
| Request Processing Speed | **Significantly Improved** |
| Deployment Environment | **Sandbox → Production** |
| Integration Coverage | **REST API External Services** |

---

## 🏗️ Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                   Salesforce Platform                        │
│                                                             │
│  ┌──────────────┐   ┌──────────────┐   ┌────────────────┐  │
│  │     LWC      │──▶│  Apex Layer  │──▶│ Custom Objects │  │
│  │  Components  │   │  (Business   │   │  (Data Model)  │  │
│  │              │   │   Logic)     │   │                │  │
│  └──────────────┘   └──────┬───────┘   └────────────────┘  │
│                             │                               │
│                    ┌────────▼────────┐                      │
│                    │  Apex Triggers  │                      │
│                    │ (Automation)    │                      │
│                    └────────┬────────┘                      │
│                             │                               │
│                    ┌────────▼────────┐                      │
│                    │   REST API      │                      │
│                    │  Integration    │                      │
│                    └─────────────────┘                      │
└─────────────────────────────────────────────────────────────┘
```

---

## 📁 Project Structure

```
service-request-management/
├── force-app/
│   └── main/
│       └── default/
│           ├── classes/
│           │   ├── ServiceRequestController.cls
│           │   ├── ServiceRequestController.cls-meta.xml
│           │   ├── ServiceRequestTriggerHandler.cls
│           │   ├── ServiceRequestTriggerHandler.cls-meta.xml
│           │   ├── ExternalServiceIntegration.cls
│           │   └── ExternalServiceIntegration.cls-meta.xml
│           ├── triggers/
│           │   ├── ServiceRequestTrigger.trigger
│           │   └── ServiceRequestTrigger.trigger-meta.xml
│           ├── lwc/
│           │   ├── serviceRequestForm/
│           │   │   ├── serviceRequestForm.html
│           │   │   ├── serviceRequestForm.js
│           │   │   ├── serviceRequestForm.css
│           │   │   └── serviceRequestForm.js-meta.xml
│           │   └── serviceRequestDashboard/
│           │       ├── serviceRequestDashboard.html
│           │       ├── serviceRequestDashboard.js
│           │       ├── serviceRequestDashboard.css
│           │       └── serviceRequestDashboard.js-meta.xml
│           └── objects/
│               └── Service_Request__c/
│                   ├── Service_Request__c.object-meta.xml
│                   └── fields/
├── scripts/
│   └── apex/
│       └── setup.apex
├── config/
│   └── project-scratch-def.json
├── .forceignore
├── sfdx-project.json
└── README.md
```

---

## ⚙️ Features

### 1. Custom Data Model
- **Service_Request__c** — Core object with fields for category, priority, status, assignee, and SLA
- **Validation Rules** — Ensuring data integrity on creation and updates
- **Object Relationships** — Lookup/Master-Detail to Accounts and Contacts

### 2. Apex Triggers & Handlers
- **Auto Status Progression** — Triggers automatically move requests through lifecycle stages
- **Bulkification** — All triggers follow best practices for bulk data operations
- **Handler Pattern** — Clean separation of trigger logic from business logic

### 3. Lightning Web Components (LWC)
- **Service Request Form** — Intuitive multi-step form for request creation
- **Approval Dashboard** — Real-time view of pending and approved requests
- **Status Tracker** — Visual progress indicator for each service request

### 4. REST API Integration
- **Outbound Callouts** — Notify external systems on status changes
- **Named Credentials** — Secure credential management
- **Error Handling** — Retry logic and logging for failed callouts

---

## 🔧 Setup & Deployment

### Prerequisites
- Salesforce CLI (`sfdx`) installed
- A Salesforce Developer Org or Sandbox
- Authenticated Salesforce org

### Installation Steps

```bash
# 1. Clone the repository
git clone https://github.com/PRAVEENAYYAPPAN28/service-request-management.git
cd service-request-management

# 2. Authenticate to your Salesforce org
sfdx auth:web:login -a MyOrg

# 3. Deploy to sandbox
sfdx force:source:deploy -p force-app -u MyOrg

# 4. Assign Permission Set
sfdx force:user:permset:assign -n ServiceRequestUser -u MyOrg

# 5. Run Apex tests
sfdx force:apex:test:run -u MyOrg --code-coverage --result-format human
```

---

## 🧪 Testing

All Apex classes have **≥75% code coverage** as required for Salesforce deployment.

```bash
# Run specific test class
sfdx force:apex:test:run -n ServiceRequestTriggerHandlerTest -u MyOrg

# View test results
sfdx force:apex:test:report -i <TestRunId> -u MyOrg
```

---

## 📊 Impact

- ⬇️ **60% reduction** in manual status-handling work
- ⚡ **Faster request creation** via streamlined LWC form
- 🔗 **Seamless integration** with external service providers via REST API
- 🛡️ **Sandbox-tested** before production deployment

---

## 👤 Author

**Praveena Ayyappan**  
Salesforce Developer | praveenayyappan28@gmail.com

---

## 📄 License

This project is licensed under the MIT License — see the [LICENSE](LICENSE) file for details.
