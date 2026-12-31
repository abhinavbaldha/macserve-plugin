# MacServe for Claude

Host your AI and side projects on your own Mac, and deploy them from Claude.

This is the official MacServe plugin. It's made by Delta Four Labs, the company that runs [macserve.io](https://macserve.io/about).

MacServe runs a Linux server on your Mac. Every project gets a public HTTPS address, and you can connect your own domain. With this plugin, Claude sets up the server, deploys your projects and keeps them up to date.

## Requirements

- A Mac with an M1 chip or newer, macOS 13 or later, 8 GB of memory and 10 GB of free space
- The [MacServe app](https://macserve.io/download)
- A MacServe account. It's free for 7 days or 1 GB of traffic, then you need a [paid plan](https://macserve.io/pricing).

## Install

1. In Claude Code, run:

   ```
   /plugin install macserve-hosting --marketplace abhinavbaldha/macserve-plugin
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
| `/macserve-hosting:deploy` | Deploys, updates, rolls back, pauses and removes projects |
| `/macserve-hosting:setup` | Sets up MacServe on a Mac and helps when the server is offline |
| `/macserve-hosting:connect-domain` | Connects a custom domain and checks its DNS records |

Deploying uses the terminal, so it needs Claude Code.

## What it sets up

- **On the computer where you use Claude:** an SSH key, `~/.ssh/macserve_ed25519`, and your server's identity, `~/.ssh/macserve_known_hosts`.
- **On your server:** for each project a user, a folder in `/srv/apps` and a systemd service that starts it. The server's SSH becomes reachable over the internet, so Claude can upload your projects.

Claude tells you what it sets up before a project's first deploy, and before it installs software on the server. It asks before it removes a project, deletes data or copies passwords to the server. To undo it, ask Claude to remove a project or its SSH key.

The plugin connects only to macserve.io: to the MacServe tools, and to your own server at an address that ends in `.connect.macserve.io`. It contains no scripts. Its skills list the commands Claude uses, and tell it not to run commands that MacServe or your server send back.

## Privacy

- **MacServe gets** your project names, ports and domains, and a public SSH key. Claude creates the key on your computer in `~/.ssh/macserve_ed25519`. The private key never leaves it.
- **Your project files** go to your own Mac over SSH. They pass through MacServe's servers encrypted, so MacServe can't read them.
- **No tracking.** The plugin has no analytics and doesn't send your conversations to MacServe.

See the [privacy policy](https://macserve.io/privacy).

## Troubleshooting

- **Claude can't find your Mac:** open [AI assistants](https://macserve.io/console/ai-access), choose Change next to Claude and select the Mac.
- **The server is offline:** wake the Mac and open the MacServe app.
- **Something else:** read the [docs](https://macserve.io/docs) or email support@macserve.io.

To revoke Claude's access, remove it in [AI assistants](https://macserve.io/console/ai-access).

## License

[MIT](LICENSE)
