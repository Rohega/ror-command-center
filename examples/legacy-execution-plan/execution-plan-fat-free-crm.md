# Execution Plan: Fat Free CRM 0.18.0

**Status:** Draft — derived from an unapproved modernization plan
**Source:** Modernization Plan: Fat Free CRM 0.18.0, dated 2026-12-21
**Source status:** Draft — pending approval (gate: "Plan approved before any behavior change")
**Approval:** not accepted

This execution plan is a draft derived from an unapproved modernization plan. It is not an approved backlog.

The source gate has not been passed. Do not place these items on a committed board, and do not start behavior changes from this file.

This file is a sample of `create-execution-plan` output for that draft plan. It is not a plan for RoR Command Center. Fat Free CRM is not in this repository. The sample does not authorize changes to that application.

Relative points in this file: **109**. They are a planning size, not a commitment and not a calendar estimate.

## How to read this file

The sections below and the YAML block at the end are the same plan. Copy the YAML when a tool needs structured fields. Ids, estimates, dependencies, and order are defined in that block. A person maps them with [docs/how-to/legacy-execution-plan.md](../../docs/how-to/legacy-execution-plan.md). This file does not create tracker issues.

Story shape follows `create-user-stories`: one id, a role narrative, acceptance criteria, and a source trace. Stories stay in this file. They are not written as `docs/stories/US-NNN.md`.

## Goals

- Remove known security gaps without changing intended behavior.
- Reach supported Rails and Ruby versions one minor at a time.
- Replace abandoned gems that block upgrades.
- Keep every step reversible.

## Non-Goals

- Rewriting the CRM or changing the sharing model.
- Redesigning the UI or replacing jQuery in the first phases.
- Migrating custom fields to another storage model.

## Deferred

- Replacing CoffeeScript. Strangler step 5 keeps it until later, so this plan has no CoffeeScript story.

## Constraints copied from the source

- Current state: Rails 5.1.6, Ruby 2.4/2.5, PostgreSQL by default, MySQL and SQLite optional, Authlogic, CanCanCan, Paperclip, PaperTrail 6, observers, Capistrano 3 or Docker Passenger.
- Target state named by the source: a supported Rails line (7.x or the current LTS at execution time) on a supported Ruby, known security gaps closed, abandoned gems replaced, behavior preserved.
- Blocking gem versions are confirmed against gem metadata at execution time. This plan does not pin those versions.
- Behavior changes and refactors stay in separate pull requests. Each step reverts by reverting its pull request or by redeploying the previous Capistrano release (`keep_releases`).

## Estimate scale

Allowed values are 1, 2, 3, 5, and 8. A larger slice is split. Inventory scores use Impact × (6 − Effort) and are copied as `source_score` when one inventory row maps to the story. They are not converted into points.

| Points | Use in this plan |
|--------|------------------|
| 1 | One check or config change already covered by characterization |
| 2 | One narrow spec group |
| 3 | One controller or gem seam with specs, still one pull request |
| 5 | Several related seams, or one gem replacement |
| 8 | One Rails bump, or a change with a named split plan |

## Epics

Epic `depends_on` is empty on purpose. Blockers are on the stories, because an epic such as abandoned gems mixes early replacements with Paperclip, which the source marks as later.

| Epic | Outcome | Stories | Points |
|------|---------|---------|--------|
| EPIC-01 Characterization baseline | Current Rails 5.1 behavior is recorded before any change. | US-001, US-002, US-003, US-004, US-005, US-006 | 18 |
| EPIC-02 Authorization on lists, comments, and emails | Unauthorized list, comment, and email changes are denied. Authorized behavior stays as characterized. | US-007, US-008, US-009 | 9 |
| EPIC-03 Strong parameters | Create and update permit an explicit attribute list instead of permit!. | US-010 | 8 |
| EPIC-04 CORS and token URLs | Browser origins are configured, and the single access token is not left in URLs once clients are known. | US-011, US-012 | 8 |
| EPIC-05 Patch gem advisories on Rails 5.1 | nokogiri, rack, loofah, and mimemagic are patched inside Rails 5.1-compatible ranges. | US-013 | 3 |
| EPIC-06 Abandoned gems that block upgrades | therubyracer, chromedriver-helper, and, later, Paperclip are replaced without a Rails bump in the same pull request. | US-014, US-015, US-016 | 16 |
| EPIC-07 Observers become explicit calls | Activity and notification behavior runs from explicit methods, with the same specs. | US-017 | 5 |
| EPIC-08 Lead promotion integrity | A failed lead promotion does not leave partial data. This epic is inferred from the inventory, not from a strangler step. | US-018 | 3 |
| EPIC-09 Rails and Ruby upgrade path | Rails moves one minor at a time from 5.1.6 through 7.0, and Ruby moves 2.5 to 2.7 to 3.x in separate releases. | US-019, US-020, US-021, US-022, US-023, US-024 | 39 |

## Iterations

An iteration is a suggested grouping. A team may schedule it as a sprint, a milestone, or several timeboxes. This plan does not create those timeboxes. Where the scheduling note names more than one timebox, do not put the whole iteration into a single sprint.

| Iteration | Name | Stories | Points | Scheduling |
|-----------|------|---------|--------|------------|
| ITER-01 | Characterization baseline | US-001, US-002, US-003, US-004, US-005, US-006 | 18 | May take more than one timebox. No application behavior changes. |
| ITER-02 | Authorization fixes | US-007, US-008, US-009 | 9 | One pull request per story. US-007, US-008, and US-009 may proceed in parallel after US-002. |
| ITER-03 | Strong parameters | US-010 | 8 | Split US-010 into one pull request per controller inside this iteration. |
| ITER-04 | CORS, token URLs, and patch gems | US-011, US-012, US-013 | 11 | US-011 and US-012 stay blocked until OQ-03 is answered. US-013 can start without them. |
| ITER-05 | ExecJS and browser-driver gems | US-014, US-015 | 8 | The strangler step marks Paperclip as later, so US-016 is not in this iteration. |
| ITER-06 | Observers and lead promotion | US-018, US-017 | 8 | US-018 is inferred and does not block the Rails bumps. US-017 does block US-019. |
| ITER-07 | Rails 5.2 | US-019 | 8 | Own release. Do not combine it with another Rails or Ruby bump. |
| ITER-08 | Rails 6.0 and 6.1 | US-020, US-021 | 13 | Two timeboxes, one Rails bump each: US-020, then US-021. |
| ITER-09 | Rails 7 prerequisites and release | US-016, US-022, US-023, US-024 | 26 | Four timeboxes in order: US-016, US-022, US-023, US-024. US-023 and US-024 stay blocked until OQ-04 is answered. |

## Stories

### US-001 Record the Rails 5.1 suite baseline

**Epic:** EPIC-01 · **Iteration:** ITER-01 · **Estimate:** 3 · **Depends on:** none · **Blocked by:** none
**Source priority:** — · **Source score:** — · **Inferred:** no

As a maintainer, I want the current Rails 5.1 suite results and a coverage baseline recorded per database, so that later changes can be compared with known behavior.

**Acceptance criteria**

- Given the current Rails 5.1.6 application, when the existing suite runs for each supported database, then failures are recorded per database, including MySQL and SQLite runs that CI marks allow_failures.
- Given that run, when coverage is measured, then the baseline figure and the command are recorded before any refactor.

**Source:** Characterization Test Plan; Milestone M1.

**Estimate basis:** Record the current suite per database and a coverage number. No production change.

### US-002 Characterize list, comment, and email requests

**Epic:** EPIC-01 · **Iteration:** ITER-01 · **Estimate:** 5 · **Depends on:** none · **Blocked by:** none
**Source priority:** — · **Source score:** — · **Inferred:** no

As a maintainer, I want request specs for list create and destroy, comment update and destroy, and email destroy, so that authorization fixes can be checked against current behavior.

**Acceptance criteria**

- Given the current application, when request specs run for lists create and destroy, comments update and destroy, and emails destroy, then they document the current responses for anonymous and signed-in callers.
- Given those specs on Rails 5.1, when they run before any authorization change, then they pass against current behavior.

**Source:** Characterization Test Plan; Strangler Fig Sequencing step 1.

**Estimate basis:** Three authorization seams, specs only.

**Split plan:** One spec group per seam if the diff is hard to review.

### US-003 Characterize mass assignment and lead promotion

**Epic:** EPIC-01 · **Iteration:** ITER-01 · **Estimate:** 3 · **Depends on:** none · **Blocked by:** none
**Source priority:** — · **Source score:** — · **Inferred:** no

As a maintainer, I want request specs for entity create and update with extra parameters, and for lead promotion success and partial failure, so that later changes do not silently keep or drop the wrong data.

**Acceptance criteria**

- Given entity create and update requests that include extra parameters such as user_id and access, when the characterization specs run, then the persisted attributes match current behavior.
- Given lead promotion, when specs cover success and a partial failure, then both outcomes match current behavior.

**Source:** Characterization Test Plan.

**Estimate basis:** Extra-parameter persistence and lead promotion, specs only.

### US-004 Characterize login, logout, password reset, and admin access

**Epic:** EPIC-01 · **Iteration:** ITER-01 · **Estimate:** 2 · **Depends on:** none · **Blocked by:** none
**Source priority:** — · **Source score:** — · **Inferred:** no

As a maintainer, I want request specs for login, logout, password reset, and admin access, so that an upgrade does not change who can sign in or reach admin.

**Acceptance criteria**

- Given login, logout, password reset, and admin access, when the request specs run, then they pass against the current Rails 5.1 behavior.

**Source:** Characterization Test Plan.

**Estimate basis:** Four authentication and admin request specs.

### US-005 Golden masters for exports and the activity feed

**Epic:** EPIC-01 · **Iteration:** ITER-01 · **Estimate:** 3 · **Depends on:** none · **Blocked by:** none
**Source priority:** — · **Source score:** — · **Inferred:** no

As a maintainer, I want golden masters for CSV, XLS, and RSS exports and for the dashboard activity feed, so that later refactors can be compared with the current output.

**Acceptance criteria**

- Given CSV, XLS, and RSS exports and the dashboard activity feed, when the golden masters run, then the stored output matches the current application.

**Source:** Characterization Test Plan.

**Estimate basis:** Golden masters for three export formats and the activity feed.

### US-006 Replay the IMAP dropbox with existing mocks

**Epic:** EPIC-01 · **Iteration:** ITER-01 · **Estimate:** 2 · **Depends on:** none · **Blocked by:** none
**Source priority:** — · **Source score:** — · **Inferred:** no

As a maintainer, I want the IMAP dropbox replayed with the existing mail processor mocks, so that mail intake stays comparable across changes.

**Acceptance criteria**

- Given the existing mocks in spec/support/mail_processor_mocks.rb, when the IMAP dropbox is replayed, then the recorded result matches current intake behavior.

**Source:** Characterization Test Plan.

**Estimate basis:** Replay through mocks that already exist.

### US-007 Require a user for list destruction

**Epic:** EPIC-02 · **Iteration:** ITER-02 · **Estimate:** 3 · **Depends on:** US-002 · **Blocked by:** none
**Source priority:** 1 · **Source score:** 20 · **Inferred:** no

As a maintainer, I want list actions to require a signed-in user and a scoped record, so that an anonymous client cannot destroy lists.

**Acceptance criteria**

- Given no signed-in user, when a client calls list destroy, then access is denied and the list remains.
- Given a signed-in user who may destroy that list, when the client calls list destroy, then the result matches the characterization spec from US-002.
- This change is its own pull request and reverts by reverting that pull request.

**Source:** Strangler Fig Sequencing step 1; Inventory: ListsController auth; Milestone M2.

**Estimate basis:** One controller family for lists, plus the specs from US-002. Inventory priority 1 and score 20 are priority signals, not the estimate.

### US-008 Scope comment update and destroy

**Epic:** EPIC-02 · **Iteration:** ITER-02 · **Estimate:** 3 · **Depends on:** US-002 · **Blocked by:** none
**Source priority:** 1 · **Source score:** 20 · **Inferred:** no

As a maintainer, I want comment update and destroy to load only comments the current user may change, so that one user cannot edit or delete another user's comments.

**Acceptance criteria**

- Given a signed-in user who is not allowed to change a comment, when that user updates or deletes it, then the change is denied and the comment stays.
- Given a user who may change that comment, when the same request runs, then the result matches the characterization spec.
- This change is its own pull request.

**Source:** Strangler Fig Sequencing step 1; Inventory: Comments/emails authorization; Milestone M2.

**Estimate basis:** Comment update and destroy. Inventory priority 1 and score 20 are priority signals, not the estimate.

### US-009 Scope email destroy

**Epic:** EPIC-02 · **Iteration:** ITER-02 · **Estimate:** 3 · **Depends on:** US-002 · **Blocked by:** none
**Source priority:** 1 · **Source score:** 20 · **Inferred:** no

As a maintainer, I want email destroy to load only emails in the caller's scope, so that one user cannot delete another user's emails.

**Acceptance criteria**

- Given a signed-in user outside an email's scope, when that user destroys the email, then the delete is denied and the email remains.
- Given a user in scope, when that user destroys the email, then the result matches the characterization spec.
- This change is its own pull request.

**Source:** Strangler Fig Sequencing step 1; Inventory: Comments/emails authorization; Milestone M2.

**Estimate basis:** Email destroy. Inventory priority 1 and score 20 are priority signals, not the estimate.

### US-010 Replace permit! with explicit parameter lists

**Epic:** EPIC-03 · **Iteration:** ITER-03 · **Estimate:** 8 · **Depends on:** US-003 · **Blocked by:** none
**Source priority:** 2 · **Source score:** 16 · **Inferred:** no

As a maintainer, I want each entity create and update to permit an explicit attribute list, so that a request cannot assign user_id, access, or other unprotected attributes.

**Acceptance criteria**

- Given a create or update that sends user_id or access outside the permitted list, when the request is processed, then those attributes are not persisted.
- Given a create or update with the attributes the characterization spec persisted, when the request is processed, then the same attributes are persisted.
- Each controller lands in its own pull request.

**Source:** Strangler Fig Sequencing step 2; Inventory: params.permit!; Milestone M2.

**Estimate basis:** Every permit! call site. Estimate 8 because the work is one pull request per controller. Inventory priority 2 and score 16 are priority signals, not the estimate.

**Split plan:** One pull request per controller that calls permit!. The story is done when application code no longer calls permit!.

### US-011 Restrict CORS origins by configuration

**Epic:** EPIC-04 · **Iteration:** ITER-04 · **Estimate:** 3 · **Depends on:** US-001 · **Blocked by:** OQ-03
**Source priority:** 3 · **Source score:** 15 · **Inferred:** no

As a maintainer, I want cross-origin API access limited to configured origins, so that an arbitrary website cannot call the API under a wildcard CORS policy.

**Acceptance criteria**

- Given an origin that is not configured, when it calls the API, then CORS does not allow the request.
- Given a configured origin, when it calls an endpoint an existing client uses, then the response matches the characterized behavior.
- The story is not done while OQ-03 is open, because strangler step 3 is done only when API clients are verified.
- Revert is a configuration revert.

**Source:** Strangler Fig Sequencing step 3; Inventory: CORS *.

**Estimate basis:** CORS configuration and a client check. Inventory priority 3 and score 15 are priority signals, not the estimate.

### US-012 Remove the single access token from URLs

**Epic:** EPIC-04 · **Iteration:** ITER-04 · **Estimate:** 5 · **Depends on:** US-011 · **Blocked by:** OQ-03
**Source priority:** 3 · **Source score:** 12 · **Inferred:** no

As a maintainer, I want feed and token authentication to stop placing the single access token in URLs, so that the token is not leaked through logs, referrers, or browser history.

**Acceptance criteria**

- Given a feed or other URL that currently carries the single access token, when the replacement is in place, then the token is no longer in the URL.
- Given a client that the answer to OQ-03 says can move, when that client authenticates, then access matches the previous authorized behavior.
- The story stays blocked while OQ-03 is open. The source step says to move feed auth only if clients allow it.

**Source:** Strangler Fig Sequencing step 3; Inventory: Single access token in URLs.

**Estimate basis:** Move token auth off URLs where clients allow it. Inventory priority 3 and score 12 are priority signals, not the estimate.

### US-013 Patch nokogiri, rack, loofah, and mimemagic

**Epic:** EPIC-05 · **Iteration:** ITER-04 · **Estimate:** 3 · **Depends on:** US-001 · **Blocked by:** none
**Source priority:** 2 · **Source score:** 16 · **Inferred:** no

As a maintainer, I want nokogiri, rack, loofah, and mimemagic updated within versions compatible with Rails 5.1, so that known advisories are patched before a framework upgrade.

**Acceptance criteria**

- Given Rails 5.1.6, when nokogiri, rack, loofah, and mimemagic are updated, then the versions stay inside ranges compatible with Rails 5.1.
- Given that Gemfile.lock change, when the suite runs, then it is green against the US-001 baseline.
- Revert is reverting that Gemfile.lock change.

**Source:** Strangler Fig Sequencing step 4; Inventory: nokogiri/rack/loofah/mimemagic; Milestone M3.

**Estimate basis:** Patch-level updates inside Rails 5.1 ranges. The inventory row names four gems; strangler step 4 names nokogiri, rack, and loofah. mimemagic stays in this story because it shares that row. Priority 2 and score 16 are not the estimate.

### US-014 Replace therubyracer and libv8

**Epic:** EPIC-06 · **Iteration:** ITER-05 · **Estimate:** 5 · **Depends on:** US-001 · **Blocked by:** none
**Source priority:** 5 · **Source score:** 6 · **Inferred:** no

As a maintainer, I want ExecJS to run on Node or without therubyracer and libv8, so that a supported Ruby is not blocked by those native gems.

**Acceptance criteria**

- Given the ExecJS calls the suite exercises, when therubyracer and libv8 are removed, then the runtime is Node or no ExecJS runtime and the suite is green.
- The pull request does not bump Rails or Ruby.

**Source:** Strangler Fig Sequencing step 5; Rails Upgrade Path: Ruby 2.5 to 2.7; Inventory: Abandoned gems.

**Estimate basis:** Replace therubyracer and libv8. The abandoned-gems inventory row is priority 5 and score 6. That score is not the estimate.

### US-015 Replace chromedriver-helper with webdrivers

**Epic:** EPIC-06 · **Iteration:** ITER-05 · **Estimate:** 3 · **Depends on:** US-001 · **Blocked by:** none
**Source priority:** 5 · **Source score:** 6 · **Inferred:** no

As a maintainer, I want the test suite to use webdrivers instead of chromedriver-helper, so that browser-driver installation is not stuck on an abandoned gem.

**Acceptance criteria**

- Given the suite's browser-driver setup, when chromedriver-helper is replaced by webdrivers, then the suite still runs.
- The pull request does not bump Rails.

**Source:** Strangler Fig Sequencing step 5; Inventory: Abandoned gems.

**Estimate basis:** Replace one abandoned test gem. Same abandoned-gems inventory row as US-014.

### US-016 Replace Paperclip with Active Storage

**Epic:** EPIC-06 · **Iteration:** ITER-09 · **Estimate:** 8 · **Depends on:** US-001 · **Blocked by:** none
**Source priority:** 5 · **Source score:** 6 · **Inferred:** no

As a maintainer, I want avatar upload and display to go through an adapter and then Active Storage, so that Paperclip can be removed before Rails 7.

**Acceptance criteria**

- Given current avatar upload and display, when the characterization specs from the first pull request run, then they pass before the storage change.
- Given the adapter, when upload and display run, then behavior matches those specs.
- Given Active Storage behind the adapter, when upload and display run, then the same specs pass and Paperclip is no longer required.
- The data change is reversible. Custom field columns are not dropped.

**Source:** Strangler Fig Sequencing step 5; Rails Upgrade Path: 6.1 to 7.0; Milestone M6.

**Estimate basis:** Adapter plus a storage move, in three pull requests, with data. The strangler step marks Paperclip as later. Same abandoned-gems inventory row.

**Split plan:** Three pull requests: characterization specs for avatar upload and display, an adapter around current avatar access, then Active Storage behind that adapter. Do not combine them with a Rails bump.

### US-017 Call observer behavior explicitly

**Epic:** EPIC-07 · **Iteration:** ITER-06 · **Estimate:** 5 · **Depends on:** US-005 · **Blocked by:** none
**Source priority:** — · **Source score:** — · **Inferred:** no

As a maintainer, I want observer behavior for activity and notifications to run from explicit methods, so that a Rails upgrade is not blocked by rails-observers and current behavior stays covered.

**Acceptance criteria**

- Given current observer behavior for activity and notifications, when characterization specs run, then they pass before the move. Activity output also matches the US-005 golden master.
- Given the same logic called from explicit methods, when those specs run, then the results are unchanged.
- rails-observers is no longer required for that behavior, or a version compatible with Rails 5.2 is recorded from gem metadata at execution time.

**Source:** Strangler Fig Sequencing step 6; Rails Upgrade Path: 5.1.6 to 5.2.

**Estimate basis:** Move observer behavior behind explicit calls and keep activity and notification results unchanged. The 5.1 to 5.2 row names rails-observers as a blocking gem.

### US-018 Make lead promotion atomic

**Epic:** EPIC-08 · **Iteration:** ITER-06 · **Estimate:** 3 · **Depends on:** US-003 · **Blocked by:** none
**Source priority:** 3 · **Source score:** 12 · **Inferred:** yes

As a maintainer, I want lead promotion to commit in one transaction, so that a failure does not leave a lead partially promoted.

**Acceptance criteria**

- Given a lead promotion that fails part way, when the action runs, then no partial promotion is left stored.
- Given a successful promotion, when the action runs, then the result matches the characterization spec from US-003.
- Drop this story if the approved modernization plan chooses to keep the current partial-failure behavior.

**Source:** Inventory: Lead promotion transaction; Characterization Test Plan.

**Estimate basis:** One transaction around an existing flow. Inventory priority 3 and score 12 are priority signals, not the estimate. Inferred: the strangler table does not assign a step. Yes.

### US-019 Upgrade Rails 5.1.6 to 5.2

**Epic:** EPIC-09 · **Iteration:** ITER-07 · **Estimate:** 8 · **Depends on:** US-001, US-002, US-003, US-004, US-005, US-006, US-007, US-008, US-009, US-010, US-011, US-012, US-013, US-014, US-015, US-017 · **Blocked by:** none
**Source priority:** 4 · **Source score:** 10 · **Inferred:** no

As a maintainer, I want the application on Rails 5.2 with 5.2 deprecations cleared first, so that the suite is green on the next minor and the previous release can be redeployed.

**Acceptance criteria**

- Given Rails 5.1, when the suite runs with 5.2 deprecations treated as errors, then those deprecations are fixed before the version bump.
- Given Rails 5.2, when the suite runs and staging is checked, then milestone M4 is met.
- Versions of rails-observers, paper_trail 6, and ransack 1.x are confirmed against gem metadata at execution time.
- Rollback is redeploying the previous Capistrano release.

**Source:** Rails Upgrade Path: 5.1.6 to 5.2; Milestone M4; Strangler Fig Sequencing step 7.

**Estimate basis:** One Rails minor, deprecations first, then the suite and a staging check. Milestone M4. Inventory priority 4 and score 10 belong to the Rails 5.1 row, not to this estimate.

### US-020 Upgrade Rails 5.2 to 6.0 with Zeitwerk

**Epic:** EPIC-09 · **Iteration:** ITER-08 · **Estimate:** 8 · **Depends on:** US-019 · **Blocked by:** none
**Source priority:** 4 · **Source score:** 10 · **Inferred:** no

As a maintainer, I want the application on Rails 6.0 with Zeitwerk-compatible constant loading, so that models in subdirectories boot and the suite stays green.

**Acceptance criteria**

- Given Rails 6.0, when the application boots, then Zeitwerk loads models in subdirectories without relying on the autoload_paths behavior the upgrade row calls out.
- Given that bump, when the suite runs, then it is green and custom fields still match the characterized behavior.
- Paperclip, CoffeeScript, and the Sass pipeline stay as they are in this story. The upgrade row names them as blockers to confirm, not as work to finish here.
- Rollback is the previous release.

**Source:** Rails Upgrade Path: 5.2 to 6.0; Milestone M5.

**Estimate basis:** One Rails minor plus Zeitwerk loading. Milestone M5.

### US-021 Upgrade Rails 6.0 to 6.1

**Epic:** EPIC-09 · **Iteration:** ITER-08 · **Estimate:** 5 · **Depends on:** US-020 · **Blocked by:** none
**Source priority:** 4 · **Source score:** 10 · **Inferred:** no

As a maintainer, I want the application on Rails 6.1 with its framework defaults adopted deliberately, so that the suite and a staging check pass before the next major.

**Acceptance criteria**

- Given Rails 6.1, when the suite runs and staging is checked, then the 6.1 part of milestone M5 is met.
- Framework defaults for 6.1 land in separate commits.
- Rollback is the previous release.

**Source:** Rails Upgrade Path: 6.0 to 6.1; Milestone M5.

**Estimate basis:** One Rails minor and a staging check. The upgrade row says the blockers are the same as 6.0. Milestone M5.

**Split plan:** Adopt Rails 6.1 framework defaults in separate commits. This story is still one release.

### US-022 Upgrade Ruby 2.5 to 2.7

**Epic:** EPIC-09 · **Iteration:** ITER-09 · **Estimate:** 5 · **Depends on:** US-014 · **Blocked by:** none
**Source priority:** 3 · **Source score:** 12 · **Inferred:** no

As a maintainer, I want the application running on Ruby 2.7, so that native gems and keyword arguments are verified before Rails 7, which requires Ruby 2.7 or newer.

**Acceptance criteria**

- Given Ruby 2.7 on the Rails version already released, when the suite runs, then it is green, including keyword-argument changes.
- therubyracer and libv8 are already gone. This story does not bump Rails.
- Rollback is the previous release.

**Source:** Rails Upgrade Path: Ruby 2.5 to 2.7; Inventory: Ruby 2.4/2.5.

**Estimate basis:** One Ruby upgrade. Inventory priority 3 and score 12 belong to the Ruby row, not to this estimate. Rails 6.1 does not require Ruby 2.7, so US-021 is not a blocker. execution_order still places this story after US-021 so the Ruby bump is not in the same release as a Rails bump.

### US-023 Upgrade Rails 6.1 to 7.0

**Epic:** EPIC-09 · **Iteration:** ITER-09 · **Estimate:** 8 · **Depends on:** US-016, US-021, US-022 · **Blocked by:** OQ-04
**Source priority:** 4 · **Source score:** 10 · **Inferred:** no

As a maintainer, I want the application on Rails 7.0 with load_defaults flags enabled one at a time, so that the major upgrade is one release and staging uses production-like data.

**Acceptance criteria**

- Given Ruby 2.7, Paperclip already replaced, and Rails 6.1 green, when the application moves to Rails 7.0, then each load_defaults 7.0 flag is enabled on its own commit.
- Given that release, when the suite runs and staging uses production-like data, then the checks pass.
- Sprockets and the other blockers named on the 6.1 to 7.0 row are confirmed against gem metadata at execution time.
- If OQ-04 names a target other than Rails 7.x, revise this story before starting it.
- Rollback is the previous release. The release adds no irreversible migration.

**Source:** Rails Upgrade Path: 6.1 to 7.0; Milestone M6.

**Estimate basis:** One Rails major. Flags are separate commits inside the release. Milestone M6. Blocked until OQ-04 confirms the target.

**Split plan:** Enable config.load_defaults 7.0 one flag at a time, each in its own commit, inside this release.

### US-024 Upgrade Ruby 2.7 to 3.x

**Epic:** EPIC-09 · **Iteration:** ITER-09 · **Estimate:** 5 · **Depends on:** US-022, US-023 · **Blocked by:** OQ-04
**Source priority:** 3 · **Source score:** 12 · **Inferred:** no

As a maintainer, I want the application on Ruby 3.x after Rails 7.0 is green on Ruby 2.7, so that the milestone target is reached without mixing the Ruby jump and the Rails jump.

**Acceptance criteria**

- Given Rails 7.0 green on Ruby 2.7, when the application moves to Ruby 3.x, then the suite is green.
- This story does not share a release with US-023.
- If OQ-04 names a different final Ruby, revise this story before starting it.
- Rollback is the previous release.

**Source:** Rails Upgrade Path: Ruby 2.7 to 3.x; Milestone M6; Inventory: Ruby 2.4/2.5.

**Estimate basis:** One Ruby upgrade after US-023 is green. Same Ruby inventory row as US-022. Blocked until OQ-04 confirms the target.

## Execution order

This is the suggested order for one person. It is not a start date. Skip a story that is still blocked and continue with the next story that is not blocked. Parallel work is noted on ITER-02 only.

1. US-001 Record the Rails 5.1 suite baseline.
2. US-002 Characterize list, comment, and email requests.
3. US-003 Characterize mass assignment and lead promotion.
4. US-004 Characterize login, logout, password reset, and admin access.
5. US-005 Golden masters for exports and the activity feed.
6. US-006 Replay the IMAP dropbox with existing mocks.
7. US-007 Require a user for list destruction.
8. US-008 Scope comment update and destroy.
9. US-009 Scope email destroy.
10. US-010 Replace permit! with explicit parameter lists.
11. US-011 Restrict CORS origins by configuration. Blocked by OQ-03.
12. US-012 Remove the single access token from URLs. Blocked by OQ-03.
13. US-013 Patch nokogiri, rack, loofah, and mimemagic.
14. US-014 Replace therubyracer and libv8.
15. US-015 Replace chromedriver-helper with webdrivers.
16. US-018 Make lead promotion atomic. Inferred.
17. US-017 Call observer behavior explicitly.
18. US-019 Upgrade Rails 5.1.6 to 5.2.
19. US-020 Upgrade Rails 5.2 to 6.0 with Zeitwerk.
20. US-021 Upgrade Rails 6.0 to 6.1.
21. US-016 Replace Paperclip with Active Storage.
22. US-022 Upgrade Ruby 2.5 to 2.7.
23. US-023 Upgrade Rails 6.1 to 7.0. Blocked by OQ-04.
24. US-024 Upgrade Ruby 2.7 to 3.x. Blocked by OQ-04.

US-018 sits before US-017 in this order because both are data-safety work in ITER-06. Only US-017 blocks US-019. US-016 sits after US-021 because the source marks Paperclip as later and Rails 7 is the step that cannot proceed without it.

## Open questions

Copied from the source. This plan does not answer them.

| Id | Question | Blocks | Note |
|----|----------|--------|------|
| OQ-01 | Which database is used in production, PostgreSQL or MySQL? | — | Blocks a claim that one rollback procedure covers production. Upgrade stories still require a per-database check. SQLite remains a development and CI target in the source plan. |
| OQ-02 | Which plugins are installed? | — | Plugins may add blockers to the Rails bumps. Revisit US-019 before starting it when the list is known. |
| OQ-03 | Are JSON, XML, or feed clients external (CORS and tokens)? | US-011, US-012 | Strangler step 3 is done when API clients are verified, and feed auth moves only if clients allow it. |
| OQ-04 | What is the target Rails version, and is there a timeline? | US-023, US-024 | The source target is Rails 7.x or the current LTS at execution time. If the answer names a different target, revise US-023 and US-024 before starting them. |

## Rollback

- Each story is its own deployable release. Revert the pull request, or redeploy the previous Capistrano release (`keep_releases`).
- Avoid irreversible migrations. The application never drops custom field columns.
- The source supports PostgreSQL and MySQL, and SQLite in non-production runs. OQ-01 must be answered before anyone writes a single production rollback procedure. Until then, check rollback on each database the story touches.
- Upgrade stories confirm blocking gem versions at execution time. A version named only as a family (paper_trail 6, ransack 1.x) is not a pin.

## Copying this into a tracker

Do this by hand, after a person accepts the plan. While the status is draft, put every item in a holding area and label it draft. Do not start US-007 or any later behavior change until the modernization plan is approved and this execution plan is accepted.

| Plan field | What to create |
|------------|----------------|
| Epic id | One parent item. Keep `EPIC-NN` in the title. |
| Story id | One child item titled `US-NNN: …`. Body: narrative, acceptance criteria, source. |
| `estimate` | The tracker's numeric estimate. If it has no points field, keep the number in the description. Do not convert points to hours. |
| `depends_on` | A blocking link from the predecessor to this story. |
| `execution_order` | Backlog rank, after the blocking links. |
| Iteration id | One timebox, milestone, or section. Honor the scheduling note when it asks for several timeboxes. |
| Open question | An open item that blocks the stories in its Blocks column. |
| Draft status | A draft label. Leave the items off any committed board. |

Names used by Jira, Pivotal Tracker, Asana, and other tools are in the how-to linked above. Nothing in this file selects one of those tools.

## Structured plan

```yaml
schema_version: 1
kind: execution_plan
title: "Execution plan for Fat Free CRM 0.18.0"
status: draft
approval: not_approved
draft_notice: "This execution plan is a draft derived from an unapproved modernization plan. It is not an approved backlog."
source:
  title: "Modernization Plan: Fat Free CRM 0.18.0"
  status_text: "Draft — pending approval (gate: Plan approved before any behavior change)"
  approved: false
  date: "2026-12-21"
estimate_total: 109
estimate_scale:
  unit: relative_point
  allowed: [1, 2, 3, 5, 8]
  commitment: false
  note: "Relative planning size for one reviewable change. Not a calendar duration and not a vendor story point."
iterations:
  - id: ITER-01
    order: 1
    name: "Characterization baseline"
    story_ids: [US-001, US-002, US-003, US-004, US-005, US-006]
    estimate_total: 18
    scheduling: "May take more than one timebox. No application behavior changes."
  - id: ITER-02
    order: 2
    name: "Authorization fixes"
    story_ids: [US-007, US-008, US-009]
    estimate_total: 9
    scheduling: "One pull request per story. US-007, US-008, and US-009 may proceed in parallel after US-002."
  - id: ITER-03
    order: 3
    name: "Strong parameters"
    story_ids: [US-010]
    estimate_total: 8
    scheduling: "Split US-010 into one pull request per controller inside this iteration."
  - id: ITER-04
    order: 4
    name: "CORS, token URLs, and patch gems"
    story_ids: [US-011, US-012, US-013]
    estimate_total: 11
    scheduling: "US-011 and US-012 stay blocked until OQ-03 is answered. US-013 can start without them."
  - id: ITER-05
    order: 5
    name: "ExecJS and browser-driver gems"
    story_ids: [US-014, US-015]
    estimate_total: 8
    scheduling: "The strangler step marks Paperclip as later, so US-016 is not in this iteration."
  - id: ITER-06
    order: 6
    name: "Observers and lead promotion"
    story_ids: [US-018, US-017]
    estimate_total: 8
    scheduling: "US-018 is inferred and does not block the Rails bumps. US-017 does block US-019."
  - id: ITER-07
    order: 7
    name: "Rails 5.2"
    story_ids: [US-019]
    estimate_total: 8
    scheduling: "Own release. Do not combine it with another Rails or Ruby bump."
  - id: ITER-08
    order: 8
    name: "Rails 6.0 and 6.1"
    story_ids: [US-020, US-021]
    estimate_total: 13
    scheduling: "Two timeboxes, one Rails bump each: US-020, then US-021."
  - id: ITER-09
    order: 9
    name: "Rails 7 prerequisites and release"
    story_ids: [US-016, US-022, US-023, US-024]
    estimate_total: 26
    scheduling: "Four timeboxes in order: US-016, US-022, US-023, US-024. US-023 and US-024 stay blocked until OQ-04 is answered."
epics:
  - id: EPIC-01
    title: "Characterization baseline"
    outcome: "Current Rails 5.1 behavior is recorded before any change."
    depends_on: []
    story_ids: [US-001, US-002, US-003, US-004, US-005, US-006]
    estimate_total: 18
    source_refs:
      - "Milestone M1"
      - "Characterization Test Plan"
  - id: EPIC-02
    title: "Authorization on lists, comments, and emails"
    outcome: "Unauthorized list, comment, and email changes are denied. Authorized behavior stays as characterized."
    depends_on: []
    story_ids: [US-007, US-008, US-009]
    estimate_total: 9
    source_refs:
      - "Strangler Fig Sequencing step 1"
      - "Milestone M2"
      - "Inventory: ListsController, comments/emails"
  - id: EPIC-03
    title: "Strong parameters"
    outcome: "Create and update permit an explicit attribute list instead of permit!."
    depends_on: []
    story_ids: [US-010]
    estimate_total: 8
    source_refs:
      - "Strangler Fig Sequencing step 2"
      - "Inventory: params.permit!"
  - id: EPIC-04
    title: "CORS and token URLs"
    outcome: "Browser origins are configured, and the single access token is not left in URLs once clients are known."
    depends_on: []
    story_ids: [US-011, US-012]
    estimate_total: 8
    source_refs:
      - "Strangler Fig Sequencing step 3"
      - "Inventory: CORS and single access token"
  - id: EPIC-05
    title: "Patch gem advisories on Rails 5.1"
    outcome: "nokogiri, rack, loofah, and mimemagic are patched inside Rails 5.1-compatible ranges."
    depends_on: []
    story_ids: [US-013]
    estimate_total: 3
    source_refs:
      - "Strangler Fig Sequencing step 4"
      - "Milestone M3"
      - "Inventory: nokogiri/rack/loofah/mimemagic"
  - id: EPIC-06
    title: "Abandoned gems that block upgrades"
    outcome: "therubyracer, chromedriver-helper, and, later, Paperclip are replaced without a Rails bump in the same pull request."
    depends_on: []
    story_ids: [US-014, US-015, US-016]
    estimate_total: 16
    source_refs:
      - "Strangler Fig Sequencing step 5"
      - "Inventory: abandoned gems"
  - id: EPIC-07
    title: "Observers become explicit calls"
    outcome: "Activity and notification behavior runs from explicit methods, with the same specs."
    depends_on: []
    story_ids: [US-017]
    estimate_total: 5
    source_refs:
      - "Strangler Fig Sequencing step 6"
      - "Rails upgrade path 5.1 to 5.2"
  - id: EPIC-08
    title: "Lead promotion integrity"
    outcome: "A failed lead promotion does not leave partial data. This epic is inferred from the inventory, not from a strangler step."
    depends_on: []
    story_ids: [US-018]
    estimate_total: 3
    source_refs:
      - "Inventory: Lead promotion transaction"
  - id: EPIC-09
    title: "Rails and Ruby upgrade path"
    outcome: "Rails moves one minor at a time from 5.1.6 through 7.0, and Ruby moves 2.5 to 2.7 to 3.x in separate releases."
    depends_on: []
    story_ids: [US-019, US-020, US-021, US-022, US-023, US-024]
    estimate_total: 39
    source_refs:
      - "Strangler Fig Sequencing step 7"
      - "Rails Upgrade Path"
      - "Milestones M4, M5, and M6"
stories:
  - id: US-001
    epic_id: EPIC-01
    iteration_id: ITER-01
    title: "Record the Rails 5.1 suite baseline"
    narrative: "As a maintainer, I want the current Rails 5.1 suite results and a coverage baseline recorded per database, so that later changes can be compared with known behavior."
    estimate: 3
    estimate_basis: "Record the current suite per database and a coverage number. No production change."
    source_priority: null
    source_score: null
    depends_on: []
    blocked_by_questions: []
    inferred: false
    split_plan: ""
    acceptance_criteria:
      - "Given the current Rails 5.1.6 application, when the existing suite runs for each supported database, then failures are recorded per database, including MySQL and SQLite runs that CI marks allow_failures."
      - "Given that run, when coverage is measured, then the baseline figure and the command are recorded before any refactor."
    source_refs:
      - "Characterization Test Plan"
      - "Milestone M1"
  - id: US-002
    epic_id: EPIC-01
    iteration_id: ITER-01
    title: "Characterize list, comment, and email requests"
    narrative: "As a maintainer, I want request specs for list create and destroy, comment update and destroy, and email destroy, so that authorization fixes can be checked against current behavior."
    estimate: 5
    estimate_basis: "Three authorization seams, specs only."
    source_priority: null
    source_score: null
    depends_on: []
    blocked_by_questions: []
    inferred: false
    split_plan: "One spec group per seam if the diff is hard to review."
    acceptance_criteria:
      - "Given the current application, when request specs run for lists create and destroy, comments update and destroy, and emails destroy, then they document the current responses for anonymous and signed-in callers."
      - "Given those specs on Rails 5.1, when they run before any authorization change, then they pass against current behavior."
    source_refs:
      - "Characterization Test Plan"
      - "Strangler Fig Sequencing step 1"
  - id: US-003
    epic_id: EPIC-01
    iteration_id: ITER-01
    title: "Characterize mass assignment and lead promotion"
    narrative: "As a maintainer, I want request specs for entity create and update with extra parameters, and for lead promotion success and partial failure, so that later changes do not silently keep or drop the wrong data."
    estimate: 3
    estimate_basis: "Extra-parameter persistence and lead promotion, specs only."
    source_priority: null
    source_score: null
    depends_on: []
    blocked_by_questions: []
    inferred: false
    split_plan: ""
    acceptance_criteria:
      - "Given entity create and update requests that include extra parameters such as user_id and access, when the characterization specs run, then the persisted attributes match current behavior."
      - "Given lead promotion, when specs cover success and a partial failure, then both outcomes match current behavior."
    source_refs:
      - "Characterization Test Plan"
  - id: US-004
    epic_id: EPIC-01
    iteration_id: ITER-01
    title: "Characterize login, logout, password reset, and admin access"
    narrative: "As a maintainer, I want request specs for login, logout, password reset, and admin access, so that an upgrade does not change who can sign in or reach admin."
    estimate: 2
    estimate_basis: "Four authentication and admin request specs."
    source_priority: null
    source_score: null
    depends_on: []
    blocked_by_questions: []
    inferred: false
    split_plan: ""
    acceptance_criteria:
      - "Given login, logout, password reset, and admin access, when the request specs run, then they pass against the current Rails 5.1 behavior."
    source_refs:
      - "Characterization Test Plan"
  - id: US-005
    epic_id: EPIC-01
    iteration_id: ITER-01
    title: "Golden masters for exports and the activity feed"
    narrative: "As a maintainer, I want golden masters for CSV, XLS, and RSS exports and for the dashboard activity feed, so that later refactors can be compared with the current output."
    estimate: 3
    estimate_basis: "Golden masters for three export formats and the activity feed."
    source_priority: null
    source_score: null
    depends_on: []
    blocked_by_questions: []
    inferred: false
    split_plan: ""
    acceptance_criteria:
      - "Given CSV, XLS, and RSS exports and the dashboard activity feed, when the golden masters run, then the stored output matches the current application."
    source_refs:
      - "Characterization Test Plan"
  - id: US-006
    epic_id: EPIC-01
    iteration_id: ITER-01
    title: "Replay the IMAP dropbox with existing mocks"
    narrative: "As a maintainer, I want the IMAP dropbox replayed with the existing mail processor mocks, so that mail intake stays comparable across changes."
    estimate: 2
    estimate_basis: "Replay through mocks that already exist."
    source_priority: null
    source_score: null
    depends_on: []
    blocked_by_questions: []
    inferred: false
    split_plan: ""
    acceptance_criteria:
      - "Given the existing mocks in spec/support/mail_processor_mocks.rb, when the IMAP dropbox is replayed, then the recorded result matches current intake behavior."
    source_refs:
      - "Characterization Test Plan"
  - id: US-007
    epic_id: EPIC-02
    iteration_id: ITER-02
    title: "Require a user for list destruction"
    narrative: "As a maintainer, I want list actions to require a signed-in user and a scoped record, so that an anonymous client cannot destroy lists."
    estimate: 3
    estimate_basis: "One controller family for lists, plus the specs from US-002. Inventory priority 1 and score 20 are priority signals, not the estimate."
    source_priority: 1
    source_score: 20
    depends_on: [US-002]
    blocked_by_questions: []
    inferred: false
    split_plan: ""
    acceptance_criteria:
      - "Given no signed-in user, when a client calls list destroy, then access is denied and the list remains."
      - "Given a signed-in user who may destroy that list, when the client calls list destroy, then the result matches the characterization spec from US-002."
      - "This change is its own pull request and reverts by reverting that pull request."
    source_refs:
      - "Strangler Fig Sequencing step 1"
      - "Inventory: ListsController auth"
      - "Milestone M2"
  - id: US-008
    epic_id: EPIC-02
    iteration_id: ITER-02
    title: "Scope comment update and destroy"
    narrative: "As a maintainer, I want comment update and destroy to load only comments the current user may change, so that one user cannot edit or delete another user's comments."
    estimate: 3
    estimate_basis: "Comment update and destroy. Inventory priority 1 and score 20 are priority signals, not the estimate."
    source_priority: 1
    source_score: 20
    depends_on: [US-002]
    blocked_by_questions: []
    inferred: false
    split_plan: ""
    acceptance_criteria:
      - "Given a signed-in user who is not allowed to change a comment, when that user updates or deletes it, then the change is denied and the comment stays."
      - "Given a user who may change that comment, when the same request runs, then the result matches the characterization spec."
      - "This change is its own pull request."
    source_refs:
      - "Strangler Fig Sequencing step 1"
      - "Inventory: Comments/emails authorization"
      - "Milestone M2"
  - id: US-009
    epic_id: EPIC-02
    iteration_id: ITER-02
    title: "Scope email destroy"
    narrative: "As a maintainer, I want email destroy to load only emails in the caller's scope, so that one user cannot delete another user's emails."
    estimate: 3
    estimate_basis: "Email destroy. Inventory priority 1 and score 20 are priority signals, not the estimate."
    source_priority: 1
    source_score: 20
    depends_on: [US-002]
    blocked_by_questions: []
    inferred: false
    split_plan: ""
    acceptance_criteria:
      - "Given a signed-in user outside an email's scope, when that user destroys the email, then the delete is denied and the email remains."
      - "Given a user in scope, when that user destroys the email, then the result matches the characterization spec."
      - "This change is its own pull request."
    source_refs:
      - "Strangler Fig Sequencing step 1"
      - "Inventory: Comments/emails authorization"
      - "Milestone M2"
  - id: US-010
    epic_id: EPIC-03
    iteration_id: ITER-03
    title: "Replace permit! with explicit parameter lists"
    narrative: "As a maintainer, I want each entity create and update to permit an explicit attribute list, so that a request cannot assign user_id, access, or other unprotected attributes."
    estimate: 8
    estimate_basis: "Every permit! call site. Estimate 8 because the work is one pull request per controller. Inventory priority 2 and score 16 are priority signals, not the estimate."
    source_priority: 2
    source_score: 16
    depends_on: [US-003]
    blocked_by_questions: []
    inferred: false
    split_plan: "One pull request per controller that calls permit!. The story is done when application code no longer calls permit!."
    acceptance_criteria:
      - "Given a create or update that sends user_id or access outside the permitted list, when the request is processed, then those attributes are not persisted."
      - "Given a create or update with the attributes the characterization spec persisted, when the request is processed, then the same attributes are persisted."
      - "Each controller lands in its own pull request."
    source_refs:
      - "Strangler Fig Sequencing step 2"
      - "Inventory: params.permit!"
      - "Milestone M2"
  - id: US-011
    epic_id: EPIC-04
    iteration_id: ITER-04
    title: "Restrict CORS origins by configuration"
    narrative: "As a maintainer, I want cross-origin API access limited to configured origins, so that an arbitrary website cannot call the API under a wildcard CORS policy."
    estimate: 3
    estimate_basis: "CORS configuration and a client check. Inventory priority 3 and score 15 are priority signals, not the estimate."
    source_priority: 3
    source_score: 15
    depends_on: [US-001]
    blocked_by_questions: [OQ-03]
    inferred: false
    split_plan: ""
    acceptance_criteria:
      - "Given an origin that is not configured, when it calls the API, then CORS does not allow the request."
      - "Given a configured origin, when it calls an endpoint an existing client uses, then the response matches the characterized behavior."
      - "The story is not done while OQ-03 is open, because strangler step 3 is done only when API clients are verified."
      - "Revert is a configuration revert."
    source_refs:
      - "Strangler Fig Sequencing step 3"
      - "Inventory: CORS *"
  - id: US-012
    epic_id: EPIC-04
    iteration_id: ITER-04
    title: "Remove the single access token from URLs"
    narrative: "As a maintainer, I want feed and token authentication to stop placing the single access token in URLs, so that the token is not leaked through logs, referrers, or browser history."
    estimate: 5
    estimate_basis: "Move token auth off URLs where clients allow it. Inventory priority 3 and score 12 are priority signals, not the estimate."
    source_priority: 3
    source_score: 12
    depends_on: [US-011]
    blocked_by_questions: [OQ-03]
    inferred: false
    split_plan: ""
    acceptance_criteria:
      - "Given a feed or other URL that currently carries the single access token, when the replacement is in place, then the token is no longer in the URL."
      - "Given a client that the answer to OQ-03 says can move, when that client authenticates, then access matches the previous authorized behavior."
      - "The story stays blocked while OQ-03 is open. The source step says to move feed auth only if clients allow it."
    source_refs:
      - "Strangler Fig Sequencing step 3"
      - "Inventory: Single access token in URLs"
  - id: US-013
    epic_id: EPIC-05
    iteration_id: ITER-04
    title: "Patch nokogiri, rack, loofah, and mimemagic"
    narrative: "As a maintainer, I want nokogiri, rack, loofah, and mimemagic updated within versions compatible with Rails 5.1, so that known advisories are patched before a framework upgrade."
    estimate: 3
    estimate_basis: "Patch-level updates inside Rails 5.1 ranges. The inventory row names four gems; strangler step 4 names nokogiri, rack, and loofah. mimemagic stays in this story because it shares that row. Priority 2 and score 16 are not the estimate."
    source_priority: 2
    source_score: 16
    depends_on: [US-001]
    blocked_by_questions: []
    inferred: false
    split_plan: ""
    acceptance_criteria:
      - "Given Rails 5.1.6, when nokogiri, rack, loofah, and mimemagic are updated, then the versions stay inside ranges compatible with Rails 5.1."
      - "Given that Gemfile.lock change, when the suite runs, then it is green against the US-001 baseline."
      - "Revert is reverting that Gemfile.lock change."
    source_refs:
      - "Strangler Fig Sequencing step 4"
      - "Inventory: nokogiri/rack/loofah/mimemagic"
      - "Milestone M3"
  - id: US-014
    epic_id: EPIC-06
    iteration_id: ITER-05
    title: "Replace therubyracer and libv8"
    narrative: "As a maintainer, I want ExecJS to run on Node or without therubyracer and libv8, so that a supported Ruby is not blocked by those native gems."
    estimate: 5
    estimate_basis: "Replace therubyracer and libv8. The abandoned-gems inventory row is priority 5 and score 6. That score is not the estimate."
    source_priority: 5
    source_score: 6
    depends_on: [US-001]
    blocked_by_questions: []
    inferred: false
    split_plan: ""
    acceptance_criteria:
      - "Given the ExecJS calls the suite exercises, when therubyracer and libv8 are removed, then the runtime is Node or no ExecJS runtime and the suite is green."
      - "The pull request does not bump Rails or Ruby."
    source_refs:
      - "Strangler Fig Sequencing step 5"
      - "Rails Upgrade Path: Ruby 2.5 to 2.7"
      - "Inventory: Abandoned gems"
  - id: US-015
    epic_id: EPIC-06
    iteration_id: ITER-05
    title: "Replace chromedriver-helper with webdrivers"
    narrative: "As a maintainer, I want the test suite to use webdrivers instead of chromedriver-helper, so that browser-driver installation is not stuck on an abandoned gem."
    estimate: 3
    estimate_basis: "Replace one abandoned test gem. Same abandoned-gems inventory row as US-014."
    source_priority: 5
    source_score: 6
    depends_on: [US-001]
    blocked_by_questions: []
    inferred: false
    split_plan: ""
    acceptance_criteria:
      - "Given the suite's browser-driver setup, when chromedriver-helper is replaced by webdrivers, then the suite still runs."
      - "The pull request does not bump Rails."
    source_refs:
      - "Strangler Fig Sequencing step 5"
      - "Inventory: Abandoned gems"
  - id: US-016
    epic_id: EPIC-06
    iteration_id: ITER-09
    title: "Replace Paperclip with Active Storage"
    narrative: "As a maintainer, I want avatar upload and display to go through an adapter and then Active Storage, so that Paperclip can be removed before Rails 7."
    estimate: 8
    estimate_basis: "Adapter plus a storage move, in three pull requests, with data. The strangler step marks Paperclip as later. Same abandoned-gems inventory row."
    source_priority: 5
    source_score: 6
    depends_on: [US-001]
    blocked_by_questions: []
    inferred: false
    split_plan: "Three pull requests: characterization specs for avatar upload and display, an adapter around current avatar access, then Active Storage behind that adapter. Do not combine them with a Rails bump."
    acceptance_criteria:
      - "Given current avatar upload and display, when the characterization specs from the first pull request run, then they pass before the storage change."
      - "Given the adapter, when upload and display run, then behavior matches those specs."
      - "Given Active Storage behind the adapter, when upload and display run, then the same specs pass and Paperclip is no longer required."
      - "The data change is reversible. Custom field columns are not dropped."
    source_refs:
      - "Strangler Fig Sequencing step 5"
      - "Rails Upgrade Path: 6.1 to 7.0"
      - "Milestone M6"
  - id: US-017
    epic_id: EPIC-07
    iteration_id: ITER-06
    title: "Call observer behavior explicitly"
    narrative: "As a maintainer, I want observer behavior for activity and notifications to run from explicit methods, so that a Rails upgrade is not blocked by rails-observers and current behavior stays covered."
    estimate: 5
    estimate_basis: "Move observer behavior behind explicit calls and keep activity and notification results unchanged. The 5.1 to 5.2 row names rails-observers as a blocking gem."
    source_priority: null
    source_score: null
    depends_on: [US-005]
    blocked_by_questions: []
    inferred: false
    split_plan: ""
    acceptance_criteria:
      - "Given current observer behavior for activity and notifications, when characterization specs run, then they pass before the move. Activity output also matches the US-005 golden master."
      - "Given the same logic called from explicit methods, when those specs run, then the results are unchanged."
      - "rails-observers is no longer required for that behavior, or a version compatible with Rails 5.2 is recorded from gem metadata at execution time."
    source_refs:
      - "Strangler Fig Sequencing step 6"
      - "Rails Upgrade Path: 5.1.6 to 5.2"
  - id: US-018
    epic_id: EPIC-08
    iteration_id: ITER-06
    title: "Make lead promotion atomic"
    narrative: "As a maintainer, I want lead promotion to commit in one transaction, so that a failure does not leave a lead partially promoted."
    estimate: 3
    estimate_basis: "One transaction around an existing flow. Inventory priority 3 and score 12 are priority signals, not the estimate. Inferred: the strangler table does not assign a step."
    source_priority: 3
    source_score: 12
    depends_on: [US-003]
    blocked_by_questions: []
    inferred: true
    split_plan: ""
    acceptance_criteria:
      - "Given a lead promotion that fails part way, when the action runs, then no partial promotion is left stored."
      - "Given a successful promotion, when the action runs, then the result matches the characterization spec from US-003."
      - "Drop this story if the approved modernization plan chooses to keep the current partial-failure behavior."
    source_refs:
      - "Inventory: Lead promotion transaction"
      - "Characterization Test Plan"
  - id: US-019
    epic_id: EPIC-09
    iteration_id: ITER-07
    title: "Upgrade Rails 5.1.6 to 5.2"
    narrative: "As a maintainer, I want the application on Rails 5.2 with 5.2 deprecations cleared first, so that the suite is green on the next minor and the previous release can be redeployed."
    estimate: 8
    estimate_basis: "One Rails minor, deprecations first, then the suite and a staging check. Milestone M4. Inventory priority 4 and score 10 belong to the Rails 5.1 row, not to this estimate."
    source_priority: 4
    source_score: 10
    depends_on: [US-001, US-002, US-003, US-004, US-005, US-006, US-007, US-008, US-009, US-010, US-011, US-012, US-013, US-014, US-015, US-017]
    blocked_by_questions: []
    inferred: false
    split_plan: ""
    acceptance_criteria:
      - "Given Rails 5.1, when the suite runs with 5.2 deprecations treated as errors, then those deprecations are fixed before the version bump."
      - "Given Rails 5.2, when the suite runs and staging is checked, then milestone M4 is met."
      - "Versions of rails-observers, paper_trail 6, and ransack 1.x are confirmed against gem metadata at execution time."
      - "Rollback is redeploying the previous Capistrano release."
    source_refs:
      - "Rails Upgrade Path: 5.1.6 to 5.2"
      - "Milestone M4"
      - "Strangler Fig Sequencing step 7"
  - id: US-020
    epic_id: EPIC-09
    iteration_id: ITER-08
    title: "Upgrade Rails 5.2 to 6.0 with Zeitwerk"
    narrative: "As a maintainer, I want the application on Rails 6.0 with Zeitwerk-compatible constant loading, so that models in subdirectories boot and the suite stays green."
    estimate: 8
    estimate_basis: "One Rails minor plus Zeitwerk loading. Milestone M5."
    source_priority: 4
    source_score: 10
    depends_on: [US-019]
    blocked_by_questions: []
    inferred: false
    split_plan: ""
    acceptance_criteria:
      - "Given Rails 6.0, when the application boots, then Zeitwerk loads models in subdirectories without relying on the autoload_paths behavior the upgrade row calls out."
      - "Given that bump, when the suite runs, then it is green and custom fields still match the characterized behavior."
      - "Paperclip, CoffeeScript, and the Sass pipeline stay as they are in this story. The upgrade row names them as blockers to confirm, not as work to finish here."
      - "Rollback is the previous release."
    source_refs:
      - "Rails Upgrade Path: 5.2 to 6.0"
      - "Milestone M5"
  - id: US-021
    epic_id: EPIC-09
    iteration_id: ITER-08
    title: "Upgrade Rails 6.0 to 6.1"
    narrative: "As a maintainer, I want the application on Rails 6.1 with its framework defaults adopted deliberately, so that the suite and a staging check pass before the next major."
    estimate: 5
    estimate_basis: "One Rails minor and a staging check. The upgrade row says the blockers are the same as 6.0. Milestone M5."
    source_priority: 4
    source_score: 10
    depends_on: [US-020]
    blocked_by_questions: []
    inferred: false
    split_plan: "Adopt Rails 6.1 framework defaults in separate commits. This story is still one release."
    acceptance_criteria:
      - "Given Rails 6.1, when the suite runs and staging is checked, then the 6.1 part of milestone M5 is met."
      - "Framework defaults for 6.1 land in separate commits."
      - "Rollback is the previous release."
    source_refs:
      - "Rails Upgrade Path: 6.0 to 6.1"
      - "Milestone M5"
  - id: US-022
    epic_id: EPIC-09
    iteration_id: ITER-09
    title: "Upgrade Ruby 2.5 to 2.7"
    narrative: "As a maintainer, I want the application running on Ruby 2.7, so that native gems and keyword arguments are verified before Rails 7, which requires Ruby 2.7 or newer."
    estimate: 5
    estimate_basis: "One Ruby upgrade. Inventory priority 3 and score 12 belong to the Ruby row, not to this estimate. Rails 6.1 does not require Ruby 2.7, so US-021 is not a blocker. execution_order still places this story after US-021 so the Ruby bump is not in the same release as a Rails bump."
    source_priority: 3
    source_score: 12
    depends_on: [US-014]
    blocked_by_questions: []
    inferred: false
    split_plan: ""
    acceptance_criteria:
      - "Given Ruby 2.7 on the Rails version already released, when the suite runs, then it is green, including keyword-argument changes."
      - "therubyracer and libv8 are already gone. This story does not bump Rails."
      - "Rollback is the previous release."
    source_refs:
      - "Rails Upgrade Path: Ruby 2.5 to 2.7"
      - "Inventory: Ruby 2.4/2.5"
  - id: US-023
    epic_id: EPIC-09
    iteration_id: ITER-09
    title: "Upgrade Rails 6.1 to 7.0"
    narrative: "As a maintainer, I want the application on Rails 7.0 with load_defaults flags enabled one at a time, so that the major upgrade is one release and staging uses production-like data."
    estimate: 8
    estimate_basis: "One Rails major. Flags are separate commits inside the release. Milestone M6. Blocked until OQ-04 confirms the target."
    source_priority: 4
    source_score: 10
    depends_on: [US-016, US-021, US-022]
    blocked_by_questions: [OQ-04]
    inferred: false
    split_plan: "Enable config.load_defaults 7.0 one flag at a time, each in its own commit, inside this release."
    acceptance_criteria:
      - "Given Ruby 2.7, Paperclip already replaced, and Rails 6.1 green, when the application moves to Rails 7.0, then each load_defaults 7.0 flag is enabled on its own commit."
      - "Given that release, when the suite runs and staging uses production-like data, then the checks pass."
      - "Sprockets and the other blockers named on the 6.1 to 7.0 row are confirmed against gem metadata at execution time."
      - "If OQ-04 names a target other than Rails 7.x, revise this story before starting it."
      - "Rollback is the previous release. The release adds no irreversible migration."
    source_refs:
      - "Rails Upgrade Path: 6.1 to 7.0"
      - "Milestone M6"
  - id: US-024
    epic_id: EPIC-09
    iteration_id: ITER-09
    title: "Upgrade Ruby 2.7 to 3.x"
    narrative: "As a maintainer, I want the application on Ruby 3.x after Rails 7.0 is green on Ruby 2.7, so that the milestone target is reached without mixing the Ruby jump and the Rails jump."
    estimate: 5
    estimate_basis: "One Ruby upgrade after US-023 is green. Same Ruby inventory row as US-022. Blocked until OQ-04 confirms the target."
    source_priority: 3
    source_score: 12
    depends_on: [US-022, US-023]
    blocked_by_questions: [OQ-04]
    inferred: false
    split_plan: ""
    acceptance_criteria:
      - "Given Rails 7.0 green on Ruby 2.7, when the application moves to Ruby 3.x, then the suite is green."
      - "This story does not share a release with US-023."
      - "If OQ-04 names a different final Ruby, revise this story before starting it."
      - "Rollback is the previous release."
    source_refs:
      - "Rails Upgrade Path: Ruby 2.7 to 3.x"
      - "Milestone M6"
      - "Inventory: Ruby 2.4/2.5"
execution_order:
  - US-001
  - US-002
  - US-003
  - US-004
  - US-005
  - US-006
  - US-007
  - US-008
  - US-009
  - US-010
  - US-011
  - US-012
  - US-013
  - US-014
  - US-015
  - US-018
  - US-017
  - US-019
  - US-020
  - US-021
  - US-016
  - US-022
  - US-023
  - US-024
open_questions:
  - id: OQ-01
    text: "Which database is used in production, PostgreSQL or MySQL?"
    blocks: []
    note: "Blocks a claim that one rollback procedure covers production. Upgrade stories still require a per-database check. SQLite remains a development and CI target in the source plan."
  - id: OQ-02
    text: "Which plugins are installed?"
    blocks: []
    note: "Plugins may add blockers to the Rails bumps. Revisit US-019 before starting it when the list is known."
  - id: OQ-03
    text: "Are JSON, XML, or feed clients external (CORS and tokens)?"
    blocks: [US-011, US-012]
    note: "Strangler step 3 is done when API clients are verified, and feed auth moves only if clients allow it."
  - id: OQ-04
    text: "What is the target Rails version, and is there a timeline?"
    blocks: [US-023, US-024]
    note: "The source target is Rails 7.x or the current LTS at execution time. If the answer names a different target, revise US-023 and US-024 before starting them."
goals:
  - "Remove known security gaps without changing intended behavior."
  - "Reach supported Rails and Ruby versions one minor at a time."
  - "Replace abandoned gems that block upgrades."
  - "Keep every step reversible."
non_goals:
  - "Rewriting the CRM or changing the sharing model."
  - "Redesigning the UI or replacing jQuery in the first phases."
  - "Migrating custom fields to another storage model."
deferred:
  - "Replacing CoffeeScript. Strangler step 5 keeps it until later."
tracker:
  integrated: false
  mapping_doc: "docs/how-to/legacy-execution-plan.md"
```
