# nexus

[![Cookbook Version](https://img.shields.io/cookbook/v/nexus.svg)](https://supermarket.chef.io/cookbooks/nexus)
[![Build Status](https://img.shields.io/circleci/project/github/sous-chefs/nexus/master.svg)](https://circleci.com/gh/sous-chefs/nexus)
[![OpenCollective](https://opencollective.com/sous-chefs/backers/badge.svg)](#backers)
[![OpenCollective](https://opencollective.com/sous-chefs/sponsors/badge.svg)](#sponsors)
[![License](https://img.shields.io/badge/License-Apache%202.0-green.svg)](https://opensource.org/licenses/Apache-2.0)

This is a cookbook for installing Sonatype Nexus. It is inspired by [RiotGamesCookbooks/nexus-cookbook](https://github.com/RiotGamesCookbooks/nexus-cookbook) but attempts to avoid managing things like HTTP proxies and SSL certificates.

## Migration

This cookbook now exposes custom resources only. Recipes and node attributes were removed. See [migration.md](migration.md) for the migration guide.

## Resources

* [nexus_install](documentation/nexus_install.md)
* [nexus_user](documentation/nexus_user.md)
* [nexus_hosted_repository](documentation/nexus_hosted_repository.md)
* [nexus_proxy_repository](documentation/nexus_proxy_repository.md)
* [nexus_group_repository](documentation/nexus_group_repository.md)

## Maintainers

This cookbook is maintained by the Sous Chefs. The Sous Chefs are a community of Chef cookbook maintainers working together to maintain important cookbooks. If you’d like to know more please visit [sous-chefs.org](https://sous-chefs.org/) or come chat with us on the Chef Community Slack in [#sous-chefs](https://chefcommunity.slack.com/messages/C2V7B88SF).

## Contributors

This project exists thanks to all the people who [contribute.](https://opencollective.com/sous-chefs/contributors.svg?width=890&button=false)

### Backers

Thank you to all our backers!

![https://opencollective.com/sous-chefs#backers](https://opencollective.com/sous-chefs/backers.svg?width=600&avatarHeight=40)

### Sponsors

Support this project by becoming a sponsor. Your logo will show up here with a link to your website.

![https://opencollective.com/sous-chefs/sponsor/0/website](https://opencollective.com/sous-chefs/sponsor/0/avatar.svg?avatarHeight=100)
![https://opencollective.com/sous-chefs/sponsor/1/website](https://opencollective.com/sous-chefs/sponsor/1/avatar.svg?avatarHeight=100)
![https://opencollective.com/sous-chefs/sponsor/2/website](https://opencollective.com/sous-chefs/sponsor/2/avatar.svg?avatarHeight=100)
![https://opencollective.com/sous-chefs/sponsor/3/website](https://opencollective.com/sous-chefs/sponsor/3/avatar.svg?avatarHeight=100)
![https://opencollective.com/sous-chefs/sponsor/4/website](https://opencollective.com/sous-chefs/sponsor/4/avatar.svg?avatarHeight=100)
![https://opencollective.com/sous-chefs/sponsor/5/website](https://opencollective.com/sous-chefs/sponsor/5/avatar.svg?avatarHeight=100)
![https://opencollective.com/sous-chefs/sponsor/6/website](https://opencollective.com/sous-chefs/sponsor/6/avatar.svg?avatarHeight=100)
![https://opencollective.com/sous-chefs/sponsor/7/website](https://opencollective.com/sous-chefs/sponsor/7/avatar.svg?avatarHeight=100)
![https://opencollective.com/sous-chefs/sponsor/8/website](https://opencollective.com/sous-chefs/sponsor/8/avatar.svg?avatarHeight=100)
![https://opencollective.com/sous-chefs/sponsor/9/website](https://opencollective.com/sous-chefs/sponsor/9/avatar.svg?avatarHeight=100)

For API resource readiness checks, `retries` is the number of extra
attempts after the first status request and defaults to 10. `retry_delay`
is the delay between attempts, in seconds. A reachable server reporting a
state other than `STARTED` is retried the same way as a transient
connection failure. Set `skip_service_check: true` to omit the status
request when service readiness is managed separately.
