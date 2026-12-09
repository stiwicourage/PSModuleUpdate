# Release notes

This file summarizes public cmdlet, CLI, configuration, and migration changes for PSModuleUpdate.
`CHANGELOG.md` remains the exhaustive record of all changes in each release. **UNRELEASED** changes will be included in the next **stable** release!

## [Unreleased]

### Added

### Changed

### Deprecated

### Removed

### Fixed

- Plans show the real PSModuleUpdate version, and no spurious `PmuLivePlans` error is logged.

### Security

## [1.0.0] - 2026-12-09

### Added

- PSModuleUpdate is now licensed under the MIT License. The package lists its
  license, project site and search tags in the gallery.

### Changed

- PSModuleUpdate is now a stable 1.0.0 release. The public cmdlets and
  `project.json` settings are now considered a stable API: breaking changes
  only arrive in a new major version. No migration is needed from 0.3.1.
- Contributor CI uses the latest released shared `powershell-ci` workflows.
  Public commands and installation behavior are unchanged.

### Fixed

- Updating a module through another module's self-update, such as
  `nova update`, no longer fails with "requires the current built PMU module
  instance".

## [0.3.1] - 2026-11-22

### Changed

- Contributor dependency updates for the shared CI workflows are proposed daily.
  Public commands and installation behavior are unchanged.

### Fixed

- The release documents no longer end with an extra blank line.

## [0.3.0] - 2026-11-16

### Added

- Use `Install-PSModuleUpdate -ReplaceUnmanagedInstallation` to explicitly
  update a manually copied installation with no root `PSGetModuleInfo.xml`.
  The default remains fail-closed. Unreadable or mismatching existing metadata
  is never bypassed, and exact-target verification and recovery remain enabled.
- Inspect an approved exact target with `Get-PSModuleUpdateTargetManifest`
  before deciding to install. Its `Manifest` hashtable includes full
  PrivateData without loading or running the target. Installation rejects
  manifest content changed after inspection, even under the same version;
  obtain a fresh plan to approve different content.
- PowerShell 7.4+ is the runtime target; unexecuted platform, provider, and
  successful AllUsers qualification remain documented limits.

### Changed

- Contributor tests, security checks, and publishing now use shared
  `powershell-ci` workflows with the same caller convention as the reference
  modules, including weekly grouped dependency updates. Local `run.ps1` and the six-platform/runtime CI
  lanes remain in place. Stable publishing moves both changelog and release
  notes. PSModuleUpdate references temporarily use `develop` during qualification;
  public module commands and installation behavior are unchanged.
- The unmanaged opt-in uses exact-version native `Install-Module`, with Force
  only for a target-directory collision. Exact target/source, consent and
  restart requirements stay in effect. Managed-module updates still use native
  `Update-Module` as introduced in 0.2.0.

### Fixed

- Platform CI uses the already-qualified native PowerShellGet 2.2.5 in its
  owned runtimes; public commands and ambient installations are unchanged.
- Contributor tests for Windows installation roots no longer fail on Linux
  runners without a Documents folder.
- Contributor CI no longer rejects the required provider merely because
  PowerShell also bundles a newer PSResourceGet version.
- Update checks now report `PMU.PackageNotFound` when the selected repository
  has no matching package. No update plan is returned, and PMU does not try
  another feed or expose raw provider diagnostics.

## [0.2.0] - 2026-10-27

### Changed

- Updates of existing installations use native PowerShellGet `Update-Module`
  without Force or an install fallback. Exact target and source validation,
  consent and recovery remain in effect, and your repository settings are not
  changed.
- Prerelease updates support alphanumeric labels such as `preview03`; dotted
  labels such as `preview.3` are not supported by the native installer.

### Fixed

- PMU declares Microsoft.PowerShell.PSResourceGet 1.2.0 as a required module, so
  a missing provider is reported before PMU commands run.
- Linux updates no longer falsely reject a live approving process. Legacy Linux
  repository receipts require explicit recovery rather than automatic cleanup.
- Prerelease targets found on PSGallery now install instead of failing during
  staging.
- Update checks no longer fail when resource folders coexist with numeric
  version folders. No installation is migrated or removed.

## [0.1.0] - 2026-10-24

### Added

- Plan module updates with `Get-PSModuleUpdate` and install an approved plan
  with `Install-PSModuleUpdate`. Targets can be independent modules without a
  PMU dependency.
- Choose a repository by registered name or URI, and supply optional credentials
  separately for planning and installation. PMU never falls back to another
  repository.
- Select CurrentUser or AllUsers scope and stable or prerelease releases through
  the update policy. PMU never elevates privileges, stores credentials or reloads
  modules.
- Same-base prerelease updates use staged verification, backups and recovery.
  Results distinguish active, installed and target versions and indicate when a
  restart is required.

[Unreleased]: https://github.com/stiwicourage/PSModuleUpdate/compare/1.0.0...HEAD
[1.0.0]: https://github.com/stiwicourage/PSModuleUpdate/compare/0.3.1...1.0.0
[0.3.1]: https://github.com/stiwicourage/PSModuleUpdate/compare/0.3.0...0.3.1
[0.3.0]: https://github.com/stiwicourage/PSModuleUpdate/compare/0.2.0...0.3.0
[0.2.0]: https://github.com/stiwicourage/PSModuleUpdate/compare/0.1.0...0.2.0
[0.1.0]: https://github.com/stiwicourage/PSModuleUpdate/releases/tag/0.1.0
