# dummy-cli: high-level design

The parts, how they connect, and why it is built this way.

## 1. Architecture

### Goals and principles

<!-- Three to five rules that settle arguments, such as "works offline first". -->

### Where it sits

<!-- The project as one box, with its users and the systems around it. -->

```mermaid
flowchart LR
    user([User]) --> app[dummy-cli]
    app --> other[(Outside system)]
```

### What shapes the design

<!-- The few requirements that drive it (use their IDs), and what was given up for them. Details go in DECISIONS.md. -->

## 2. The parts

```mermaid
flowchart TD
    a[Part A] --> b[Part B]
    b --> c[(Storage)]
```

| Part | Its job | Requirements it covers |
|---|---|---|
| | | |

## 3. Main flows

<!-- The two to five things that happen most or matter most, one diagram each. -->

```mermaid
sequenceDiagram
    actor User
    User->>Part A: asks for something
    Part A->>Part B: passes it on
    Part B-->>User: answers
```

## 4. Data

<!-- What is stored, where, how long, and what is private. -->

## 5. When things go wrong

<!-- What can fail, what the user sees, and how it recovers. -->

## 6. How it runs

<!-- Where it runs, how it is installed and updated, how you see that it is healthy. -->

## 7. Risks and open questions
