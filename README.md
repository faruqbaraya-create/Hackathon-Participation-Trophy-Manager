# Hackathon Participation Trophy Manager

## 🏆 Overview

The **Hackathon Participation Trophy Manager** is a blockchain-based system built on the Stacks blockchain using Clarity smart contracts. This project catalogs all the projects you built in 48 hours and never touched again - a humorous yet practical way to track hackathon participation, achievements, and the inevitable lifecycle of sprint-built projects.

## 📋 Description

This system provides two core smart contracts that work together to manage hackathon projects:

1. **Monday Morning Repo Archive Automation**: Automatically archives hackathon repositories exactly 72 hours after the submission deadline
2. **Demo Day Slide to Code Ratio**: Measures how much of your presentation was vaporware vs. actual functionality

## 🎯 Features

### Monday Morning Repo Archive Automation
- **Automated Archiving**: Set up repositories to be automatically archived 72 hours post-deadline
- **Project Registration**: Register hackathon projects with metadata (name, repository, submission time)
- **Status Tracking**: Track project states (active, archived, verified)
- **Owner Management**: Only project owners can manage their repositories
- **Transparency**: Public read access to all project information

### Demo Day Slide to Code Ratio
- **Code Analysis**: Track lines of actual code vs. presentation slides
- **Functionality Scoring**: Rate projects based on actual working features
- **Vaporware Detection**: Calculate the ratio of promises to deliverables
- **Historical Tracking**: Maintain records of all project assessments
- **Statistics**: Generate insights about code-to-slide ratios across projects

## 🛠 Technical Stack

- **Blockchain**: Stacks Blockchain
- **Smart Contract Language**: Clarity
- **Development Framework**: Clarinet
- **Version Control**: Git/GitHub

## 📦 Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) installed
- [Node.js](https://nodejs.org/) (v16 or higher)
- [Git](https://git-scm.com/)

### Setup

```bash
# Clone the repository
git clone https://github.com/faruqbaraya-create/Hackathon-Participation-Trophy-Manager.git

# Navigate to the project directory
cd Hackathon-Participation-Trophy-Manager

# Install dependencies
npm install

# Check contract syntax
clarinet check

# Run tests
npm test
```

## 🚀 Usage

### Deploying Contracts

```bash
# Check contracts for syntax errors
clarinet check

# Run the integrated development environment
clarinet console

# Deploy to testnet (after configuration)
clarinet deploy --testnet
```

### Contract Interactions

#### Monday Morning Repo Archive Automation

```clarity
;; Register a new hackathon project
(contract-call? .monday-morning-repo-archive-automation register-project 
    "My Awesome Hack" 
    "https://github.com/user/awesome-hack" 
    u1709856000)

;; Check if project should be archived
(contract-call? .monday-morning-repo-archive-automation check-archive-status u1)

;; Archive a project (only after 72 hours)
(contract-call? .monday-morning-repo-archive-automation archive-project u1)
```

#### Demo Day Slide to Code Ratio

```clarity
;; Submit project analysis
(contract-call? .demo-day-slide-to-code-ratio submit-project-analysis 
    "My Awesome Hack"
    u500    ;; lines of code
    u50     ;; number of slides
    u3      ;; working features
    u10)    ;; promised features

;; Get project statistics
(contract-call? .demo-day-slide-to-code-ratio get-project-stats u1)

;; Calculate vaporware score
(contract-call? .demo-day-slide-to-code-ratio calculate-vaporware-score u1)
```

## 📁 Project Structure

```
Hackathon-Participation-Trophy-Manager/
├── contracts/
│   ├── monday-morning-repo-archive-automation.clar
│   └── demo-day-slide-to-code-ratio.clar
├── tests/
│   ├── monday-morning-repo-archive-automation.test.ts
│   └── demo-day-slide-to-code-ratio.test.ts
├── settings/
│   ├── Devnet.toml
│   ├── Testnet.toml
│   └── Mainnet.toml
├── Clarinet.toml
├── package.json
├── vitest.config.js
├── tsconfig.json
└── README.md
```

## 🧪 Testing

Run the test suite using:

```bash
npm test
```

Or with Clarinet directly:

```bash
clarinet test
```

## 🔐 Security Considerations

- All project modifications require owner authorization
- Time-based operations use block heights for deterministic execution
- Input validation on all public functions
- Overflow protection on arithmetic operations
- Read-only functions for data queries

## 🤝 Contributing

Contributions are welcome! Please follow these guidelines:

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## 📄 License

This project is licensed under the MIT License.

## 👥 Authors

- **faruqbaraya-create** - Initial work

## 🙏 Acknowledgments

- Built with [Clarinet](https://github.com/hirosystems/clarinet)
- Powered by [Stacks Blockchain](https://www.stacks.co/)
- Inspired by countless hackathon projects that deserved better

## 📞 Support

For questions, issues, or feedback, please open an issue on GitHub.

---

*Remember: Every hackathon project is a trophy, even if it never saw production!* 🏆
