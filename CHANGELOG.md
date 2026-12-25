# Changelog

## [5.0.2](https://github.com/sous-chefs/nexus/compare/v5.0.1...v5.0.2) (2026-12-25)


### Bug Fixes

* handle Nexus artifact redirects without leaking credentials ([#84](https://github.com/sous-chefs/nexus/issues/84)) ([3ad86fd](https://github.com/sous-chefs/nexus/commit/3ad86fde708080a1584d7affdc958cef0f2df155))
* honor Nexus installation paths and service actions ([#85](https://github.com/sous-chefs/nexus/issues/85)) ([2f9cffc](https://github.com/sous-chefs/nexus/commit/2f9cffc6da9f58b8e660c2066b4610377cb91c4d))
* retry Nexus readiness checks without logging secrets ([#83](https://github.com/sous-chefs/nexus/issues/83)) ([424cf27](https://github.com/sous-chefs/nexus/commit/424cf27903d1e8f074ec9ad21b66a2cbadd14da4))

## [5.0.1](https://github.com/sous-chefs/nexus/compare/v5.0.0...v5.0.1) (2026-08-17)


### Bug Fixes

* migrate Nexus tests to Policyfile ([#77](https://github.com/sous-chefs/nexus/issues/77)) ([0e93299](https://github.com/sous-chefs/nexus/commit/0e93299f0a2355a6455fdd6b81080f3a7e3e4c9a))

## [5.0.0](https://github.com/sous-chefs/nexus/compare/v4.0.12...v5.0.0) (2026-04-29)


### ⚠ BREAKING CHANGES

* migrate nexus to custom resources ([#68](https://github.com/sous-chefs/nexus/issues/68))

### Features

* migrate nexus to custom resources ([#68](https://github.com/sous-chefs/nexus/issues/68)) ([e405473](https://github.com/sous-chefs/nexus/commit/e405473911b34e9614c31ca12c65a777fbb9d231))


### Bug Fixes

* **ci:** Update workflows to use release pipeline ([#62](https://github.com/sous-chefs/nexus/issues/62)) ([0d4ad17](https://github.com/sous-chefs/nexus/commit/0d4ad173986d948ce1c3f4d5b0dd3973ef81d729))

## [4.0.12](https://github.com/sous-chefs/nexus/compare/v4.0.11...v4.0.12) (2025-10-16)


### Bug Fixes

* **ci:** Update workflows to use release pipeline ([#62](https://github.com/sous-chefs/nexus/issues/62)) ([0d4ad17](https://github.com/sous-chefs/nexus/commit/0d4ad173986d948ce1c3f4d5b0dd3973ef81d729))

## [4.0.11](https://github.com/sous-chefs/nexus/compare/4.0.10...v4.0.11) (2025-10-15)


### Bug Fixes

* **ci:** Update workflows to use release pipeline ([#62](https://github.com/sous-chefs/nexus/issues/62)) ([0d4ad17](https://github.com/sous-chefs/nexus/commit/0d4ad173986d948ce1c3f4d5b0dd3973ef81d729))

## 4.0.5 - *2022-02-08*

* Remove delivery folder

## 4.0.4 - *2021-08-17*

Standardise files with files in sous-chefs/repo-management

## 4.0.3 - *2021-06-01*

* resolved cookstyle error: libraries/chef_nexus_artifact.rb:60:1 refactor: `ChefCorrectness/IncorrectLibraryInjection`

## 4.0.2 (2020-05-05)

* resolved cookstyle error: libraries/chef_nexus.rb:87:9 refactor: `ChefCorrectness/ChefApplicationFatal`
* resolved cookstyle error: libraries/chef_nexus_artifact.rb:44:13 refactor: `ChefCorrectness/ChefApplicationFatal`
* resolved cookstyle error: libraries/chef_nexus_artifact.rb:50:13 refactor: `ChefCorrectness/ChefApplicationFatal`
* resolved cookstyle error: providers/user.rb:54:3 refactor: `ChefCorrectness/ChefApplicationFatal`
* resolved cookstyle error: providers/user.rb:58:3 refactor: `ChefCorrectness/ChefApplicationFatal`
* resolved cookstyle error: providers/user.rb:62:3 refactor: `ChefCorrectness/ChefApplicationFatal`

## 4.0.1

* Remove unnecessary actions method in the resources
* Remove unnecessary :name properties from the resources
* Remove unnecessary return statements
* Use Chef::Recipe.include not Chef::Recipe.send
* Remove long_description from the metadata.rb
* Migrated to Github actions for testing
* Remove the .foodcritic file since we use Cookstyle now

## v1.0.0

* Initial release!
