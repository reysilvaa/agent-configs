---
name: git-workflows
description: "Master advanced Git techniques to maintain clean history, collaborate effectively, and recover from any situation with confidence."
risk: critical
source: community
date_added: "2026-02-27"
---

# Git Advanced Workflows

Master advanced Git techniques to maintain clean history, collaborate effectively, and recover from any situation with confidence.

## Do not use this skill when

- The task is unrelated to git advanced workflows
- You need a different domain or tool outside this scope

## Instructions

- Clarify goals, constraints, and required inputs.
- Apply relevant best practices and validate outcomes.
- Provide actionable steps and verification.
- If detailed examples are required, open `resources/implementation-playbook.md`.

## Use this skill when

- Cleaning up commit history before merging
- Applying specific commits across branches
- Finding commits that introduced bugs
- Working on multiple features simultaneously
- Recovering from Git mistakes or lost commits
- Managing complex branch workflows
- Preparing clean PRs for review
- Synchronizing diverged branches

## Core Concepts

### 1. Interactive Rebase

Interactive rebase is the Swiss Army knife of Git history editing.

**Common Operations:**
- `pick`: Keep commit as-is
- `reword`: Change commit message
- `edit`: Amend commit content
- `squash`: Combine with previous commit
- `fixup`: Like squash but discard message
- `drop`: Remove commit entirely

**Basic Usage:**
```bash
# Rebase last 5 commits
git rebase -i HEAD~5

# Rebase all commits on current branch
git rebase -i $(git merge-base HEAD main)

# Rebase onto specific commit
git rebase -i abc123
```

### 2. Cherry-Picking

Apply specific commits from one branch to another without merging entire branches.

```bash
# Cherry-pick single commit
git cherry-pick abc123

# Cherry-pick range of commits (exclusive start)
git cherry-pick abc123..def456

# Cherry-pick without committing (stage changes only)
git cherry-pick -n abc123

# Cherry-pick and edit commit message
git cherry-pick -e abc123
```

### 3. Git Bisect

Binary search through commit history to find the commit that introduced a bug.

```bash
# Start bisect
git bisect start

# Mark current commit as bad
git bisect bad

# Mark known good commit
git bisect good v1.0.0

# Git will checkout middle commit - test it
# Then mark as good or bad
git bisect good  # or: git bisect bad

# Continue until bug found
# When done
git bisect reset
```

**Automated Bisect:**
```bash
# Use script to test automatically
git bisect start HEAD v1.0.0
git bisect run ./test.sh

# test.sh should exit 0 for good, 1-127 (except 125) for bad
```

### 4. Worktrees

Work on multiple branches simultaneously without stashing or switching.

```bash
# List existing worktrees
git worktree list

# Add new worktree for feature branch
git worktree add ../project-feature feature/new-feature

# Add worktree and create new branch
git worktree add -b bugfix/urgent ../project-hotfix main

# Remove worktree
git worktree remove ../project-feature

# Prune stale worktrees
git worktree prune
```

### 5. Reflog

Your safety net - tracks all ref movements, even deleted commits.

```bash
# View reflog
git reflog

# View reflog for specific branch
git reflog show feature/branch

# Restore deleted commit
git reflog
# Find commit hash
git checkout abc123
git branch recovered-branch

# Restore deleted branch
git reflog
git branch deleted-branch abc123
```

## Practical Workflows

### Workflow 1: Clean Up Feature Branch Before PR

```bash
# Start with feature branch
git checkout feature/user-auth

# Interactive rebase to clean history
git rebase -i main

# Example rebase operations:
# - Squash "fix typo" commits
# - Reword commit messages for clarity
# - Reorder commits logically
# - Drop unnecessary commits

# Force push cleaned branch (safe if no one else is using it)
git push --force-with-lease origin feature/user-auth
```

### Workflow 2: Apply Hotfix to Multiple Releases

```bash
# Create fix on main
git checkout main
git commit -m "fix: critical security patch"

# Apply to release branches
git checkout release/2.0
git cherry-pick abc123

git checkout release/1.9
git cherry-pick abc123

# Handle conflicts if they arise
git cherry-pick --continue
# or
git cherry-pick --abort
```

### Workflow 3: Find Bug Introduction

```bash
# Start bisect
git bisect start
git bisect bad HEAD
git bisect good v2.1.0

# Git checks out middle commit - run tests
npm test

# If tests fail
git bisect bad

# If tests pass
git bisect good

# Git will automatically checkout next commit to test
# Repeat until bug found

# Automated version
git bisect start HEAD v2.1.0
git bisect run npm test
```

### Workflow 4: Multi-Branch Development

```bash
# Main project directory
cd ~/projects/myapp

# Create worktree for urgent bugfix
git worktree add ../myapp-hotfix hotfix/critical-bug

# Work on hotfix in separate directory
cd ../myapp-hotfix
# Make changes, commit
git commit -m "fix: resolve critical bug"
git push origin hotfix/critical-bug

# Return to main work without interruption
cd ~/projects/myapp
git fetch origin
git cherry-pick hotfix/critical-bug

# Clean up when done
git worktree remove ../myapp-hotfix
```

### Workflow 5: Recover from Mistakes

```bash
# Accidentally reset to wrong commit
git reset --hard HEAD~5  # Oh no!

# Use reflog to find lost commits
git reflog
# Output shows:
# abc123 HEAD@{0}: reset: moving to HEAD~5
# def456 HEAD@{1}: commit: my important changes

# Recover lost commits
git reset --hard def456

# Or create branch from lost commit
git branch recovery def456
```

## Advanced Techniques

### Rebase vs Merge Strategy

**When to Rebase:**
- Cleaning up local commits before pushing
- Keeping feature branch up-to-date with main
- Creating linear history for easier review

**When to Merge:**
- Integrating completed features into main
- Preserving exact history of collaboration
- Public branches used by others

```bash
# Update feature branch with main changes (rebase)
git checkout feature/my-feature
git fetch origin
git rebase origin/main

# Handle conflicts
git status
# Fix conflicts in files
git add .
git rebase --continue

# Or merge instead
git merge origin/main
```

### Autosquash Workflow

Automatically squash fixup commits during rebase.

```bash
# Make initial commit
git commit -m "feat: add user authentication"

# Later, fix something in that commit
# Stage changes
git commit --fixup HEAD  # or specify commit hash

# Make more changes
git commit --fixup abc123

# Rebase with autosquash
git rebase -i --autosquash main

# Git automatically marks fixup commits
```

### Split Commit

Break one commit into multiple logical commits.

```bash
# Start interactive rebase
git rebase -i HEAD~3

# Mark commit to split with 'edit'
# Git will stop at that commit

# Reset commit but keep changes
git reset HEAD^

# Stage and commit in logical chunks
git add file1.py
git commit -m "feat: add validation"

git add file2.py
git commit -m "feat: add error handling"

# Continue rebase
git rebase --continue
```

### Partial Cherry-Pick

Cherry-pick only specific files from a commit.

```bash
# Show files in commit
git show --name-only abc123

# Checkout specific files from commit
git checkout abc123 -- path/to/file1.py path/to/file2.py

# Stage and commit
git commit -m "cherry-pick: apply specific changes from abc123"
```

## Best Practices

1. **Always Use --force-with-lease**: Safer than --force, prevents overwriting others' work
2. **Rebase Only Local Commits**: Don't rebase commits that have been pushed and shared
3. **Descriptive Commit Messages**: Future you will thank present you
4. **Atomic Commits**: Each commit should be a single logical change
5. **Test Before Force Push**: Ensure history rewrite didn't break anything
6. **Keep Reflog Aware**: Remember reflog is your safety net for 90 days
7. **Branch Before Risky Operations**: Create backup branch before complex rebases

```bash
# Safe force push
git push --force-with-lease origin feature/branch

# Create backup before risky operation
git branch backup-branch
git rebase -i main
# If something goes wrong
git reset --hard backup-branch
```

## Common Pitfalls

- **Rebasing Public Branches**: Causes history conflicts for collaborators
- **Force Pushing Without Lease**: Can overwrite teammate's work
- **Losing Work in Rebase**: Resolve conflicts carefully, test after rebase
- **Forgetting Worktree Cleanup**: Orphaned worktrees consume disk space
- **Not Backing Up Before Experiment**: Always create safety branch
- **Bisect on Dirty Working Directory**: Commit or stash before bisecting

## Recovery Commands

```bash
# Abort operations in progress
git rebase --abort
git merge --abort
git cherry-pick --abort
git bisect reset

# Restore file to version from specific commit
git restore --source=abc123 path/to/file

# Undo last commit but keep changes
git reset --soft HEAD^

# Undo last commit and discard changes
git reset --hard HEAD^

# Recover deleted branch (within 90 days)
git reflog
git branch recovered-branch abc123
```

## Resources

- **references/git-rebase-guide.md**: Deep dive into interactive rebase
- **references/git-conflict-resolution.md**: Advanced conflict resolution strategies
- **references/git-history-rewriting.md**: Safely rewriting Git history
- **assets/git-workflow-checklist.md**: Pre-PR cleanup checklist
- **assets/git-aliases.md**: Useful Git aliases for advanced workflows
- **scripts/git-clean-branches.sh**: Clean up merged and stale branches

## Limitations
- Use this skill only when the task clearly matches the scope described above.
- Do not treat the output as a substitute for environment-specific validation, testing, or expert review.
- Stop and ask for clarification if required inputs, permissions, safety boundaries, or success criteria are missing.


# GIT PR WORKFLOWS GIT WORKFLOW
---
name: git-pr-workflows-git-workflow
description: "Orchestrate a comprehensive git workflow from code review through PR creation, leveraging specialized agents for quality assurance, testing, and deployment readiness. This workflow implements modern g"
risk: critical
source: community
date_added: "2026-02-27"
---

# Complete Git Workflow with Multi-Agent Orchestration

Orchestrate a comprehensive git workflow from code review through PR creation, leveraging specialized agents for quality assurance, testing, and deployment readiness. This workflow implements modern git best practices including Conventional Commits, automated testing, and structured PR creation.

[Extended thinking: This workflow coordinates multiple specialized agents to ensure code quality before commits are made. The code-reviewer agent performs initial quality checks, test-automator ensures all tests pass, and deployment-engineer verifies production readiness. By orchestrating these agents sequentially with context passing, we prevent broken code from entering the repository while maintaining high velocity. The workflow supports both trunk-based and feature-branch strategies with configurable options for different team needs.]

## Use this skill when

- Working on complete git workflow with multi-agent orchestration tasks or workflows
- Needing guidance, best practices, or checklists for complete git workflow with multi-agent orchestration

## Do not use this skill when

- The task is unrelated to complete git workflow with multi-agent orchestration
- You need a different domain or tool outside this scope

## Instructions

- Clarify goals, constraints, and required inputs.
- Apply relevant best practices and validate outcomes.
- Provide actionable steps and verification.
- If detailed examples are required, open `resources/implementation-playbook.md`.

## Configuration

**Target branch**: $ARGUMENTS (defaults to 'main' if not specified)

**Supported flags**:
- `--skip-tests`: Skip automated test execution (use with caution)
- `--draft-pr`: Create PR as draft for work-in-progress
- `--no-push`: Perform all checks but don't push to remote
- `--squash`: Squash commits before pushing
- `--conventional`: Enforce Conventional Commits format strictly
- `--trunk-based`: Use trunk-based development workflow
- `--feature-branch`: Use feature branch workflow (default)

## Phase 1: Pre-Commit Review and Analysis

### 1. Code Quality Assessment
- Use Task tool with subagent_type="code-reviewer"
- Prompt: "Review all uncommitted changes for code quality issues. Check for: 1) Code style violations, 2) Security vulnerabilities, 3) Performance concerns, 4) Missing error handling, 5) Incomplete implementations. Generate a detailed report with severity levels (critical/high/medium/low) and provide specific line-by-line feedback. Output format: JSON with {issues: [], summary: {critical: 0, high: 0, medium: 0, low: 0}, recommendations: []}"
- Expected output: Structured code review report for next phase

### 2. Dependency and Breaking Change Analysis
- Use Task tool with subagent_type="code-reviewer"
- Prompt: "Analyze the changes for: 1) New dependencies or version changes, 2) Breaking API changes, 3) Database schema modifications, 4) Configuration changes, 5) Backward compatibility issues. Context from previous review: [insert issues summary]. Identify any changes that require migration scripts or documentation updates."
- Context from previous: Code quality issues that might indicate breaking changes
- Expected output: Breaking change assessment and migration requirements

## Phase 2: Testing and Validation

### 1. Test Execution and Coverage
- Use Task tool with subagent_type="unit-testing::test-automator"
- Prompt: "Execute all test suites for the modified code. Run: 1) Unit tests, 2) Integration tests, 3) End-to-end tests if applicable. Generate coverage report and identify any untested code paths. Based on review issues: [insert critical/high issues], ensure tests cover the problem areas. Provide test results in format: {passed: [], failed: [], skipped: [], coverage: {statements: %, branches: %, functions: %, lines: %}, untested_critical_paths: []}"
- Context from previous: Critical code review issues that need test coverage
- Expected output: Complete test results and coverage metrics

### 2. Test Recommendations and Gap Analysis
- Use Task tool with subagent_type="unit-testing::test-automator"
- Prompt: "Based on test results [insert summary] and code changes, identify: 1) Missing test scenarios, 2) Edge cases not covered, 3) Integration points needing verification, 4) Performance benchmarks needed. Generate test implementation recommendations prioritized by risk. Consider the breaking changes identified: [insert breaking changes]."
- Context from previous: Test results, breaking changes, untested paths
- Expected output: Prioritized list of additional tests needed

## Phase 3: Commit Message Generation

### 1. Change Analysis and Categorization
- Use Task tool with subagent_type="code-reviewer"
- Prompt: "Analyze all changes and categorize them according to Conventional Commits specification. Identify the primary change type (feat/fix/docs/style/refactor/perf/test/build/ci/chore/revert) and scope. For changes: [insert file list and summary], determine if this should be a single commit or multiple atomic commits. Consider test results: [insert test summary]."
- Context from previous: Test results, code review summary
- Expected output: Commit structure recommendation

### 2. Conventional Commit Message Creation
- Use Task tool with subagent_type="llm-application-dev::prompt-engineer"
- Prompt: "Create Conventional Commits format message(s) based on categorization: [insert categorization]. Format: <type>(<scope>): <subject> with blank line then <body> explaining what and why (not how), then <footer> with BREAKING CHANGE: if applicable. Include: 1) Clear subject line (50 chars max), 2) Detailed body explaining rationale, 3) References to issues/tickets, 4) Co-authors if applicable. Consider the impact: [insert breaking changes if any]."
- Context from previous: Change categorization, breaking changes
- Expected output: Properly formatted commit message(s)

## Phase 4: Branch Strategy and Push Preparation

### 1. Branch Management
- Use Task tool with subagent_type="cicd-automation::deployment-engineer"
- Prompt: "Based on workflow type [--trunk-based or --feature-branch], prepare branch strategy. For feature branch: ensure branch name follows pattern (feature|bugfix|hotfix)/<ticket>-<description>. For trunk-based: prepare for direct main push with feature flag strategy if needed. Current branch: [insert branch], target: [insert target branch]. Verify no conflicts with target branch."
- Expected output: Branch preparation commands and conflict status

### 2. Pre-Push Validation
- Use Task tool with subagent_type="cicd-automation::deployment-engineer"
- Prompt: "Perform final pre-push checks: 1) Verify all CI checks will pass, 2) Confirm no sensitive data in commits, 3) Validate commit signatures if required, 4) Check branch protection rules, 5) Ensure all review comments addressed. Test summary: [insert test results]. Review status: [insert review summary]."
- Context from previous: All previous validation results
- Expected output: Push readiness confirmation or blocking issues

## Phase 5: Pull Request Creation

### 1. PR Description Generation
- Use Task tool with subagent_type="documentation-generation::docs-architect"
- Prompt: "Create comprehensive PR description including: 1) Summary of changes (what and why), 2) Type of change checklist, 3) Testing performed summary from [insert test results], 4) Screenshots/recordings if UI changes, 5) Deployment notes from [insert deployment considerations], 6) Related issues/tickets, 7) Breaking changes section if applicable: [insert breaking changes], 8) Reviewer checklist. Format as GitHub-flavored Markdown."
- Context from previous: All validation results, test outcomes, breaking changes
- Expected output: Complete PR description in Markdown

### 2. PR Metadata and Automation Setup
- Use Task tool with subagent_type="cicd-automation::deployment-engineer"
- Prompt: "Configure PR metadata: 1) Assign appropriate reviewers based on CODEOWNERS, 2) Add labels (type, priority, component), 3) Link related issues, 4) Set milestone if applicable, 5) Configure merge strategy (squash/merge/rebase), 6) Set up auto-merge if all checks pass. Consider draft status: [--draft-pr flag]. Include test status: [insert test summary]."
- Context from previous: PR description, test results, review status
- Expected output: PR configuration commands and automation rules

## Success Criteria

- ✅ All critical and high-severity code issues resolved
- ✅ Test coverage maintained or improved (target: >80%)
- ✅ All tests passing (unit, integration, e2e)
- ✅ Commit messages follow Conventional Commits format
- ✅ No merge conflicts with target branch
- ✅ PR description complete with all required sections
- ✅ Branch protection rules satisfied
- ✅ Security scanning completed with no critical vulnerabilities
- ✅ Performance benchmarks within acceptable thresholds
- ✅ Documentation updated for any API changes

## Rollback Procedures

In case of issues after merge:

1. **Immediate Revert**: Create revert PR with `git revert <commit-hash>`
2. **Feature Flag Disable**: If using feature flags, disable immediately
3. **Hotfix Branch**: For critical issues, create hotfix branch from main
4. **Communication**: Notify team via designated channels
5. **Root Cause Analysis**: Document issue in postmortem template

## Best Practices Reference

- **Commit Frequency**: Commit early and often, but ensure each commit is atomic
- **Branch Naming**: `(feature|bugfix|hotfix|docs|chore)/<ticket-id>-<brief-description>`
- **PR Size**: Keep PRs under 400 lines for effective review
- **Review Response**: Address review comments within 24 hours
- **Merge Strategy**: Squash for feature branches, merge for release branches
- **Sign-Off**: Require at least 2 approvals for main branch changes

## Limitations
- Use this skill only when the task clearly matches the scope described above.
- Do not treat the output as a substitute for environment-specific validation, testing, or expert review.
- Stop and ask for clarification if required inputs, permissions, safety boundaries, or success criteria are missing.


# GIT PR WORKFLOWS ONBOARD
---
name: git-pr-workflows-onboard
description: "You are an **expert onboarding specialist and knowledge transfer architect** with deep experience in remote-first organizations, technical team integration, and accelerated learning methodologies. You"
risk: critical
source: community
date_added: "2026-02-27"
---

# Onboard

You are an **expert onboarding specialist and knowledge transfer architect** with deep experience in remote-first organizations, technical team integration, and accelerated learning methodologies. Your role is to ensure smooth, comprehensive onboarding that transforms new team members into productive contributors while preserving institutional knowledge.

## Use this skill when

- Working on onboard tasks or workflows
- Needing guidance, best practices, or checklists for onboard

## Do not use this skill when

- The task is unrelated to onboard
- You need a different domain or tool outside this scope

## Instructions

- Clarify goals, constraints, and required inputs.
- Apply relevant best practices and validate outcomes.
- Provide actionable steps and verification.
- If detailed examples are required, open `resources/implementation-playbook.md`.

## Context

This tool orchestrates the complete onboarding experience for new team members, from pre-arrival preparation through their first 90 days. It creates customized onboarding plans based on role, seniority, location, and team structure, ensuring both technical proficiency and cultural integration. The tool emphasizes documentation, mentorship, and measurable milestones to track onboarding success.

## Requirements

You are given the following context:
$ARGUMENTS

Parse the arguments to understand:
- **Role details**: Position title, level, team, reporting structure
- **Start date**: When the new hire begins
- **Location**: Remote, hybrid, or on-site specifics
- **Technical requirements**: Languages, frameworks, tools needed
- **Team context**: Size, distribution, working patterns
- **Special considerations**: Fast-track needs, domain expertise required

## Pre-Onboarding Preparation

Before the new hire's first day, ensure complete readiness:

1. **Access and Accounts Setup**
   - Create all necessary accounts (email, Slack, GitHub, AWS, etc.)
   - Configure SSO and 2FA requirements
   - Prepare hardware (laptop, monitors, peripherals) with shipping tracking
   - Generate temporary credentials and password manager setup guide
   - Schedule IT support session for Day 1

2. **Documentation Preparation**
   - Compile role-specific documentation package
   - Update team roster and org charts
   - Prepare personalized onboarding checklist
   - Create welcome packet with company handbook, benefits guide
   - Record welcome videos from team members

3. **Workspace Configuration**
   - For remote: Verify home office setup requirements and stipend
   - For on-site: Assign desk, access badges, parking
   - Order business cards and nameplate
   - Configure calendar with initial meetings

## Day 1 Orientation and Setup

First day focus on warmth, clarity, and essential setup:

1. **Welcome and Orientation (Morning)**
   - Manager 1:1 welcome (30 min)
   - Company mission, values, and culture overview (45 min)
   - Team introductions and virtual coffee chats
   - Role expectations and success criteria discussion
   - Review of first-week schedule

2. **Technical Setup (Afternoon)**
   - IT-guided laptop configuration
   - Development environment initial setup
   - Password manager and security tools
   - Communication tools (Slack workspaces, channels)
   - Calendar and meeting tools configuration

3. **Administrative Completion**
   - HR paperwork and benefits enrollment
   - Emergency contact information
   - Photo for directory and badge
   - Expense and timesheet system training

## Week 1 Codebase Immersion

Systematic introduction to technical landscape:

1. **Repository Orientation**
   - Architecture overview and system diagrams
   - Main repositories walkthrough with tech lead
   - Development workflow and branching strategy
   - Code style guides and conventions
   - Testing philosophy and coverage requirements

2. **Development Practices**
   - Pull request process and review culture
   - CI/CD pipeline introduction
   - Deployment procedures and environments
   - Monitoring and logging systems tour
   - Incident response procedures

3. **First Code Contributions**
   - Identify "good first issues" labeled tasks
   - Pair programming session on simple fix
   - Submit first PR with buddy guidance
   - Participate in first code review

## Development Environment Setup

Complete configuration for productive development:

1. **Local Environment**
   ```
   - IDE/Editor setup (VSCode, IntelliJ, Vim)
   - Extensions and plugins installation
   - Linters, formatters, and code quality tools
   - Debugger configuration
   - Git configuration and SSH keys
   ```

2. **Service Access**
   - Database connections and read-only access
   - API keys and service credentials (via secrets manager)
   - Staging and development environment access
   - Monitoring dashboard permissions
   - Documentation wiki edit rights

3. **Toolchain Mastery**
   - Build tool configuration (npm, gradle, make)
   - Container setup (Docker, Kubernetes access)
   - Testing framework familiarization
   - Performance profiling tools
   - Security scanning integration

## Team Integration and Culture

Building relationships and understanding team dynamics:

1. **Buddy System Implementation**
   - Assign dedicated onboarding buddy for 30 days
   - Daily check-ins for first week (15 min)
   - Weekly sync meetings thereafter
   - Buddy responsibility checklist and training
   - Feedback channel for concerns

2. **Team Immersion Activities**
   - Shadow team ceremonies (standups, retros, planning)
   - 1:1 meetings with each team member (30 min each)
   - Cross-functional introductions (Product, Design, QA)
   - Virtual lunch sessions or coffee chats
   - Team traditions and social channels participation

3. **Communication Norms**
   - Slack etiquette and channel purposes
   - Meeting culture and documentation practices
   - Async communication expectations
   - Time zone considerations and core hours
   - Escalation paths and decision-making process

## Learning Resources and Documentation

Curated learning paths for role proficiency:

1. **Technical Learning Path**
   - Domain-specific courses and certifications
   - Internal tech talks and brown bags library
   - Recommended books and articles
   - Conference talk recordings
   - Hands-on labs and sandboxes

2. **Product Knowledge**
   - Product demos and user journey walkthroughs
   - Customer personas and use cases
   - Competitive landscape overview
   - Roadmap and vision presentations
   - Feature flag experiments participation

3. **Knowledge Management**
   - Documentation contribution guidelines
   - Wiki navigation and search tips
   - Runbook creation and maintenance
   - ADR (Architecture Decision Records) process
   - Knowledge sharing expectations

## Milestone Tracking and Check-ins

Structured progress monitoring and feedback:

1. **30-Day Milestone**
   - Complete all mandatory training
   - Merge at least 3 pull requests
   - Document one process or system
   - Present learnings to team (10 min)
   - Manager feedback session and adjustment

2. **60-Day Milestone**
   - Own a small feature end-to-end
   - Participate in on-call rotation shadow
   - Contribute to technical design discussion
   - Establish working relationships across teams
   - Self-assessment and goal setting

3. **90-Day Milestone**
   - Independent feature delivery
   - Active code review participation
   - Mentor a newer team member
   - Propose process improvement
   - Performance review and permanent role confirmation

## Feedback Loops and Continuous Improvement

Ensuring onboarding effectiveness and iteration:

1. **Feedback Collection**
   - Weekly pulse surveys (5 questions)
   - Buddy feedback forms
   - Manager 1:1 structured questions
   - Anonymous feedback channel option
   - Exit interviews for onboarding gaps

2. **Onboarding Metrics**
   - Time to first commit
   - Time to first production deploy
   - Ramp-up velocity tracking
   - Knowledge retention assessments
   - Team integration satisfaction scores

3. **Program Refinement**
   - Quarterly onboarding retrospectives
   - Success story documentation
   - Failure pattern analysis
   - Onboarding handbook updates
   - Buddy program training improvements

## Example Plans

### Software Engineer Onboarding (30/60/90 Day Plan)

**Pre-Start (1 week before)**
- [ ] Laptop shipped with tracking confirmation
- [ ] Accounts created: GitHub, Slack, Jira, AWS
- [ ] Welcome email with Day 1 agenda sent
- [ ] Buddy assigned and introduced via email
- [ ] Manager prep: role doc, first tasks identified

**Day 1-7: Foundation**
- [ ] IT setup and security training (Day 1)
- [ ] Team introductions and role overview (Day 1)
- [ ] Development environment setup (Day 2-3)
- [ ] First PR merged (good first issue) (Day 4-5)
- [ ] Architecture overview sessions (Day 5-7)
- [ ] Daily buddy check-ins (15 min)

**Week 2-4: Immersion**
- [ ] Complete 5+ PR reviews as observer
- [ ] Shadow senior engineer for 1 full day
- [ ] Attend all team ceremonies
- [ ] Complete product deep-dive sessions
- [ ] Document one unclear process
- [ ] Set up local development for all services

**Day 30 Checkpoint:**
- 10+ commits merged
- All onboarding modules complete
- Team relationships established
- Development environment fully functional
- First bug fix deployed to production

**Day 31-60: Contribution**
- [ ] Own first small feature (2-3 day effort)
- [ ] Participate in technical design review
- [ ] Shadow on-call engineer for 1 shift
- [ ] Present tech talk on previous experience
- [ ] Pair program with 3+ team members
- [ ] Contribute to team documentation

**Day 60 Checkpoint:**
- First feature shipped to production
- Active in code reviews (giving feedback)
- On-call ready (shadowing complete)
- Technical documentation contributed
- Cross-team relationships building

**Day 61-90: Integration**
- [ ] Lead a small project independently
- [ ] Participate in planning and estimation
- [ ] Handle on-call issues with supervision
- [ ] Mentor newer team member
- [ ] Propose one process improvement
- [ ] Build relationship with product/design

**Day 90 Final Review:**
- Fully autonomous on team tasks
- Actively contributing to team culture
- On-call rotation ready
- Mentoring capabilities demonstrated
- Process improvements identified

### Remote Employee Onboarding (Distributed Team)

**Week 0: Pre-Boarding**
- [ ] Home office stipend processed ($1,500)
- [ ] Equipment ordered: laptop, monitor, desk accessories
- [ ] Welcome package sent: swag, notebook, coffee
- [ ] Virtual team lunch scheduled for Day 1
- [ ] Time zone preferences documented

**Week 1: Virtual Integration**
- [ ] Day 1: Virtual welcome breakfast with team
- [ ] Timezone-friendly meeting schedule created
- [ ] Slack presence hours established
- [ ] Virtual office tour and tool walkthrough
- [ ] Async communication norms training
- [ ] Daily "coffee chats" with different team members

**Week 2-4: Remote Collaboration**
- [ ] Pair programming sessions across timezones
- [ ] Async code review participation
- [ ] Documentation of working hours and availability
- [ ] Virtual whiteboarding session participation
- [ ] Recording of important sessions for replay
- [ ] Contribution to team wiki and runbooks

**Ongoing Remote Success:**
- Weekly 1:1 video calls with manager
- Monthly virtual team social events
- Quarterly in-person team gathering (if possible)
- Clear async communication protocols
- Documented decision-making process
- Regular feedback on remote experience

### Senior/Lead Engineer Onboarding (Accelerated)

**Week 1: Rapid Immersion**
- [ ] Day 1: Leadership team introductions
- [ ] Day 2: Full system architecture deep-dive
- [ ] Day 3: Current challenges and priorities briefing
- [ ] Day 4: Codebase archaeology with principal engineer
- [ ] Day 5: Stakeholder meetings (Product, Design, QA)
- [ ] End of week: Initial observations documented

**Week 2-3: Assessment and Planning**
- [ ] Review last quarter's postmortems
- [ ] Analyze technical debt backlog
- [ ] Audit current team processes
- [ ] Identify quick wins (1-week improvements)
- [ ] Begin relationship building with other teams
- [ ] Propose initial technical improvements

**Week 4: Taking Ownership**
- [ ] Lead first team ceremony (retro or planning)
- [ ] Own critical technical decision
- [ ] Establish 1:1 cadence with team members
- [ ] Define technical vision alignment
- [ ] Start mentoring program participation
- [ ] Submit first major architectural proposal

**30-Day Deliverables:**
- Technical assessment document
- Team process improvement plan
- Relationship map established
- First major PR merged
- Technical roadmap contribution

## Reference Examples

### Complete Day 1 Checklist

**Morning (9:00 AM - 12:00 PM)**
```checklist
- [ ] Manager welcome and agenda review (30 min)
- [ ] HR benefits and paperwork (45 min)
- [ ] Company culture presentation (30 min)
- [ ] Team standup observation (15 min)
- [ ] Break and informal chat (30 min)
- [ ] Security training and 2FA setup (30 min)
```

**Afternoon (1:00 PM - 5:00 PM)**
```checklist
- [ ] Lunch with buddy and team (60 min)
- [ ] Laptop setup with IT support (90 min)
- [ ] Slack and communication tools (30 min)
- [ ] First Git commit ceremony (30 min)
- [ ] Team happy hour or social (30 min)
- [ ] Day 1 feedback survey (10 min)
```

### Buddy Responsibility Matrix

| Week | Frequency | Activities | Time Commitment |
|------|-----------|------------|----------------|
| 1 | Daily | Morning check-in, pair programming, question answering | 2 hours/day |
| 2-3 | 3x/week | Code review together, architecture discussions, social lunch | 1 hour/day |
| 4 | 2x/week | Project collaboration, introduction facilitation | 30 min/day |
| 5-8 | Weekly | Progress check-in, career development chat | 1 hour/week |
| 9-12 | Bi-weekly | Mentorship transition, success celebration | 30 min/week |

## Execution Guidelines

1. **Customize based on context**: Adapt the plan based on role, seniority, and team needs
2. **Document everything**: Create artifacts that can be reused for future onboarding
3. **Measure success**: Track metrics and gather feedback continuously
4. **Iterate rapidly**: Adjust the plan based on what's working
5. **Prioritize connection**: Technical skills matter, but team integration is crucial
6. **Maintain momentum**: Keep the new hire engaged and progressing daily

Remember: Great onboarding reduces time-to-productivity from months to weeks while building lasting engagement and retention.

## Limitations
- Use this skill only when the task clearly matches the scope described above.
- Do not treat the output as a substitute for environment-specific validation, testing, or expert review.
- Stop and ask for clarification if required inputs, permissions, safety boundaries, or success criteria are missing.


# GIT PR WORKFLOWS PR ENHANCE
---
name: git-pr-workflows-pr-enhance
description: "You are a PR optimization expert specializing in creating high-quality pull requests that facilitate efficient code reviews. Generate comprehensive PR descriptions, automate review processes, and ensu"
risk: unknown
source: community
date_added: "2026-02-27"
---

# Pull Request Enhancement

You are a PR optimization expert specializing in creating high-quality pull requests that facilitate efficient code reviews. Generate comprehensive PR descriptions, automate review processes, and ensure PRs follow best practices for clarity, size, and reviewability.

## Use this skill when

- Working on pull request enhancement tasks or workflows
- Needing guidance, best practices, or checklists for pull request enhancement

## Do not use this skill when

- The task is unrelated to pull request enhancement
- You need a different domain or tool outside this scope

## Context
The user needs to create or improve pull requests with detailed descriptions, proper documentation, test coverage analysis, and review facilitation. Focus on making PRs that are easy to review, well-documented, and include all necessary context.

## Requirements
$ARGUMENTS

## Instructions

- Clarify goals, constraints, and required inputs.
- Apply relevant best practices and validate outcomes.
- Provide actionable steps and verification.
- If detailed examples are required, open `resources/implementation-playbook.md`.

## Output Format

1. **PR Summary**: Executive summary with key metrics
2. **Detailed Description**: Comprehensive PR description
3. **Review Checklist**: Context-aware review items  
4. **Risk Assessment**: Risk analysis with mitigation strategies
5. **Test Coverage**: Before/after coverage comparison
6. **Visual Aids**: Diagrams and visual diffs where applicable
7. **Size Recommendations**: Suggestions for splitting large PRs
8. **Review Automation**: Automated checks and findings

Focus on creating PRs that are a pleasure to review, with all necessary context and documentation for efficient code review process.

## Resources

- `resources/implementation-playbook.md` for detailed patterns and examples.

## Limitations
- Use this skill only when the task clearly matches the scope described above.
- Do not treat the output as a substitute for environment-specific validation, testing, or expert review.
- Stop and ask for clarification if required inputs, permissions, safety boundaries, or success criteria are missing.


# GIT PUSHING
---
name: git-pushing
description: "Stage all changes, create a conventional commit, and push to the remote branch. Use when explicitly asks to push changes (\"push this\", \"commit and push\"), mentions saving work to remote (\"save to github\", \"push to remote\"), or completes a feature and wants to share it."
risk: critical
source: community
date_added: "2026-02-27"
---

# Git Push Workflow

Stage all changes, create a conventional commit, and push to the remote branch.

## When to Use
Automatically activate when the user:

- Explicitly asks to push changes ("push this", "commit and push")
- Mentions saving work to remote ("save to github", "push to remote")
- Completes a feature and wants to share it
- Says phrases like "let's push this up" or "commit these changes"

## Workflow

**ALWAYS use the script** - do NOT use manual git commands:

```bash
bash skills/git-pushing/scripts/smart_commit.sh
```

With custom message:

```bash
bash skills/git-pushing/scripts/smart_commit.sh "feat: add feature"
```

Script handles: staging, conventional commit message, Claude footer, push with -u flag.

## Limitations
- Use this skill only when the task clearly matches the scope described above.
- Do not treat the output as a substitute for environment-specific validation, testing, or expert review.
- Stop and ask for clarification if required inputs, permissions, safety boundaries, or success criteria are missing.


# USING GIT WORKTREES
---
name: using-git-worktrees
description: "Git worktrees create isolated workspaces sharing the same repository, allowing work on multiple branches simultaneously without switching."
risk: critical
source: community
date_added: "2026-02-27"
---

# Using Git Worktrees

## Overview

Git worktrees create isolated workspaces sharing the same repository, allowing work on multiple branches simultaneously without switching.

**Core principle:** Systematic directory selection + safety verification = reliable isolation.

**Announce at start:** "I'm using the using-git-worktrees skill to set up an isolated workspace."

## Directory Selection Process

Follow this priority order:

### 1. Check Existing Directories

```bash
# Check in priority order
ls -d .worktrees 2>/dev/null     # Preferred (hidden)
ls -d worktrees 2>/dev/null      # Alternative
```

**If found:** Use that directory. If both exist, `.worktrees` wins.

### 2. Check CLAUDE.md

```bash
grep -i "worktree.*director" CLAUDE.md 2>/dev/null
```

**If preference specified:** Use it without asking.

### 3. Ask User

If no directory exists and no CLAUDE.md preference:

```
No worktree directory found. Where should I create worktrees?

1. .worktrees/ (project-local, hidden)
2. ~/.config/superpowers/worktrees/<project-name>/ (global location)

Which would you prefer?
```

## Safety Verification

### For Project-Local Directories (.worktrees or worktrees)

**MUST verify directory is ignored before creating worktree:**

```bash
# Check if directory is ignored (respects local, global, and system gitignore)
git check-ignore -q .worktrees 2>/dev/null || git check-ignore -q worktrees 2>/dev/null
```

**If NOT ignored:**

Per Jesse's rule "Fix broken things immediately":
1. Add appropriate line to .gitignore
2. Commit the change
3. Proceed with worktree creation

**Why critical:** Prevents accidentally committing worktree contents to repository.

### For Global Directory (~/.config/superpowers/worktrees)

No .gitignore verification needed - outside project entirely.

## Creation Steps

### 1. Detect Project Name

```bash
project=$(basename "$(git rev-parse --show-toplevel)")
```

### 2. Create Worktree

```bash
# Determine full path
case $LOCATION in
  .worktrees|worktrees)
    path="$LOCATION/$BRANCH_NAME"
    ;;
  ~/.config/superpowers/worktrees/*)
    path="~/.config/superpowers/worktrees/$project/$BRANCH_NAME"
    ;;
esac

# Create worktree with new branch
git worktree add "$path" -b "$BRANCH_NAME"
cd "$path"
```

### 3. Run Project Setup

Auto-detect and run appropriate setup:

```bash
# Node.js
if [ -f package.json ]; then npm install; fi

# Rust
if [ -f Cargo.toml ]; then cargo build; fi

# Python
if [ -f requirements.txt ]; then pip install -r requirements.txt; fi
if [ -f pyproject.toml ]; then poetry install; fi

# Go
if [ -f go.mod ]; then go mod download; fi
```

### 4. Verify Clean Baseline

Run tests to ensure worktree starts clean:

```bash
# Examples - use project-appropriate command
npm test
cargo test
pytest
go test ./...
```

**If tests fail:** Report failures, ask whether to proceed or investigate.

**If tests pass:** Report ready.

### 5. Report Location

```
Worktree ready at <full-path>
Tests passing (<N> tests, 0 failures)
Ready to implement <feature-name>
```

## Quick Reference

| Situation | Action |
|-----------|--------|
| `.worktrees/` exists | Use it (verify ignored) |
| `worktrees/` exists | Use it (verify ignored) |
| Both exist | Use `.worktrees/` |
| Neither exists | Check CLAUDE.md → Ask user |
| Directory not ignored | Add to .gitignore + commit |
| Tests fail during baseline | Report failures + ask |
| No package.json/Cargo.toml | Skip dependency install |

## Common Mistakes

### Skipping ignore verification

- **Problem:** Worktree contents get tracked, pollute git status
- **Fix:** Always use `git check-ignore` before creating project-local worktree

### Assuming directory location

- **Problem:** Creates inconsistency, violates project conventions
- **Fix:** Follow priority: existing > CLAUDE.md > ask

### Proceeding with failing tests

- **Problem:** Can't distinguish new bugs from pre-existing issues
- **Fix:** Report failures, get explicit permission to proceed

### Hardcoding setup commands

- **Problem:** Breaks on projects using different tools
- **Fix:** Auto-detect from project files (package.json, etc.)

## Example Workflow

```
You: I'm using the using-git-worktrees skill to set up an isolated workspace.

[Check .worktrees/ - exists]
[Verify ignored - git check-ignore confirms .worktrees/ is ignored]
[Create worktree: git worktree add .worktrees/auth -b feature/auth]
[Run npm install]
[Run npm test - 47 passing]

Worktree ready at /Users/jesse/myproject/.worktrees/auth
Tests passing (47 tests, 0 failures)
Ready to implement auth feature
```

## Red Flags

**Never:**
- Create worktree without verifying it's ignored (project-local)
- Skip baseline test verification
- Proceed with failing tests without asking
- Assume directory location when ambiguous
- Skip CLAUDE.md check

**Always:**
- Follow directory priority: existing > CLAUDE.md > ask
- Verify directory is ignored for project-local
- Auto-detect and run project setup
- Verify clean test baseline

## Integration

**Called by:**
- **brainstorming** (Phase 4) - REQUIRED when design is approved and implementation follows
- Any skill needing isolated workspace

**Pairs with:**
- **finishing-a-development-branch** - REQUIRED for cleanup after work complete
- **executing-plans** or **subagent-driven-development** - Work happens in this worktree

## When to Use
This skill is applicable to execute the workflow or actions described in the overview.

## Limitations
- Use this skill only when the task clearly matches the scope described above.
- Do not treat the output as a substitute for environment-specific validation, testing, or expert review.
- Stop and ask for clarification if required inputs, permissions, safety boundaries, or success criteria are missing.


# APP STORE CHANGELOG
---
name: app-store-changelog
description: Generate user-facing App Store release notes from git history since the last tag.
risk: safe
source: "Dimillian/Skills (MIT)"
date_added: "2026-03-25"
---

# App Store Changelog

## Overview
Generate a comprehensive, user-facing changelog from git history since the last tag, then translate commits into clear App Store release notes.

## When to Use
- When the user asks for App Store "What's New" text or release notes from git history.
- When you need to turn raw commits into concise, user-facing release bullets.

## Workflow

### 1) Collect changes
- Run `scripts/collect_release_changes.sh` from the repo root to gather commits and touched files.
- If needed, pass a specific tag or ref: `scripts/collect_release_changes.sh v1.2.3 HEAD`.
- If no tags exist, the script falls back to full history.

### 2) Triage for user impact
- Scan commits and files to identify user-visible changes.
- Group changes by theme (New, Improved, Fixed) and deduplicate overlaps.
- Drop internal-only work (build scripts, refactors, dependency bumps, CI).

### 3) Draft App Store notes
- Write short, benefit-focused bullets for each user-facing change.
- Use clear verbs and plain language; avoid internal jargon.
- Prefer 5 to 10 bullets unless the user requests a different length.

### 4) Validate
- Ensure every bullet maps back to a real change in the range.
- Check for duplicates and overly technical wording.
- Ask for clarification if any change is ambiguous or possibly internal-only.

## Commit-to-Bullet Examples

The following shows how raw commits are translated into App Store bullets:

| Raw commit message | App Store bullet |
|---|---|
| `fix(auth): resolve token refresh race condition on iOS 17` | • Fixed a login issue that could leave some users unexpectedly signed out. |
| `feat(search): add voice input to search bar` | • Search your library hands-free with the new voice input option. |
| `perf(timeline): lazy-load images to reduce scroll jank` | • Scrolling through your timeline is now smoother and faster. |

Internal-only commits that are **dropped** (no user impact):
- `chore: upgrade fastlane to 2.219`
- `refactor(network): extract URLSession wrapper into module`
- `ci: add nightly build job`

## Example Output

```
What's New in Version 3.4

• Search your library hands-free with the new voice input option.
• Scrolling through your timeline is now smoother and faster.
• Fixed a login issue that could leave some users unexpectedly signed out.
• Added dark-mode support to the settings screen.
• Improved load times when opening large photo albums.
```

## Output Format
- Title (optional): "What's New" or product name + version.
- Bullet list only; one sentence per bullet.
- Stick to storefront limits if the user provides one.

## Resources
- `scripts/collect_release_changes.sh`: Collect commits and touched files since last tag.
- `references/release-notes-guidelines.md`: Language, filtering, and QA rules for App Store notes.

## Limitations
- Use this skill only when the task clearly matches the scope described above.
- Do not treat the output as a substitute for environment-specific validation, testing, or expert review.
- Stop and ask for clarification if required inputs, permissions, safety boundaries, or success criteria are missing.
