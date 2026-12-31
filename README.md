# MacServe for Claude

Host your AI and side projects on your own Mac, and deploy them from Claude.

MacServe runs a Linux server on your Mac. Every project gets a public HTTPS address, and you can connect your own domain. With this plugin, Claude sets up the server, deploys your projects and keeps them up to date.

## Requirements

- A Mac with an M1 chip or newer, macOS 13 or later, 8 GB of memory and 10 GB of free space
- The [MacServe app](https://macserve.io/download)
- A MacServe account. It's free for 7 days or 1 GB of traffic, then you need a [paid plan](https://macserve.io/pricing).

## Install

1. In Claude Code, run:

   ```
   /plugin install macserve --marketplace abhinavbaldha/macserve-plugin
   ```

2. Run `/mcp`, choose macserve and sign in. You decide which Macs Claude can access and what it can do.

## Examples

- "Deploy this project to my Mac."
- "Set up my Mac mini as a server."
- "Update the shop with my latest changes."
- "Connect shop.example.com to my project."
- "Which of my projects are online?"

## Skills

| Skill | What it does |
|---|---|
| `/macserve:deploy` | Deploys, updates, rolls back, pauses and removes projects |
| `/macserve:setup` | Sets up MacServe on a Mac and helps when the server is offline |
| `/macserve:connect-domain` | Connects a custom domain and checks its DNS records |

Deploying uses the terminal, so it needs Claude Code.

## Privacy

- **MacServe gets** your project names, ports and domains, and a public SSH key. Claude creates the key on your computer in `~/.ssh/macserve_ed25519`. The private key never leaves it.
- **Your project files** go to your own Mac over SSH. They pass through MacServe's servers encrypted, so MacServe can't read them.
- **No tracking.** The plugin has no analytics and doesn't send your conversations to MacServe.

On your server, Claude gives each project its own user, a folder in `/srv/apps` and a systemd service that starts it. The plugin contains no scripts. Its skills list the commands Claude uses, and tell it not to run commands that MacServe or your server send back. Claude asks before it installs software, removes a project, deletes data or copies passwords to the server.

See the [privacy policy](https://macserve.io/privacy).

## Troubleshooting

- **Claude can't find your Mac:** open [AI assistants](https://macserve.io/console/ai-access), choose Change next to Claude and select the Mac.
- **The server is offline:** wake the Mac and open the MacServe app.
- **Something else:** read the [docs](https://macserve.io/docs) or email support@macserve.io.

To revoke Claude's access, remove it in [AI assistants](https://macserve.io/console/ai-access).

## License

[MIT](LICENSE)
