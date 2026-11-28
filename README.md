# Reusable engineering skills

An [Agent Package Manager (APM)](https://github.com/microsoft/apm) package that references Matt Pocock's public skills without maintaining copies of them. Install this package as one dependency in each repository; APM resolves and deploys its ten skill dependencies.

## Skills and provenance

All dependencies are pinned to upstream commit
[`bbadaa631c37af594e5a05c9cefacd9956136b18`](https://github.com/mattpocock/skills/tree/bbadaa631c37af594e5a05c9cefacd9956136b18).
Folder references preserve companion files, not just `SKILL.md`.

| Skill | Purpose |
| --- | --- |
| [grill-with-docs](https://github.com/mattpocock/skills/tree/bbadaa631c37af594e5a05c9cefacd9956136b18/skills/engineering/grill-with-docs) | Interview and document a design |
| [to-spec](https://github.com/mattpocock/skills/tree/bbadaa631c37af594e5a05c9cefacd9956136b18/skills/engineering/to-spec) | Turn the conversation into a specification |
| [to-tickets](https://github.com/mattpocock/skills/tree/bbadaa631c37af594e5a05c9cefacd9956136b18/skills/engineering/to-tickets) | Split work into tickets with blocking relationships |
| [implement](https://github.com/mattpocock/skills/tree/bbadaa631c37af594e5a05c9cefacd9956136b18/skills/engineering/implement) | Implement a specification or tickets |
| [tdd](https://github.com/mattpocock/skills/tree/bbadaa631c37af594e5a05c9cefacd9956136b18/skills/engineering/tdd) | Develop behavior test-first |
| [code-review](https://github.com/mattpocock/skills/tree/bbadaa631c37af594e5a05c9cefacd9956136b18/skills/engineering/code-review) | Review standards and specification compliance |

These are the six skills from the workflow screenshot. Four supporting skills are also included because the pinned workflow refers to them:

| Supporting skill | Used by |
| --- | --- |
| [grilling](https://github.com/mattpocock/skills/tree/bbadaa631c37af594e5a05c9cefacd9956136b18/skills/productivity/grilling) | `grill-with-docs` |
| [domain-modeling](https://github.com/mattpocock/skills/tree/bbadaa631c37af594e5a05c9cefacd9956136b18/skills/engineering/domain-modeling) | `grill-with-docs` |
| [codebase-design](https://github.com/mattpocock/skills/tree/bbadaa631c37af594e5a05c9cefacd9956136b18/skills/engineering/codebase-design) | `tdd`, when interface design needs clarification |
| [setup-matt-pocock-skills](https://github.com/mattpocock/skills/tree/bbadaa631c37af594e5a05c9cefacd9956136b18/skills/engineering/setup-matt-pocock-skills) | Initial per-repository configuration |

## Repository-local APM

Prerequisites: **Python 3.11+**, Git, PowerShell, and access to PyPI and GitHub. Python must be available as `python`.

From this repository:

```powershell
.\scripts\setup-apm.ps1
.\.tools\apm\Scripts\apm.exe install --target copilot,claude
```

The setup script installs **APM 0.39.1** into `.tools\apm`, an ignored Python virtual environment. It can be rerun, resolves its files relative to the script, and does not change PATH or install APM globally. No activation is needed.

`requirements-apm.txt` pins the CLI itself; it does **not** freeze APM's entire Python dependency tree. The separate `apm.lock.yaml` records resolved skill commits and content hashes.

For subsequent reproducible installs and integrity checks:

```powershell
.\.tools\apm\Scripts\apm.exe install --frozen --target copilot,claude
.\.tools\apm\Scripts\apm.exe audit --ci
```

Copilot skills deploy to `.agents\skills`; Claude skills deploy to `.claude\skills`. Those generated folders and `apm_modules` are ignored. Only references and the generated lockfile belong in this package's source control.

## Use in other repositories

This package is hosted at [NenoALM/apm-demo-package](https://github.com/NenoALM/apm-demo-package). The examples below assume a published `v0.1.0` tag; until that tag exists, replace it with a full published commit SHA.

APM is tooling, not a transitive skill dependency: installing this wrapper does not install the CLI into a consumer. You can use the executable provisioned above from any working directory:

```powershell
# Set this to the absolute path of this checkout's local APM executable.
$Apm = 'C:\path\to\apm-demo-package\.tools\apm\Scripts\apm.exe'
Set-Location 'C:\path\to\consumer-repo'
& $Apm install 'NenoALM/apm-demo-package#v0.1.0' --target copilot,claude
```

Alternatively, provision a separate local APM environment in the consumer using the same setup script and tooling requirements. Do not run a global installer.

The equivalent consumer manifest is:

```yaml
name: my-project
version: 0.1.0
targets: [copilot, claude]
dependencies:
  apm:
    - NenoALM/apm-demo-package#v0.1.0
```

Merge this into an existing manifest rather than replacing other dependencies. Choose `copilot`, `claude`, or both in the consumer's `targets` list, then run:

```powershell
& $Apm install
# Commit this consumer's apm.yml and apm.lock.yaml.
# On later clones or in CI:
& $Apm install --frozen
& $Apm audit --ci
```

The consumer generates its **own** lockfile for the complete graph, including this wrapper. Do not copy the wrapper's lockfile over the consumer's. `--frozen` requires an existing, matching lockfile; it is not a first-install command.

For local package testing, install a **clean source checkout or snapshot** by path instead of the GitHub reference. APM's local-folder installer copies generated directories too; avoid pointing it at a working copy containing `.tools`, `apm_modules`, or deployed skills. Do not commit a developer-specific local-path dependency to a shared consumer.

### First use

Run `/setup-matt-pocock-skills` in each consumer before using the engineering workflow. It configures the issue tracker and domain documentation interactively; APM installation does not run it automatically. GitHub issue operations require an authenticated `gh` CLI with appropriate repository access.

The selected skills use `ready-for-agent`. The optional `triage` skill is not included, and setup skips triage-label scaffolding without it. If your tracker needs labels to exist, create/configure `ready-for-agent` before publishing specifications or tickets.

The upstream skills remain unchanged. When invoked, they may ask questions, edit documentation, publish issues, launch subagents, or commit work (`implement` explicitly commits). Review their instructions before use. Skill invocation, subagents, and frontmatter such as `disable-model-invocation` depend on the harness; deployment alone does not guarantee identical runtime behavior across tools.

## Versioning and updates

Use three layers of version control:

1. **Upstream skill commits:** all ten manifest entries use the same immutable full SHA, not a moving branch or unbounded version range.
2. **Wrapper releases:** version this package with semantic versions and publish matching tags. A release tag is convenient, but tags can move; use `NenoALM/apm-demo-package#<full-wrapper-commit-SHA>` when immutable source selection is required.
3. **Consumer lockfiles:** commit each consumer's manifest and lockfile, and use frozen installation plus audit in CI.

A lockfile records integrity, not trust in the instructions. Review upstream changes before accepting them. Without a Git remote, APM cannot discover an organization policy; the integrity checks still work, but they are not an organization-policy approval.

To update deliberately:

1. Review the upstream diff and check whether the selected skills now require additional helpers.
2. Replace all ten SHA pins in `apm.yml` together. Update `requirements-apm.txt` separately only when intentionally upgrading the CLI, then rerun setup.
3. Run the local APM `install --target copilot,claude` to regenerate the lockfile; never edit lockfile hashes manually. Check a clean consumer installation, a frozen reinstall, and `audit --ci`.
4. Update the provenance links above, bump `version` in `apm.yml`, and commit the reviewed changes. Publish a matching release tag without moving an existing one.
5. In each consumer, explicitly update the wrapper reference and regenerate its lockfile; review and commit that change.

Immutable pins do not automatically advance to newer upstream commits.

## Licensing

The referenced skills are authored by Matt Pocock and distributed under the upstream [MIT license](https://github.com/mattpocock/skills/blob/bbadaa631c37af594e5a05c9cefacd9956136b18/LICENSE). APM carries that license into the deployed skill folders. This wrapper currently has **no declared license**; the upstream MIT license does not grant rights to the wrapper's own files.

Further reference: [APM dependency installation](https://microsoft.github.io/apm/consumer/install-packages/) and [package testing](https://microsoft.github.io/apm/producer/test-packages/).
