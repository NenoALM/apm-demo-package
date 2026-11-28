# Reusable APM skills package

## Goal and confirmed scope

Create a small, reusable Agent Package Manager (APM) package in this repository. It will reference public upstream skill folders, not vendor skill content into source control.

The six skills from the screenshot are `grill-with-docs`, `to-spec`, `to-tickets`, `implement`, `tdd`, and `code-review`.

The user approved four supporting skills: `grilling`, `domain-modeling`, `codebase-design`, and `setup-matt-pocock-skills`. The package will therefore reference exactly ten skills, not the entire upstream collection.

The user chose not to declare a wrapper-package license yet. Do not create a LICENSE file or claim that the wrapper is MIT-licensed. Attribute the upstream skills and document their separate MIT license.

The user also approved repository-local tooling: pin `apm-cli==0.39.1` in a tooling requirements file, install into an ignored `.tools\apm` Python virtual environment, and provide a PowerShell setup script. Do not install or upgrade APM globally.

## Findings

- The worktree initially contains only `.gitignore`, with no configured Git remote or existing package.
- All ten skills are in the public repository `mattpocock/skills`.
- Verified upstream revision: `bbadaa631c37af594e5a05c9cefacd9956136b18`.
- Nine selected folders are under `skills/engineering/`; `grilling` is under `skills/productivity/`.
- `grill-with-docs` explicitly invokes `grilling` and `domain-modeling`. `tdd` conditionally invokes `codebase-design`. Several workflow skills direct users to `setup-matt-pocock-skills` for per-repository configuration.
- Some folders contain companion Markdown files. Reference folders rather than individual SKILL.md files so those resources remain available.
- APM supports manifest-only packages with transitive dependencies and `owner/repo/subfolder#<40-character-commit>` references.
- An existing shared APM installation is version 0.29.0. Leave it untouched and do not use it for package validation.
- PyPI confirms `apm-cli==0.39.1` is available and requires Python 3.11 or newer. Python 3.15.2 is available here; verify installation compatibility rather than assuming every dependency supports this interpreter.

## Proposed implementation

### 0. Provisioning repository-local APM

Add `requirements-apm.txt` containing the exact CLI pin `apm-cli==0.39.1`, and `scripts\setup-apm.ps1` to create `.tools\apm` with `python -m venv` and install the requirements using that environment's Python.

The setup script must resolve paths relative to its own repository, check the supported Python version, stop on failed native commands, and be safe to rerun. It must not activate the environment globally, change PATH, install into the user's Python environment, or modify the shared APM installation.

Ignore `.tools\apm`; commit the requirements and setup script, not the virtual environment or downloaded binaries. Invoke `.tools\apm\Scripts\apm.exe` explicitly for all subsequent installation and validation, including when the working directory is a disposable consumer. Do not automatically invoke the imported skills.

Pinning the CLI version is distinct from freezing all of its Python dependencies. State that distinction accurately; do not imply that a single CLI requirement locks its entire Python dependency tree. The skill supply chain remains pinned by full upstream commits and the APM lockfile.

### 1. Creating the dependency manifest

Add `apm.yml` with name `apk-demo-package`, initial version `0.1.0`, a concise description, and ten explicit folder dependencies pinned to the same full upstream SHA:

| Skill | Upstream folder |
| --- | --- |
| grill-with-docs | skills/engineering/grill-with-docs |
| to-spec | skills/engineering/to-spec |
| to-tickets | skills/engineering/to-tickets |
| implement | skills/engineering/implement |
| tdd | skills/engineering/tdd |
| code-review | skills/engineering/code-review |
| grilling | skills/productivity/grilling |
| domain-modeling | skills/engineering/domain-modeling |
| codebase-design | skills/engineering/codebase-design |
| setup-matt-pocock-skills | skills/engineering/setup-matt-pocock-skills |

Use simple documented dependency references, with no moving branches, YAML anchors, whole-collection imports, MCP servers, hooks, wrapper skills, or lifecycle scripts. Do not restrict consumers to a particular harness in the package manifest; demonstrate explicit consumer targets.

### 2. Generating reproducible installation state

Run the repository-local pinned APM to generate `apm.lock.yaml`; never hand-author hashes or resolved commits. Track the manifest and lockfile.

Update `.gitignore` narrowly for APM downloads and generated skill deployment folders confirmed by the actual install. Do not ignore the entire `.github` directory or unrelated agent configuration.

Generate and verify package installation for Copilot and Claude using explicit target flags. Downloaded and deployed upstream content is expected locally but must remain untracked: "reference rather than copy" applies to the published source package, not to APM's normal installation.

### 3. Documenting consumption and maintenance

Add `README.md` covering:

- Python 3.11+ and Git prerequisites, repository-local setup via `scripts\setup-apm.ps1`, the exact CLI pin, and explicit local executable paths without activation or global installation.
- The six screenshot skills and the four approved supporting skills, with links to the pinned upstream folders.
- How to install this wrapper as one APM dependency in another repository and select Copilot, Claude, or both.
- A placeholder `OWNER/apk-demo-package` until a real GitHub remote exists; do not claim the repository is already published.
- Consumer pinning to a wrapper release tag plus a committed consumer lockfile; full wrapper commit SHAs are the strongest immutability option because tags can move.
- How to reproduce installs with `--frozen` and check drift/integrity with `apm audit --ci`, using commands verified locally.
- Run `/setup-matt-pocock-skills` once in each consumer before using the engineering workflow. Explain issue-tracker authentication and configuration as consumer prerequisites, not package-install side effects. Note that the selected workflow uses `ready-for-agent`; without the optional `triage` skill, setup does not scaffold triage labels, so consumers may need to configure that label themselves.
- Upstream behavior remains unchanged: some skills ask questions, publish issues, spawn agents, or commit changes when invoked; installation itself should not invoke them. Harness capabilities and support for upstream frontmatter can vary.
- Deliberate upgrades: review upstream changes, update all ten SHA pins together, regenerate the lockfile, rerun checks, bump the wrapper's semantic version, and publish a new release tag. Do not promise automatic upgrades from immutable SHA pins.
- Upstream MIT attribution and the wrapper's currently undeclared license.

No remote creation, pushing, tagging, pull request, license grant, or machine-wide APM upgrade is part of implementation.

### 4. Verifying the actual consumer outcome

Use a disposable consumer fixture inside session artifact storage to install the local wrapper as a dependency. This is essential: installing dependencies directly in the wrapper does not prove transitive consumption.

Confirm:

- Exactly the ten approved skills deploy for each selected harness, preserving the names used by upstream Skill calls.
- Companion files referenced by the selected skills survive deployment.
- Every selected upstream dependency resolves to the declared full SHA.
- A frozen reinstall succeeds with unchanged manifest/lock state.
- Audit succeeds without drift or unaddressed critical findings.
- The local executable reports APM 0.39.1, rerunning setup succeeds, and the shared installation is unchanged.
- Only the intended manifest, generated lockfile, README, tooling requirements, setup script, and narrow ignore changes remain as publishable worktree changes.

Do not execute the imported skills or disable safety checks to make validation pass. If the pinned local CLI or its Python dependencies fail, investigate the concrete compatibility issue and report any required change to the agreed approach rather than falling back to a global installation or silently changing the pin.

## Todos and dependencies

1. Provisioning pinned repository-local APM and ignoring its virtual environment.
2. Creating the pinned manifest and narrow deployment ignore rules (independent of 1).
3. Generating the APM lockfile (depends on 1 and 2).
4. Verifying transitive consumer installation and reproducibility (depends on 3).
5. Documenting usage, local tooling, provenance, licensing, and release/update practices (depends on 4 so commands and paths reflect verified behavior).

## References

- https://github.com/mattpocock/skills/tree/bbadaa631c37af594e5a05c9cefacd9956136b18
- https://github.com/mattpocock/skills/blob/bbadaa631c37af594e5a05c9cefacd9956136b18/LICENSE
- https://microsoft.github.io/apm/consumer/install-packages/
- https://microsoft.github.io/apm/reference/manifest-schema/
- https://microsoft.github.io/apm/producer/test-packages/
- https://microsoft.github.io/apm/producer/
- https://pypi.org/project/apm-cli/0.39.1/
