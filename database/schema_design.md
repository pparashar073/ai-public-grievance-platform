# Database Schema Design

## 1. Overview

The AI Public Grievance Platform uses a relational database to manage users, government departments, grievances, AI-assisted decisions, notifications, audit information, and the knowledge base used by the Officer AI Copilot.

The Version 1.0 database is designed around the following principles:

- Role-based user management
- Clear separation of citizen, officer, and administrator responsibilities
- Complete complaint lifecycle tracking
- Human-in-the-loop AI decision making
- Auditability of AI-assisted decisions
- Preservation of historical complaint data
- Support for Retrieval-Augmented Generation (RAG)
- Referential integrity between related entities
- Extensibility for future features

---

# 2. Core Entities

The Version 1.0 database contains the following core entities:

1. Users
2. Departments
3. Categories
4. Subcategories
5. Complaints
6. Attachments
7. Complaint Status History
8. Internal Notes
9. Notifications
10. AI Decision Logs
11. Audit Logs
12. Knowledge Documents

---

# 3. Entity Definitions

## 3.1 Users

The `users` table stores all platform users.

Citizens, Officers, and Administrators are represented using a single user table with role-based access control.

### Fields

| Field | Type | Constraints | Description |
|---|---|---|---|
| id | UUID | Primary Key | Unique user identifier |
| full_name | VARCHAR | NOT NULL | User's full name |
| email | VARCHAR | UNIQUE, NOT NULL | Login email |
| mobile_number | VARCHAR | NOT NULL | User's mobile number |
| password_hash | VARCHAR | NOT NULL | Secure password hash |
| role | ENUM | NOT NULL | CITIZEN, OFFICER, ADMIN |
| state | VARCHAR | NULL | User's state |
| preferred_language | VARCHAR | NOT NULL | Preferred language |
| department_id | UUID | NULL, FK | Department associated with an officer |
| is_active | BOOLEAN | NOT NULL | Account activation status |
| created_at | TIMESTAMP | NOT NULL | Account creation timestamp |
| updated_at | TIMESTAMP | NOT NULL | Last update timestamp |

### Notes

- Citizens may self-register.
- Officers are created by authorized administrators.
- Administrators are created through system setup or authorized administrators.
- `department_id` is primarily used for Officers.
- Deactivated users cannot authenticate.

---

# 4. Departments

The `departments` table represents government departments responsible for handling grievances.

### Fields

| Field | Type | Constraints | Description |
|---|---|---|---|
| id | UUID | Primary Key | Unique department identifier |
| name | VARCHAR | UNIQUE, NOT NULL | Department name |
| code | VARCHAR | UNIQUE, NOT NULL | Department code |
| description | TEXT | NULL | Department description |
| contact_email | VARCHAR | NULL | Official department contact |
| is_active | BOOLEAN | NOT NULL | Department activation status |
| routing_rules | JSONB | NULL | AI/routing configuration |
| created_at | TIMESTAMP | NOT NULL | Creation timestamp |
| updated_at | TIMESTAMP | NOT NULL | Last update timestamp |

### Notes

Administrators may:

- Activate departments
- Deactivate departments
- Edit department information
- Configure routing rules
- Assign Officers

Departments containing historical complaints shall not be deleted.

---

# 5. Categories

Categories represent broad, globally consistent grievance types.

### Fields

| Field | Type | Constraints | Description |
|---|---|---|---|
| id | UUID | Primary Key | Unique category identifier |
| name | VARCHAR | UNIQUE, NOT NULL | Category name |
| description | TEXT | NULL | Category description |
| is_active | BOOLEAN | NOT NULL | Category activation status |
| created_at | TIMESTAMP | NOT NULL | Creation timestamp |
| updated_at | TIMESTAMP | NOT NULL | Last update timestamp |

### Examples

- Billing
- Service Issue
- Documentation
- Infrastructure
- Public Safety

---

# 6. Subcategories

Subcategories provide department-specific classification under a global category.

### Fields

| Field | Type | Constraints | Description |
|---|---|---|---|
| id | UUID | Primary Key | Unique subcategory identifier |
| category_id | UUID | FK, NOT NULL | Parent category |
| department_id | UUID | FK, NOT NULL | Associated department |
| name | VARCHAR | NOT NULL | Subcategory name |
| description | TEXT | NULL | Subcategory description |
| is_active | BOOLEAN | NOT NULL | Activation status |
| created_at | TIMESTAMP | NOT NULL | Creation timestamp |
| updated_at | TIMESTAMP | NOT NULL | Last update timestamp |

### Example

```text
Billing
├── Electricity Bill → Electricity Department
├── Water Bill → Water Department
└── Property Tax → Municipal Department