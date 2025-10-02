# StudyChain - Decentralized Learning Platform

## Overview
StudyChain revolutionizes education by rewarding learners with SCC tokens for completing study sessions, assignments, and courses. Build your knowledge portfolio on the blockchain and earn while you learn.

## Features

### 📚 Study Session Tracking
- Submit quizzes, assignments, projects, and exams
- Track knowledge points and study time
- Automatic token rewards for completed work

### 🎓 Course System
- Create and manage courses as an instructor
- Enroll in courses to start learning
- Earn graduation bonuses upon completion

### 💎 Token Rewards
- **Quiz**: 2 SCC per completion
- **Assignment**: 5 SCC per completion
- **Project**: 8 SCC per completion
- **Exam**: 10 SCC per completion

## Smart Contract Functions

### Public Functions
- `submit-study-session` - Submit completed study work and earn tokens
- `create-course` - Instructors can create new courses
- `enroll-in-course` - Join a course to start learning
- `update-learner-name` - Set your display name

### Read-Only Functions
- `balance-of` - Check your SCC token balance
- `get-learner-profile` - View learner statistics and progress
- `get-study-session` - Retrieve session details
- `get-course-info` - Get course information
- `get-enrollment-status` - Check enrollment and progress

### Admin Functions
- `approve-session` - Verify and approve submitted work

## Getting Started

1. Deploy the contract to Stacks blockchain
2. Create your learner profile with `update-learner-name`
3. Start submitting study sessions
4. Enroll in courses or create your own

## Token Details
- **Name**: StudyChain Credit
- **Symbol**: SCC
- **Max Supply**: 75,000 SCC
- **Decimals**: 6

## Example Usage

```clarity
;; Submit a quiz
(contract-call? .studychain submit-study-session "quiz" "Introduction to Blockchain" u45)

;; Create a course
(contract-call? .studychain create-course "Smart Contract Development 101" u50000 u12)

;; Enroll in a course
(contract-call? .studychain enroll-in-course u1)
```

## Benefits

- **Learners**: Earn tokens while improving skills
- **Instructors**: Create courses and build student communities
- **Verifiable Credentials**: All achievements stored on blockchain
- **Transparent Progress**: Track learning journey permanently
