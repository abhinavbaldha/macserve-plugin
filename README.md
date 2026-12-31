# MacServe for Claude

Tell Claude to put your project online, and it runs on your own Mac.

MacServe turns a Mac into a Linux server with public HTTPS addresses. This plugin connects Claude to it and teaches Claude the whole job: set up the Mac, deploy a project, update it and connect your domain.

## What you need

- A Mac with an Apple chip (M1 or newer), macOS 13 or later, 8 GB of memory and 10 GB of free space
- The MacServe app from [macserve.io/download](https://macserve.io/download)
- A MacServe account. You can try it free for 7 days or 1 GB of traffic. After that you need a [paid plan](https://macserve.io/pricing).

## Start

1. Install the plugin. In Claude Code, type:

   ```
   /plugin install macserve --marketplace abhinavbaldha/macserve-plugin
   ```

2. Sign in to macserve. In Claude Code, type `/mcp` and choose macserve. In other Claude apps, it's under Connectors. You choose which Macs Claude may use and what it may do.
3. Ask for what you want.

## Things to ask

- "Put this project online."
- "Set up my Mac mini as a server."
- "Update the shop with what we just changed."
- "Connect shop.example.com to my project."
- "What do I have online, and is anything broken?"

Uploading a project needs a terminal, so use Claude Code for that. Checking projects, pausing them and connecting domains works in the other Claude apps too.

## What's inside

| Part | What it does |
|---|---|
| `put-online` | Deploys, updates, pauses and removes projects |
| `set-up-mac` | Guides you through the first setup, and helps when the server is offline |
| `connect-domain` | Connects your domain and checks the DNS records |
| `.mcp.json` | Connects Claude to `https://macserve.io/mcp` |
| `skills/put-online/scripts/project.sh` | A small script Claude installs on your server. It runs your projects there. |

## What it sends, and where

- **To macserve.io:** the names, ports and domains of your projects, and the public half of an SSH key. Claude makes that key on your computer, in `~/.ssh/macserve_ed25519`. The private half stays there.
- **To your own Mac:** your project's files, over SSH. They pass through MacServe's servers encrypted, and only your Mac can open them.
- **Nowhere else.** The plugin has no analytics and doesn't send your conversations.

Claude asks before it removes a project, deletes data or copies passwords and keys to your server.

More in the [privacy policy](https://macserve.io/privacy).

## If something doesn't work

- **Claude doesn't see your Mac:** open [AI assistants](https://macserve.io/console/ai-access), choose Change beside Claude and tick the Mac.
- **The server is offline:** wake the Mac and open the MacServe app.
- **Anything else:** see the [help pages](https://macserve.io/docs) or write to support@macserve.io.

To take away Claude's access, remove it under [AI assistants](https://macserve.io/console/ai-access).
