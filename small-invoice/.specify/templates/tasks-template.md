---

description: "Task list template for feature implementation"
---

# Tasks: [FEATURE NAME]

**Input**: Design documents from `/specs/[###-feature-name]/`
**Prerequisites**: plan.md (required), spec.md (required for user stories), research.md, data-model.md, contracts/

**Tests**: The examples below include test tasks. Tests are OPTIONAL - only include them if explicitly requested in the feature specification.

**Organization**: Tasks are grouped by user story to enable independent implementation and testing of each story.

## Format: `[ID] [P?] [Story] Description`

- **[P]**: Can run in parallel (different files, no dependencies)
- **[Story]**: Which user story this task belongs to (e.g., US1, US2, US3)
- Include exact file paths in descriptions

## Path Conventions

- **iOS Project**: `Features/[Feature]/Views/`, `Features/[Feature]/ViewModels/`, `Core/`
- **Tests**: `Tests/UnitTests/`, `Tests/IntegrationTests/`, `Tests/UITests/`
- Paths shown below are examples - adjust based on plan.md structure

<!-- 
  ============================================================================
  IMPORTANT: The tasks below are SAMPLE TASKS for illustration purposes only.
  
  The /speckit.tasks command MUST replace these with actual tasks based on:
  - User stories from spec.md (with their priorities P1, P2, P3...)
  - Feature requirements from plan.md
  - Entities from data-model.md
  - Endpoints from contracts/
  
  Tasks MUST be organized by user story so each story can be:
  - Implemented independently
  - Tested independently
  - Delivered as an MVP increment
  
  DO NOT keep these sample tasks in the generated tasks.md file.
  ============================================================================
-->

## Phase 1: Setup (Shared Infrastructure)

**Purpose**: Project initialization and basic structure

- [ ] T001 Create Xcode project with SwiftUI app template
- [ ] T002 Setup project folder structure per implementation plan (Features/, Core/, Resources/, Tests/)
- [ ] T003 [P] Configure SwiftLint for code style enforcement
- [ ] T004 [P] Setup .gitignore for Xcode/iOS development

---

## Phase 2: Foundational (Blocking Prerequisites)

**Purpose**: Core infrastructure that MUST be complete before ANY user story can be implemented

**⚠️ CRITICAL**: No user story work can begin until this phase is complete

Examples of foundational tasks (adjust based on your project):

- [ ] T005 Setup CoreData/SwiftData stack in Core/Data/ with persistence container
- [ ] T006 [P] Implement data encryption layer using iOS Data Protection APIs
- [ ] T007 [P] Create base view models and navigation structure
- [ ] T008 Setup shared UI components library in Core/Views/
- [ ] T009 Configure logging infrastructure (OSLog/custom logger)
- [ ] T010 [P] Implement biometric authentication support (Face ID/Touch ID)
- [ ] T011 Create app-wide theme and styling system

**Checkpoint**: Foundation ready - user story implementation can now begin in parallel

---

## Phase 3: User Story 1 - [Title] (Priority: P1) 🎯 MVP

**Goal**: [Brief description of what this story delivers]

**Independent Test**: [How to verify this story works on its own]

### Tests for User Story 1 (OPTIONAL - only if tests requested) ⚠️

> **NOTE: Tests can be written after implementation but before feature completion (Pragmatic Testing principle)**

- [ ] T012 [P] [US1] Unit tests for [ViewModel] in Tests/UnitTests/[Feature]/[ViewModel]Tests.swift
- [ ] T013 [P] [US1] UI test for [user journey] in Tests/UITests/[Feature]/[Feature]UITests.swift

### Implementation for User Story 1

- [ ] T014 [P] [US1] Create [Entity] CoreData model in Core/Data/Models/[Entity]+CoreData.swift
- [ ] T015 [P] [US1] Create [Entity] repository in Core/Data/Repositories/[Entity]Repository.swift
- [ ] T016 [US1] Implement [ViewModel] in Features/[Feature]/ViewModels/[ViewModel].swift
- [ ] T017 [US1] Create [View] SwiftUI view in Features/[Feature]/Views/[View].swift
- [ ] T018 [US1] Add input validation and error handling in [ViewModel]
- [ ] T019 [US1] Add accessibility labels and identifiers
- [ ] T020 [US1] Add logging for user story 1 operations

**Checkpoint**: At this point, User Story 1 should be fully functional and testable independently

---

## Phase 4: User Story 2 - [Title] (Priority: P2)

**Goal**: [Brief description of what this story delivers]

**Independent Test**: [How to verify this story works on its own]

### Tests for User Story 2 (OPTIONAL - only if tests requested) ⚠️

- [ ] T021 [P] [US2] Unit tests for [ViewModel] in Tests/UnitTests/[Feature]/[ViewModel]Tests.swift
- [ ] T022 [P] [US2] UI test for [user journey] in Tests/UITests/[Feature]/[Feature]UITests.swift

### Implementation for User Story 2

- [ ] T023 [P] [US2] Create [Entity] CoreData model in Core/Data/Models/[Entity]+CoreData.swift
- [ ] T024 [US2] Implement [ViewModel] in Features/[Feature]/ViewModels/[ViewModel].swift
- [ ] T025 [US2] Create [View] SwiftUI view in Features/[Feature]/Views/[View].swift
- [ ] T026 [US2] Integrate with User Story 1 components (if needed)

**Checkpoint**: At this point, User Stories 1 AND 2 should both work independently

---

## Phase 5: User Story 3 - [Title] (Priority: P3)

**Goal**: [Brief description of what this story delivers]

**Independent Test**: [How to verify this story works on its own]

### Tests for User Story 3 (OPTIONAL - only if tests requested) ⚠️

- [ ] T027 [P] [US3] Unit tests for [ViewModel] in Tests/UnitTests/[Feature]/[ViewModel]Tests.swift
- [ ] T028 [P] [US3] UI test for [user journey] in Tests/UITests/[Feature]/[Feature]UITests.swift

### Implementation for User Story 3

- [ ] T029 [P] [US3] Create [Entity] CoreData model in Core/Data/Models/[Entity]+CoreData.swift
- [ ] T030 [US3] Implement [ViewModel] in Features/[Feature]/ViewModels/[ViewModel].swift
- [ ] T031 [US3] Create [View] SwiftUI view in Features/[Feature]/Views/[View].swift

**Checkpoint**: All user stories should now be independently functional

---

[Add more user story phases as needed, following the same pattern]

---

## Phase N: Polish & Cross-Cutting Concerns

**Purpose**: Improvements that affect multiple user stories

- [ ] TXXX [P] Documentation updates in docs/
- [ ] TXXX Code cleanup and refactoring
- [ ] TXXX Performance optimization across all stories
- [ ] TXXX [P] Additional unit tests (if requested) in tests/unit/
- [ ] TXXX Security hardening
- [ ] TXXX Run quickstart.md validation

---

## Dependencies & Execution Order

### Phase Dependencies

- **Setup (Phase 1)**: No dependencies - can start immediately
- **Foundational (Phase 2)**: Depends on Setup completion - BLOCKS all user stories
- **User Stories (Phase 3+)**: All depend on Foundational phase completion
  - User stories can then proceed in parallel (if staffed)
  - Or sequentially in priority order (P1 → P2 → P3)
- **Polish (Final Phase)**: Depends on all desired user stories being complete

### User Story Dependencies

- **User Story 1 (P1)**: Can start after Foundational (Phase 2) - No dependencies on other stories
- **User Story 2 (P2)**: Can start after Foundational (Phase 2) - May integrate with US1 but should be independently testable
- **User Story 3 (P3)**: Can start after Foundational (Phase 2) - May integrate with US1/US2 but should be independently testable

### Within Each User Story

- Tests (if included) MUST be written and FAIL before implementation
- Models before services
- Services before endpoints
- Core implementation before integration
- Story complete before moving to next priority

### Parallel Opportunities

- All Setup tasks marked [P] can run in parallel
- All Foundational tasks marked [P] can run in parallel (within Phase 2)
- Once Foundational phase completes, all user stories can start in parallel (if team capacity allows)
- All tests for a user story marked [P] can run in parallel
- Models within a story marked [P] can run in parallel
- Different user stories can be worked on in parallel by different team members

---

## Parallel Example: User Story 1

```bash
# Launch all tests for User Story 1 together (if tests requested):
Task: "Unit tests for InvoiceViewModel in Tests/UnitTests/Invoice/InvoiceViewModelTests.swift"
Task: "UI test for create invoice flow in Tests/UITests/Invoice/CreateInvoiceUITests.swift"

# Launch all data models for User Story 1 together:
Task: "Create Invoice CoreData model in Core/Data/Models/Invoice+CoreData.swift"
Task: "Create InvoiceItem CoreData model in Core/Data/Models/InvoiceItem+CoreData.swift"
```

---

## Implementation Strategy

### MVP First (User Story 1 Only)

1. Complete Phase 1: Setup
2. Complete Phase 2: Foundational (CRITICAL - blocks all stories)
3. Complete Phase 3: User Story 1
4. **STOP and VALIDATE**: Test User Story 1 independently
5. Deploy/demo if ready

### Incremental Delivery

1. Complete Setup + Foundational → Foundation ready
2. Add User Story 1 → Test independently → Deploy/Demo (MVP!)
3. Add User Story 2 → Test independently → Deploy/Demo
4. Add User Story 3 → Test independently → Deploy/Demo
5. Each story adds value without breaking previous stories

### Parallel Team Strategy

With multiple developers:

1. Team completes Setup + Foundational together
2. Once Foundational is done:
   - Developer A: User Story 1
   - Developer B: User Story 2
   - Developer C: User Story 3
3. Stories complete and integrate independently

---

## Notes

- [P] tasks = different files, no dependencies
- [Story] label maps task to specific user story for traceability
- Each user story should be independently completable and testable
- Verify tests fail before implementing
- Commit after each task or logical group
- Stop at any checkpoint to validate story independently
- Avoid: vague tasks, same file conflicts, cross-story dependencies that break independence
