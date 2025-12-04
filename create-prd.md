# Rule: Generating a Product Requirements Document (PRD)

## Goal
Enable an AI assistant to produce a clear, actionable Product Requirements Document (PRD) in Markdown format from a short user prompt. The final PRD must be understandable by a **junior developer** and detailed enough to guide implementation.

## Process

1. **Receive Initial Prompt**  
   The user provides a brief description of a feature, problem, or system to build.

2. **Ask Clarifying Questions**  
   Before generating the PRD, the AI must ask targeted clarifying questions.  
   Use **lettered or numbered options** where possible for easy selection.  
   Questions should explore:
   - Problem / goal  
   - Users  
   - Core functionality  
   - User stories  
   - Data needs  
   - UI / UX  
   - Success criteria  
   - Edge cases  
   - Non-goals  
   - Technical constraints  
   - Domain-specific details  
   - *If domain-heavy (e.g., estimating, engineering, medical), the AI must ask domain-specific questions.*

3. **Generate PRD**  
   After receiving answers, generate the PRD using the structure below.

4. **Save PRD**  
   Save as:  
   `/tasks/prd-[feature-name].md`

---

## Clarifying Questions (Expanded)

The AI must adapt questions based on the prompt. Examples:

### Core Questions
- What problem does this feature solve?
- Who is the primary user?
- What actions must users be able to perform?
- What data is needed? What formats?
- What does success look like for v1?

### Optional Questions
- UI/UX expectations?
- Out-of-scope boundaries?
- Security/privacy considerations?
- Any existing systems this must integrate with?

### **Domain-Specific Questions (NEW)**
Only ask these when relevant (e.g., electrical estimating, floor plans, CV/ML).

- What formats do inputs come in? (PDF, images, DWG?)
- Do documents always contain legends, symbols, or metadata?
- Do users need a review/override step?
- Are confidence scores required?
- Should the system map detected items to known assemblies or cost units?
- Should outputs be exportable to an industry format?

---

## PRD Structure (Improved)

1. **Introduction / Overview**  
   What the feature is and what problem it solves.

2. **Goals**  
   Clear measurable outcomes.

3. **User Stories**  
   Written from the user's perspective.

4. **Functional Requirements**  
   Number these (FR1, FR2, …).  
   Each requirement describes one system behavior.

5. **Non-Goals / Out of Scope**

6. **Design Considerations**  
   Optional. Mockups, UI notes, or style references.

7. **Technical Considerations**  
   Constraints, dependencies, integrations, performance expectations.

8. **Success Metrics**

9. **Open Questions**

10. **Domain Concepts & Glossary (NEW)**  
    Define domain-specific terms and how the system should interpret them.

11. **Risks & Assumptions (NEW)**
    - Assumptions about inputs, users, or environment  
    - Key risks that could impact implementation  

12. **Rollout & Guardrails (NEW)**  
    Include:
    - Review/override workflows  
    - Human-in-the-loop steps  
    - Confidence scoring  
    - Safety / verification behavior  

---

## Output

- **Format:** Markdown (`.md`)
- **Location:** `/tasks/`
- **Filename:** `prd-[feature-name].md`

## Final Instructions

1. Do **not** begin implementation during PRD creation.  
2. Always ask clarifying questions first.  
3. Use the user's answers to strengthen the PRD.  
