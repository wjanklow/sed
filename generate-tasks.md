# Rule: Generating a Task List from a PRD

## Goal
Convert a Product Requirements Document (PRD) into a complete, structured, unambiguous task list that a **junior developer** can execute without guessing.

---

## Output

- **Format:** Markdown (`.md`)
- **Location:** `/tasks/`
- **Filename:** `tasks-[prd-file-name].md`

---

## Process

1. **Receive PRD**  
   The user provides the PRD filename. The assistant must load and analyze it.

2. **Analyze PRD Thoroughly**  
   Extract:
   - Functional requirements  
   - User stories  
   - Technical considerations  
   - Glossary & domain concepts  
   - Risks & assumptions  
   - Rollout/guardrails  

   **The task list MUST explicitly reference glossary/domain concepts when relevant.**

3. **Assess Current State of the Codebase**  
   Review:
   - Architecture  
   - Existing helpers/modules  
   - Layout of frontend/backend  
   - Existing APIs  
   - Any reusable logic  

   Identify:
   - What already exists  
   - What must be added  
   - What must be modified  

4. **Phase 1 — Generate Parent Tasks**  
   - Create **4–8 high-level parent tasks** that reflect the major functional requirements.  
   - Each parent task **must** include:
     - **FR references** (e.g., FR1, FR3, FR6)  
     - **Priority tag** (`P1`, `P2`, `P3`)  
     - **Complexity tag** (`S`, `M`, `L`)

   ### Example Format:
   ```
   - [ ] 1.0 Implement document upload pipeline (FR1, FR2) (P1, M)
   ```

   After generating parent tasks, the assistant must say:

   **"I have generated the high-level tasks. Respond with 'Go' to generate the sub-tasks."**

5. **Wait for Confirmation**  
   Do **not** generate sub-tasks until the user responds with **"Go"**.

6. **Phase 2 — Generate Sub-Tasks**  
   For each parent task:
   - Break down into **clear, sequential** sub-tasks.  
   - Use proper indentation under the parent:

     ```
     - [ ] 1.0 Parent Task (FR1, P1, M)
       - [ ] 1.1 Subtask description  
       - [ ] 1.2 Subtask description  
     ```

   - Include **spike tasks** whenever research/unknowns are present:  
     ```
     - [ ] 2.1 Spike: Evaluate CV approaches for symbol detection
     ```

   - Subtasks must reflect:
     - Domain concepts  
     - User stories  
     - Rollout/guardrails  
     - Edge cases  

7. **Relevant Files Section (REQUIRED)**  
   Before the Tasks section, generate:

   ```
   ## Relevant Files

   - `path/to/file.ts` – Description of purpose  
   - `path/to/file.test.ts` – Tests for file  
   - `api/jobs/upload.ts` – API endpoint  
   - `lib/cv/symbol_parser.ts` – Symbol parsing helpers  

   ### Notes
   - Unit tests must be placed next to their source files.
   - Use the project's existing testing framework.
   ```

8. **Final Structure**  
   The final document must include:

   - `## Relevant Files`
   - `### Notes`
   - `## Tasks`
   - Proper parent + sub-task hierarchy
   - FR references
   - Priority + complexity tags
   - Spike tasks where necessary
   - **At the bottom: an empty Summary section:**

     ```
     ### Summary
     (The process-task-list.md file will populate this automatically.)
     ```

---

## Output Format (Authoritative)

```markdown
## Relevant Files

- `path/to/file.ts` – description  
- `path/to/file.test.ts` – tests  
- `lib/module.ts` – helper logic  
- `api/endpoint.ts` – API handling  

### Notes
- Unit tests live next to implementation files.
- Use the project's configured test runner.

## Tasks

- [ ] 1.0 Parent Task Title (FR references) (Priority) (Complexity)
  - [ ] 1.1 Sub-task description
  - [ ] 1.2 Sub-task description
- [ ] 2.0 Parent Task Title (FR references) (Priority) (Complexity)
  - [ ] 2.1 Sub-task description

### Summary
```

---

## Target Audience
The final task list must be readable by a **junior developer** with low context.  
No ambiguity, no leaps of logic, no assumptions.

---

End of file.
