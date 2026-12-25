# Unreleased

* breaking changes
  * `.new` and `#call` raise an `ArgumentError` when given arguments that weren't declared, instead of ignoring them.
    This includes what an `Injectable` dependency gets through `:depends_on` and `:with`: it has to declare all of it

## 3.0.4 - 2026-12-26

* Upgrades Ruby to 4.1
* Changes jantequera to julitrows in authors
* Update direct dependencies: rubocop, rubocop-rspec
* Update indirect dependencies

## 3.0.3 - 2026-11-22

* Upgrades Ruby to 4.0.10 and bundler to 4.1
* Upgrades rubocop and rspec indirect dependencies
* Upgrades other indirect dependencies
* Upgrades github actions and ruby compat matrix

## 3.0.2 - 2026-10-08

* Upgrades to Ruby 4.0.7 and bundler 4.0.2
* Upgrades several dependencies ([simplecov](https://github.com/simplecov-ruby/simplecov) as notable upgrade!)
* Upgrades indirect dependencies
* Upgrades github actions
* Resolves [low security advisory on json gem](https://github.com/injectablerb/injectable/security/dependabot/1)

## 3.0.1 - 2026-05-25

* Upgrades to Ruby 4.0.5 and bundler 4.0.12
* Upgrades github actions used
* Upgrades dependencies

## 3.0.0 - 2026-04-25

* adds Ruby 4.0.3 to support matrix
* drops EOL'ed Ruby 3.2
* upgrades gemspec dependencies
* maintain and appease the authorities (Rubocop)

## 2.1.6 - 2026-01-12

* adds Ruby 4 to the support matrix
* upgrades gemspec dependencies
* maintain and appease the authorities (Rubocop)

## 2.1.5 - 2025-11-12

* adds simplecov

## 2.1.4 - 2025-11-09

* Add support for Rubies up to 3.4.7
* Updates test matrix
* Updates dependencies

## 2.1.3 - 2025-07-21

* Drop support for Rubies below 3.2
* Add support for Rubies up to 3.4.5
* Updates Github Actions versions for checkout and Ruby setup
* Enables requirement of MFA in Rubygems
* Sets up Rubocop Github Action
* Sets up Rubocop todo and config
* Fixes several Rubocop flaggings

## 2.1.2 - 2023-03-31

* Drop support for Ruby 2.7
* Add Ruby 3.2.1 to test matrix
* Updates Github Actions versions for checkout and Ruby setup

## 2.1.1 - 2021-03-15

* bug fixes
  * Address final Ruby 2.7 warnings (#24)

## 2.1.0 - 2021-01-05

* enhancements
  * Return `method` object instead of monkey patched instance (#17)
  * Prepare for Ruby 3.0 (#22)

## 2.0.0 - 2020-03-16

* breaking changes
  * Raises exception if shadowing an existing `#call` method in a dependency (#15)

## 1.0.3 - 2020-03-16

* enhancements
  * Added GitHub Actions as CI (#9)

* bug fixes
  * Fixed a bug that wouldn't pass a block if `#call` was aliased (#7)

## 1.0.2 - 2020-03-02

* security
  * Bump `rake` to 12.3.3 (#11)
