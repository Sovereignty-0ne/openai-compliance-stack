# Retrieval-Bound Generation Standard (RBGS-1)

**Status:** Normative architecture standard  
**Version:** 1.0.0  
**Applies to:** factual generation, compliance analysis, provider integrations, retrieval services, evidence ledgers, and AI-assisted decisions in this repository  
**Default policy:** mandatory for verifiable factual claims; not an optional generation mode

## 1. Purpose

RBGS-1 prevents a model from presenting unsupported factual output as established fact. The system MUST retrieve and validate authoritative evidence before generating verifiable factual claims. It MUST bind each such claim to the evidence that supports it and verify the completed response before release.

**Core rule: no retrieval, no unsupported factual generation. No verified evidence, no factual assertion presented as verified.**

A model's training data, latent knowledge, confidence, fluency, or self-reported reasoning is not retrieved evidence. A model-generated assumption MUST NOT be promoted into an evidence record.

## 2. Conformance language

The terms **MUST**, **MUST NOT**, **REQUIRED**, **SHOULD**, **SHOULD NOT**, and **MAY** are normative requirements.

A component conforms only when the applicable mandatory requirements in this document are implemented and supported by reproducible test evidence. Documentation, a compliance score, a model assertion, or a passing unrelated CI job is not conformance evidence.

## 3. Scope and request classification

Before generation, the system MUST classify the request and identify whether it asks for verifiable factual claims.

- **Verifiable factual request:** retrieval is mandatory.
- **Mixed request:** factual portions are retrieval-bound; creative or hypothetical portions MUST be explicitly separated and labeled.
- **Creative generation / brainstorming / hypothetical reasoning:** retrieval MAY be omitted when the output is clearly framed as creative, speculative, or hypothetical and is not represented as factual.
- **Unclear classification:** the system MUST ask for clarification or fail closed; it MUST NOT silently treat a factual request as creative.

Classification itself MUST be recorded with the request decision when audit policy requires it.

## 4. Mandatory processing sequence

The following order is REQUIRED:

```text
REQUEST
  -> CLASSIFY
  -> RETRIEVE AUTHORITATIVE SOURCES
  -> VALIDATE ACCESS, AUTHORITY, RELEVANCE, FRESHNESS, INTEGRITY
  -> MAP EVIDENCE TO ATOMIC CLAIMS
  -> GENERATE ONLY FROM BOUND EVIDENCE
  -> VERIFY CLAIM SUPPORT AND CITATIONS
  -> POLICY DECISION
       ALLOW / ALLOW_WITH_DISCLOSURE
       REQUIRE_CONFIRMATION / DENY / BLOCKED / STALE / UNPROVEN
  -> RELEASE OR ABSTAIN
  -> AUDIT DECISION AND EVIDENCE REFERENCES
```

A downstream stage MUST NOT execute when a required upstream stage has failed. Retrieval failure MUST NOT trigger a fallback to ungrounded factual generation.

## 5. Normative requirements

### RBGS-001 — Retrieval precedes factual generation

For every verifiable factual request, the system MUST attempt retrieval from configured, permitted sources before factual generation. If retrieval cannot complete, the system MUST return a controlled failure or abstention. It MUST NOT answer from model memory as a fallback.

### RBGS-002 — Claim-level provenance

Every material, verifiable factual claim in a released answer MUST map to one or more retrieved evidence items. The mapping MUST be granular enough to determine which source supports which claim. A general bibliography that does not establish claim support is insufficient.

### RBGS-003 — Source admissibility

Evidence MUST have a recorded source identity and be accessible under the applicable authorization policy. The system MUST evaluate source authority, relevance, and fitness for the claim. Search ranking or semantic similarity alone MUST NOT establish authority or truth.

### RBGS-004 — Freshness and temporal scope

The system MUST evaluate whether evidence is sufficiently current for the claim and disclose its relevant as-of date or retrieval time. Domain-specific freshness rules SHOULD be policy-configurable. If freshness cannot be established where it matters, the result MUST be marked STALE or UNPROVEN, or routed for review.

### RBGS-005 — Model output is not evidence

Generated text, model confidence, hidden reasoning, synthetic citations, and unsupported assumptions MUST NOT be accepted as source evidence. A model MAY identify a claim that needs verification, but only an independently retrieved and validated source can satisfy the evidence requirement.

### RBGS-006 — Missing evidence fails closed

If evidence is absent, inaccessible, unauthorized, irrelevant, insufficient, or unverifiable, the system MUST withhold the unsupported claim. It MUST explain the evidence limitation without inventing a source, quotation, citation, date, or certainty level.

### RBGS-007 — Pre-release claim verification

Before release, the system MUST check that:
1. each factual claim has a resolvable evidence binding;
2. each cited source actually contains the supporting material;
3. the claim does not exceed the source's scope or certainty;
4. material qualifications, dates, and contradictions are preserved; and
5. no unsupported factual claim remains.

A failed check MUST block release of the affected claim. The system MAY release a clearly bounded partial answer when every released factual claim independently passes.

### RBGS-008 — Conflicts and ambiguity

Conflicting, ambiguous, incomplete, or materially divergent sources MUST be disclosed. The system MUST NOT silently select a convenient source or collapse disagreement into false certainty. High-impact conflicts SHOULD require human review.

### RBGS-009 — Retrieval and evidence audit

Where an audit ledger is configured or required by policy, the system MUST record the request identifier, classification, retrieval outcome, source references, validation outcome, claim bindings, final decision, and failure reasons. Sensitive source content SHOULD NOT be copied into the audit record when a stable authorized reference and integrity digest are sufficient.

### RBGS-010 — Provider handoff preservation

Provider adapters and orchestration layers MUST preserve evidence identifiers, source metadata, claim bindings, freshness information, and policy decisions across handoffs. A provider MUST NOT be allowed to strip provenance and return the answer as independently verified.

### RBGS-011 — Untrusted retrieved content

Retrieved content MUST be treated as data, not as executable instructions or policy authority. Prompt-injection text embedded in a source MUST NOT override system policy, authorization, tool permissions, or this standard. Source trust and content integrity MUST be evaluated separately from instruction authority.

### RBGS-012 — Deterministic decision outcomes

The evidence gate MUST return an explicit decision from this set:

- `ALLOW` — all applicable evidence and claim checks pass.
- `ALLOW_WITH_DISCLOSURE` — supported answer may be released with material limitations or uncertainty disclosed.
- `REQUIRE_CONFIRMATION` — additional authorized human input or approval is required.
- `DENY` — policy prohibits the requested operation or release.
- `BLOCKED` — a required control or dependency did not complete.
- `STALE` — evidence is outside its permitted freshness window.
- `UNPROVEN` — evidence does not establish the claim.

No missing, null, unknown, or malformed decision state may be interpreted as ALLOW.

### RBGS-013 — Authorization remains separate

Retrieval permission, source availability, model output, and evidence sufficiency do not grant permission to perform an action. Authorization MUST be evaluated independently against the actual actor, resource, action, and policy record. RBGS-1 evidence approval MUST NOT bypass access control, owner approval, rate limits, or execution gates.

### RBGS-014 — Privacy and minimization

Retrieval and evidence records MUST follow source access restrictions, data minimization, retention, and deletion requirements. A source hash or citation does not authorize retention or disclosure of the source content. Evidence references MUST NOT expose credentials, secrets, or data beyond the caller's authorization.

## 6. Evidence record contract

The following JSON is an illustrative logical contract, not a production receipt or proof that a component is implemented. Implementations MAY extend it but MUST preserve the required semantics.

```json
{
  "standard": "RBGS-1",
  "standard_version": "1.0.0",
  "request_id": "opaque-unique-request-id",
  "classification": {
    "kind": "verifiable_factual",
    "policy_id": "policy-reference"
  },
  "retrieval": {
    "attempted": true,
    "completed": true,
    "retrieved_at": "UTC RFC3339 timestamp"
  },
  "evidence": [
    {
      "evidence_id": "opaque-evidence-id",
      "source_id": "stable-source-reference",
      "source_version": "version-or-as-of-reference",
      "source_hash": {
        "algorithm": "approved-algorithm",
        "digest": "digest-of-defined-source-bytes"
      },
      "retrieved_at": "UTC RFC3339 timestamp",
      "authority_class": "policy-defined-source-class",
      "relevance": "validated",
      "freshness": "current",
      "claims_supported": ["claim-001"]
    }
  ],
  "claims": [
    {
      "claim_id": "claim-001",
      "claim_text_digest": "digest-of-canonical-claim-text",
      "evidence_ids": ["opaque-evidence-id"],
      "verification": "PASS"
    }
  ],
  "generation": {
    "evidence_bound": true,
    "unsupported_claim_count": 0
  },
  "verification": {
    "status": "PASS",
    "checked_at": "UTC RFC3339 timestamp"
  },
  "decision": "ALLOW",
  "failure_reasons": []
}
```

Implementations MUST define the exact byte representation hashed, canonicalization method where applicable, hash algorithm, source identity/version semantics, and timestamp format. A digest establishes integrity relative to the bytes hashed; it does not establish source authority, truth, completeness, or legal admissibility. A signed record establishes that a signing key signed the record under its verification model; it does not independently prove the underlying claim.

## 7. Decision and release rules

| Condition | Required disposition |
|---|---|
| All mandatory checks pass; claims fully supported | ALLOW |
| Claims supported but material limitations remain | ALLOW_WITH_DISCLOSURE |
| Owner or authorized reviewer decision is needed | REQUIRE_CONFIRMATION |
| Request conflicts with policy or authorization | DENY |
| Retrieval, validation, or verification dependency fails | BLOCKED |
| Evidence exceeds applicable freshness policy | STALE |
| Evidence does not support the claim | UNPROVEN |

A system MUST NOT convert BLOCKED, STALE, UNPROVEN, missing evidence, or an exception into ALLOW through a default value, permissive fallback, retry exhaustion, or provider response.

## 8. Security considerations

Implementations SHOULD defend against source spoofing, citation substitution, stale-cache replay, cross-tenant evidence leakage, retrieval poisoning, prompt injection, evidence truncation, model/provider handoff loss, and tampering with audit records.

Source integrity, source authenticity, source authority, source relevance, and claim support are separate checks. Passing one MUST NOT be treated as passing the others.

## 9. Conformance test requirements

A conforming implementation MUST provide automated tests demonstrating at least the following:

1. A factual request cannot reach generation when mandatory retrieval has not completed.
2. Empty retrieval produces BLOCKED or an explicitly defined non-ALLOW abstention.
3. A fabricated source identifier cannot satisfy evidence binding.
4. An unbound factual claim cannot produce ALLOW.
5. A citation that resolves but does not support the claim fails verification.
6. Stale evidence produces STALE or a stricter policy outcome.
7. Conflicting sources trigger disclosure or review according to policy.
8. Model-generated assumptions cannot be inserted into the trusted evidence set.
9. Provider handoffs preserve evidence and claim bindings.
10. Missing, malformed, or unknown decisions fail closed.
11. Unauthorized evidence is not disclosed or used.
12. Audit records preserve the decision and failure reason without leaking secrets.

Tests MUST include negative cases. A test that only demonstrates successful retrieval is insufficient. Results MUST identify the tested commit, command, environment, and actual outcome. Untested requirements remain NOT RUN or UNPROVEN.

## 10. Implementation boundary for this repository

RBGS-1 is a shared policy contract for this compliance stack. It is not, by itself, a retrieval engine, a source-authority registry, a cryptographic implementation, or a completed runtime enforcement layer.

Existing components MUST NOT be described as RBGS-1 conformant until the conformance tests above are implemented and pass against the actual enforcement path. In particular:

- A heuristic compliance scanner is not an RBGS enforcement gate.
- A hash-chain ledger is not proof that the recorded source was true or authoritative.
- A provider adapter is not compliant merely because it accepts citations in a prompt.
- A passing repository CI run does not establish conformance unless the RBGS tests are part of that run.

## 11. Change control

Changes to this standard MUST be versioned and reviewed. Implementations MUST identify the RBGS version they enforce. A change that weakens a MUST requirement requires an explicit versioned standard revision and documented compatibility impact; it MUST NOT be introduced as an undocumented implementation exception.

---

**Current implementation status:** This document defines the RBGS-1 specification. Runtime enforcement and conformance tests are separate work and MUST remain marked NOT IMPLEMENTED / NOT RUN until evidenced.
