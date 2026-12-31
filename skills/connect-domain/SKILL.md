---
name: connect-domain
description: Connect a custom domain to a MacServe project, move it to another project, or fix a domain that doesn't work. Use when the user has a MacServe project and mentions a domain, DNS records or SSL.
---

# Connect a custom domain

The user owns the domain, so they add the DNS records where the domain is managed. MacServe checks the records and takes care of SSL.

1. **Find the project** with `macserve_list_projects`. If it isn't there, or its state isn't `online`, tell the user and sort that out with the `deploy` skill first. A domain can't show a project that isn't running.
2. **Tell the user what changes.** Once the domain is connected, the project's free address stops working, and links people already have to it no longer open. Go on when they agree.
3. **Connect it** with `macserve_link_domains`. It takes up to 50 domains at once and can also move or swap them. A domain that's new to MacServe is added.
4. **Show the records** from `macserve_get_dns_to_do` in a small table: type, name, value. Copy them exactly and don't make up others. MacServe never asks for an IP address. If the domain already has other records for the same name, tell the user which ones have to be removed before they change anything.
   Many providers can import all records at once from the `zoneFile` text.
   At Cloudflare, the record has to be set to **DNS only** (gray cloud), because MacServe already takes care of SSL.
5. **Check** with `macserve_get_dns_to_do` after the user has added them. It says which record is still missing or wrong. DNS changes can take a while, so waiting isn't an error. Don't keep asking every few seconds.
6. **Open the domain yourself** over HTTPS and look for the project's own content before you say it works. If you can't open websites, ask the user to look.

If the provider doesn't accept the record for the domain without www, as with GoDaddy, connect `www` instead and have the user forward the plain domain to it. `macserve_get_domain` explains this for the domain in question.

To disconnect a domain from its project but keep it in MacServe, link it to `null`. To remove it from MacServe completely, ask the user first, then call `macserve_remove_domain`. The records at the provider stay until the user deletes them.
