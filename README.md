**NUS Orbital 26**  
 **Milestone 2**  
Bottom of NUS  
  Nguyen Tri Kien  
                     Duong Nghiep Hoang

# **Motivation**

Managing personal finances is challenging, especially for students and young adults who are just beginning to handle their own expenses. Many people struggle to understand where their money goes each month, making it difficult to build savings habits and achieve long-term financial goals.

To address these challenges, our project aims to engineer NUSave, a comprehensive, personal finance tracking mobile app for Singapore students specificially. The primary objective is to consolidate fragmented financial data streams into a single, cohesive user interface. Rather than functioning as a passive ledger that merely logs historical deficits, NUSave is designed to serve as an active, data-driven financial copilot.

The NUSave with friction-free design can lower the barrier to entry for financial literacy, focusing on three core pillars:

* **Centralized Integration**: Consolidating multi-wallet and multi-account records to eliminate manual data collection.  
* **Visual Data Analytics**: Translating raw transaction logs into comprehensible charts that immediately expose spending anomalies.  
* **Proactive State Management**: Implementing algorithmic alerting and goal-tracking subsystems that actively intercept overspending.

Our application aims to help users gain greater visibility into their spending patterns by automatically organizing and analyzing their financial transactions. Through transaction categorization, spending reports, and financial insights, users can better understand their financial behavior and identify opportunities to improve.

To further enhance financial decision-making, the application integrates with modern AI systems such as GPT, Gemini, and Copilot. By providing these models with structured spending analysis, users can receive personalized financial recommendations, budgeting suggestions, and spending improvement strategies tailored to their current situation.

Our goal is to empower users to make informed financial decisions, develop healthier spending habits, and progress toward their financial goals.

---

# **Application Installation Guide**

## **Prerequisites**

Before running the application, install the following software:

* **Android Studio**  
* **Visual Studio Code** (optional, if you prefer VS Code over Android Studio)  
* **Flutter SDK** (required if running the source code)

## Step 1: Install Android Studio

1. Download and install Android Studio.  
2. Launch Android Studio.

---

## Step 2: Create an Android Emulator

1. Open **Android Studio**.  
2. Navigate to **Tools → AVD Manager** (or **Device Manager** on newer versions).  
3. Click **Create Device**.  
4. Select a device type (e.g., **Phone**) and choose a device model suitable for testing.  
5. Click **Next**.

### **Select a System Image**

1. Choose the Android version you wish to use.  
2. Download the system image if it is not already installed.  
3. Click **Next**.

### **Configure the Emulator**

Configure the emulator with the following recommended settings:

* RAM: Approximately **40% of your computer's available RAM**  
* CPU Cores: **6–7 cores** (depending on your system)  
* Storage: Default settings are sufficient

Click **Finish** to create the emulator.

Launch the emulator before running the application.

## Step 3: Set Up Your Development Environment

You may use either **Android Studio** or **Visual Studio Code**.

### **If Using Visual Studio Code**

Install the following extensions:

* Flutter  
* Android Emulator

Start the emulator by either:

* Launching it from **Android Studio**, or  
* Opening the **Command Palette** (`Ctrl + Shift + P`), typing **Android: Launch Emulator**, and selecting your emulator.

## Step 4: Install the Application

There are two methods to install the application.

### Option 1: Install the APK (Recommended)

1. Download the APK file from [APK Folder](https://drive.google.com/drive/folders/1t_ASqWofKqzADZNI0LGTtPG2q5PLQBx9?usp=drive_link)
2. Ensure the Android emulator is running.  
3. Drag and drop the APK onto the emulator.  
4. The application will be installed automatically.

---

### Option 2: Run from Source Code

1. Clone the project repository:

git clone \<project-link\>

2. Switch to the `main` branch if necessary.  
3. Open the project in Android Studio or Visual Studio Code.  
4. Open a terminal in the project directory and run:

flutter pub get  
flutter run

5. Select the running Android emulator when prompted.

The application will be built and installed automatically.

## Future Improvement

Currently, the application is intended to run on an Android emulator during development and testing.

As future work, the application can be packaged and distributed so that users can install it directly on their Android phones without requiring Android Studio or Flutter.

---

# 

# 

# 

# 

# **User stories**

To systematically guide our application's feature prioritization, we mapped our objectives to explicit target user personas:

* **User Story 1: Time-Constrained Student**  
  As a busy undergraduate balancing multiple campus accounts and digital wallets, I want my transactions to be aggregated and synced automatically within the system, so that I can eliminate the administrative overhead of manual entry for daily purchases.  
* **User Story 2: Visual Learner**  
  As an individual who processes information visually, I want the application to dynamically parse transaction data into interactive charts and categorical breakdowns, so that I can instantly detect which non-essential domains are draining my budget.  
* **User Story 3: Targeted Saver**  
  As a long-term planner saving toward distinct milestones like graduation trips or student loans, I want to establish granular savings targets with automated progress tracking, so that I have visible, data-driven reinforcement regarding my savings velocity.  
* **User Story 4: Impulsive Spender**  
  As a user susceptible to spontaneous monthly overspending, I want an automatic over-expenditure-detection system that pushes real-time alerts, so that I can curb my spending spree before violating my financial boundaries.  
* **User Story 5: Early-Career Professional**  
  As a fresh graduate receiving a structured monthly salary for the first time, I want to implement automated allocation rules to isolate essential fixed expenses immediately upon payroll ingestion, so that I can guarantee my vital liabilities are covered before spending on non-essentials.

---

# 

# 

# 

# 

# 

# **Project Architecture**

## **Overview**

This application is built using a three-tier architecture:

* **Supabase (PostgreSQL)** – Authentication, authorization, and data storage.  
* **Flutter** – Cross-platform frontend (currently supporting Android).  
* **Python Backend** – Business logic, data processing, and machine learning services.

## **Technology Stack**

### **Frontend: Flutter**

Flutter is used to build the mobile application interface.

**Benefits:**

* Fast development with hot reload.  
* Cross-platform capability for future expansion to iOS, Web, and Desktop.  
* Rich UI components for creating a smooth user experience.

---

### **Backend: Python**

Python handles the application's business logic and computationally intensive tasks.

**Benefits:**

* Data processing and machine learning.  
* Large collection of mature libraries and frameworks.

**Examples of backend functionality:**

* Transaction categorization and classification.  
* PDF bank statement processing.  
* Data validation and normalization.  
* Financial analytics and reporting.

**Libraries used:**

* **Regex (`re`)** for text extraction and cleaning.  
* **Camelot** for extracting tables from PDF bank statements.  
* **Pandas** for data processing and transformation.  
* **Machine Learning libraries scikit-learn** for transaction categorization.   
* **FastAPI** for RestFul API service

**Reference:**

[eli-goodfriend/banking-class: Parse and categorize banking transactions](https://github.com/eli-goodfriend/banking-class) 

- We get assistance from this repo on its architecture to create a machine learning algo of our own.  
- We use the Glove dataset to extract merchant descriptions into tokens.

[mitulshah/transaction-categorization · Datasets at Hugging Face](https://huggingface.co/datasets/mitulshah/transaction-categorization). is used for training the ML.

---

### **Database & Authentication: Supabase**

Supabase provides authentication services and a PostgreSQL database.

**Responsibilities:**

* User authentication and authorization.  
* Storage of bank accounts and transaction records.  
* Row-level security policies.

**Benefits:**

* Built on PostgreSQL.  
* Scalable and reliable.  
* Built-in authentication system.  
* Real-time capabilities.  
* Fine-grained access control through Row Level Security (RLS).

---

## **Why a Separate Backend?**

Although Supabase supports server-side functionality, a dedicated Python backend provides several advantages:

### **1\. Advanced Computation**

Many features require complex processing that is better suited for Python, including:

* Transaction categorization.  
* Financial analysis.  
* PDF statement parsing.  
* Machine learning inference.  
* Future AI-powered features.

### **2\. Security**

Sensitive operations are performed on the backend instead of the client.

This prevents exposure of:

* Service role keys.  
* Third-party API credentials.  
* Internal business logic.  
* Machine learning models.

### **3\. Better Data Protection**

In a financial application, protecting user data is critical.

The backend acts as a security layer by:

* Validating requests before database access.  
* Enforcing business rules.  
* Limiting direct database exposure.  
* Sanitizing and verifying uploaded files.  
* Controlling access to sensitive financial information.

### **4\. Easier Maintenance**

Business logic is centralized in one place, making it easier to:

* Update algorithms.  
* Add new financial institutions.  
* Improve categorization models.  
* Deploy fixes without requiring mobile app updates.

---

# **API Architecture**

The Flutter application never communicates directly with sensitive services.

### **API Responsibilities**

* User authentication validation.  
* Transaction management.  
* Bank statement uploads.  
* PDF parsing.  
* Transaction categorization.  
* Financial insights generation.  
* Secure communication between the mobile application and database.

---

## **Security Considerations**

* JWT-based authentication through Supabase.  
* Row Level Security (RLS) for database access control.  
* Sensitive secrets stored only on the backend.  
* Input validation on all API endpoints.

---

# **Machine Learning Documentation**

## **Overview**

The transaction categorization model is adapted from the **banking-class** repository, which provides a proven machine learning architecture for bank transaction classification. The original architecture utilizes **GloVe (Global Vectors for Word Representation)** for feature extraction and a **linear SGDClassifier** for transaction classification.

To improve the model's performance despite the limited amount of training data available, we further trained the classifier using the **mitulshah/transaction-categorization** dataset from Hugging Face. All machine learning development, experimentation, training, and evaluation were performed using **Jupyter Notebook**, enabling rapid prototyping and easier visualization of model performance.

---

## **Machine Learning Architecture**

The model consists of the following components:

1. **Text Preprocessing**  
   * Transaction descriptions are cleaned and normalized.  
   * Unnecessary words and symbols are removed before feature extraction.  
2. **Word Embedding**  
   * Each transaction description is converted into numerical vectors using pretrained **GloVe** word embeddings.  
3. **Classification**  
   * The generated feature vectors are classified using **SGDClassifier**, a linear classifier trained with Stochastic Gradient Descent.  
4. **Model Training**  
   * The model is trained using both manually prepared transaction data and the **mitulshah/transaction-categorization** dataset from Hugging Face.

## **Why GloVe?**

GloVe (Global Vectors for Word Representation) is a pretrained word embedding model developed by researchers at Stanford University. It is trained on billions of words collected from large text corpora, allowing it to capture semantic relationships between words.

The primary reasons for using GloVe are:

* **Large pretrained vocabulary**, containing millions of commonly used English words.  
* **Includes many merchant names** such as McDonald's, Starbucks, Jollibee, and numerous banking-related terms that frequently appear in transaction descriptions.  
* **Captures semantic similarity** between related words, allowing the classifier to generalize better to unseen transactions.  
* **Reduces the amount of training data required**, since meaningful word representations are already learned before training the classifier.

Using pretrained embeddings is particularly beneficial because our project has a relatively limited amount of labeled banking transaction data.

## **Improvements Over the Original Repository**

The project adapts several core ideas from the banking-class repository while introducing improvements to better suit the available data and development workflow.

### **Components adapted from the banking-class repository**

* Machine learning architecture  
* GloVe pretrained word embeddings  
* SGDClassifier-based transaction classifier

### **Improvements introduced**

* Integration of the **mitulshah/transaction-categorization** Hugging Face dataset to increase training data and improve generalization.  
* Migration of the development workflow to **Jupyter Notebook** (`transaction_classifier.ipynb`), allowing:  
  * Faster experimentation  
  * Interactive visualization of training results  
  * Easier debugging  
  * Access to Python's rich machine learning ecosystem

Additionally, several supporting folders from the original repository are retained during development:

* **initial\_setup/** – setup scripts and preprocessing utilities  
* **model\_data/** – trained models and supporting resources  
* **test\_data/** – datasets used for testing and evaluation

These folders mainly provide supporting code for implementing the main notebook (`transaction_classifier.ipynb`).

# **Categorization pipeline**

## Training Pipeline

\+------------------------+  
| Training Data |  
| (train\_data) |  
\+-----------+------------+  
|  
v  
\+------------------------+  
| Preprocessing |  
| \- Text Cleaning |  
| \- GloVe Embedding |  
\+-----------+------------+  
|  
v  
\+------------------------+  
| SGDClassifier |  
| (Model Training) |  
\+-----------+------------+  
|  
| Save Trained Model  
v  
\+------------------------+  
| model.joblib |  
| (Serialized Model) |  
\+------------------------+ 

## Prediction Pipeline

\+------------------------+  
| Merchant Description   |  
| (Input Transaction)    |  
\+-----------+------------+  
           |  
           v  
\+------------------------+  
| Preprocessing          |  
| \- Clean text           |  
| \- Remove stop words    |  
| \- GloVe embedding     |  
| \- Categorize well-known merchantsin Singapore and remove them from our input dataset |

\+-----------+------------+  
           |  
           v  
\+------------------------+  
| model.joblib           |  
| (Trained SGDClassifier)|  
\+-----------+------------+  
           |  
           v  
\+--------------------------------------+  
| Prediction                           |  
| • Merchant Description (Standardized)|  
| • Transaction Category               |  
\+--------------------------------------+

---

# **Main Features**

## **1\. Bank Statement PDF Parsing\[COMPLETED\]**

The application supports parsing OCBC bank statements to automatically extract:

* Account number.  
* Account balance.  
* Transaction history.  
* Transaction amounts and dates.

This significantly reduces manual data entry and enables rapid onboarding of financial records.

Future support for DBS statements may be added when statement export functionality becomes available.

## **2\. Transaction Management**

Users can:

* Create new transactions.  
* Edit existing transactions.  
* Correct transaction details.  
* Maintain accurate monthly financial records.

  ## **3\. AI-Powered Spending Alerts**

The system continuously analyzes spending behavior and can identify unusual or excessive spending patterns.

When abnormal spending is detected, users receive:

* Spending alerts.  
* Budget warnings.  
* Personalized financial advice.  
* Recommendations based on the remaining days in the current month.

  ## **4\. Automatic Transaction Categorization\[COMPLETED\]**

Transactions imported from bank statements are automatically categorized into spending groups such as:

* Food & Dining  
* Transportation  
* Shopping  
* Utilities  
* Healthcare  
* Entertainment  
* Income  
* Donations

Categorization enables users to better understand how their money is being spent and identify areas for improvement.

## **5\. Financial Goal Planning**

Users can create savings goals and prioritize them according to importance.

Examples include:

* Emergency funds.  
* Travel savings.  
* Education expenses.  
* Technology purchases.

Based on the user's income, expenses, and priorities, the system can recommend how funds should be allocated across goals to maximize progress.

## **6\. Spending Visualization\[COMPLETED\]**

Financial data is presented through intuitive visualizations and charts.

Users can view:

* Spending by category.  
* Monthly spending trends.  
* Income versus expenses.  
* Goal progress.  
* Budget performance.

Visual representations help users quickly identify patterns and make more informed financial decisions

## **7\. Financial forecasting**

Users will receive our app future forecasting on their next months spendings.  
The data includes:

* Predict Future Spending: Forecast upcoming expenses based on historical transaction patterns, recurring payments, and expected category-wise spending.  
* Analyze Goal Progress: Estimate the impact of current spending on savings goals.  
* Provide Smart Financial Strategies: Generate personalized budgeting recommendations.

The system was built to help users formulate their financial strategies and achieve their goals.

---

# **Software engineering practice**

## **Development, collaboration & infrastructure**

* **Version Control & Peer Review:** We strictly adhere to a **Feature Branching workflow** via Git and GitHub. Code was never pushed directly to the production line; instead, individual components (e.g., Plaid integration, chart rendering) were built in isolated branches and integrated into the main repository via **Pull Requests (PRs)**. This enforced peer code reviews, ensuring codebase readability and preventing breaking changes from reaching production.  
* **System & Relational Database Design:** Prior to writing code, we mapped our data architecture using relational database modeling tools. Our **PostgreSQL** schema was highly normalized across distinct entities (e.g., users, bank accounts, transaction logs), utilizing explicit foreign keys to maintain **strict referential integrity** and prevent data anomalies.  
* **Cross-Platform Compilation:** We engineered the mobile application using **Flutter and Dart**. Adopting Flutter's declarative layout model allowed us to build custom UI blocks once and natively compile them for both iOS and Android, dramatically reducing frontend development overhead.

## **System communication & API Design**

* **Protocol & Data Serialization:** System components communicated via a stateless **RESTful API layer over HTTPS**, with **JSON** serving as the lightweight data exchange standard. The Flask backend functioned as a secure API gateway, parsing client actions and formatting raw database payloads into readable data blocks for the mobile frontend.  
* **Secure Ingestion Pipeline:** To bridge the gap between user bank accounts and our interface, we securely integrated the **Plaid API**. The backend intercepted transaction webhooks, securely exchanged tokens, and normalized the encrypted banking feeds before recording them to our persistent ledger.

## **Data management**

### 

* **Data Integrity Maintenance:** All core transactions, balance tracking, and user account metrics were managed via **PostgreSQL**. Its strict compliance with **ACID properties** guaranteed that even if an API call failed mid-execution, financial logs would not be left in a corrupted or half-written state.  
* **Incremental Testing & Verification:** Throughout development, API endpoints were rigorously verified using **manual route testing** (via tools like Postman) to validate response codes, error handling, and JSON payloads. On the frontend, Flutter widgets were incrementally tested during local runtime to ensure layouts scaled fluidly across varying mobile screen dimensions.

### **Architectural Regulation: Strict Model-View-Controller (MVC) Boundaries**

To prevent our code from dissolving into tightly coupled "spaghetti code”, we enforced a strict separation of concerns by regulating how data flows through the **Model-View-Controller (MVC)** architectural pattern.

Our team regulations defined clear boundaries for each layer:

* **The View (Presentation Layer \- Flutter):** Regulated to be entirely passive. View files are strictly forbidden from executing calculations, making direct database calls, or processing raw JSON. Their sole responsibility is to render UI widgets and forward user actions (like tapping an "Add Expense" button) to the controller layer.  
* **The Controller (Application Logic \- Flask Backend):** Acts as the centralized structural intermediary. The Flask server intercepts incoming HTTP requests from the View, validates the payload tokens, handles business logic (such as calculating budget caps), and dictates when to read or write data.  
* **The Model (Data Layer \- PostgreSQL Schemas):** Defines the structural blueprint of our entities (Users, Transactions, Accounts). It handles data persistence and guarantees that database objects conform to strict typing and relationships before any transaction is finalized.

---

# 

# **Testing pipeline**

## **Overview**

Our testing strategy ensures the stability of our application through a mix of **localized manual verification** and **automated Continuous Integration (CI)** pipelines. Every major feature undergoes manual verification before being pushed, where GitHub Actions automatically handles code style compliance and build execution.  
During Flutter application development, we adopted separate testing and production environments by utilizing environment variables. Development services, such as localhost, are configured for testing, while production services use deployed endpoints. This separation allows developers to switch between environments easily, reducing deployment errors, improving testing efficiency, and enabling the team to focus on implementing features and resolving bugs without modifying the application code. 

## **Automated testing (CI/CD)**

Two distinct pipelines run independently in clean virtual environments upon every code modification (`push`) or modification review request (`pull_request`) targeting the primary codebase. 

* The backend automation workflow focuses on strict static code analysis and linting compliance. It ensures that any committed Python code adheres strictly to standard formatting guidelines before it can be merged.   
* The frontend pipeline (`Flutter CI`) acts as our critical build verification gateway. It automatically validates that the Flutter mobile interface compiles cleanly without errors, completely eliminating the risk of committing code that crashes the build. 

---

# **Production pipeline**

For production deployment, we containerized the Python backend **using Docker File and Docker Compose** to ensure a consistent and portable runtime environment. The Docker configuration files are then used by **Railway** to build and deploy the application to a production server. This deployment pipeline simplifies server configuration, ensures consistent behavior across environments, and streamlines future updates and maintenance. 

## 

## **References**

1. Pennington, J., Socher, R., & Manning, C. D. (2014). *GloVe: Global Vectors for Word Representation*. Proceedings of the 2014 Conference on Empirical Methods in Natural Language Processing (EMNLP).  
2. Scikit-learn Developers. *SGDClassifier Documentation*. [https://scikit-learn.org/stable/modules/generated/sklearn.linear\_model.SGDClassifier.html](https://scikit-learn.org/stable/modules/generated/sklearn.linear_model.SGDClassifier.html)  
3. Hugging Face. *mitulshah/transaction-categorization Dataset*. [https://huggingface.co/datasets/mitulshah/transaction-categorization](https://huggingface.co/datasets/mitulshah/transaction-categorization)  
4. Banking-class Repository (State-of-the-art reference implementation).

