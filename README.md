# DSH Superagent Workspace

[![declauded](https://raw.githubusercontent.com/delip/declauded/main/declauded.svg)](https://github.com/delip/declauded)

Workspace and sidebar optimizations for DSH deployments that run the
Superagent executor (`dsh-superagent`).

The Superagent creates one Host workspace per executor ticket under
`<dsh-home>/state/superagent[-<profile>]/work/<ticket-slug>`. That is correct for
isolation, but it floods the workspace sidebar with short-lived worker entries.
This repository collects small, reviewable patches that make the workspace UI
behave well when an executor is running.

## Patches

| Patch | Target | Behavior |
|---|---|---|
| [`20261104-workspace-subagent-filter`](patches/20261104-workspace-subagent-filter/) | `@deepseek-ai/dsh-client-ui-workspace@0.2.1-rc.5` | Adds a **筛选子代理** filter: hide executor workspaces (default), show all, or show only them |

## Apply

```sh
# profile dir is the DSH profile that serves the web UI, e.g. ~/.dsh/profiles/web
./scripts/apply.sh ~/.dsh/profiles/web
```

Then refresh the page (`Ctrl+Shift+R`). If the menu does not change, the web
shell cached the client bundle; restart `dsh-web`.

## Rollback

```sh
./scripts/rollback.sh ~/.dsh/profiles/web
```

The scripts back up `lib/client.js` next to the target before patching.

## Compatibility

- `@deepseek-ai/dsh-client-ui-workspace@0.2.1-rc.5` (built bundle `lib/client.js`)
- The patch is against the **bundle**, because the TypeScript source is not part
  of a DSH profile install. A proper upstream change belongs in the DSH client UI
  package; this repository is the downstream home until then.
- Upgrading the package overwrites the patch; re-apply after upgrades.

## Limitations

- Search-result session rows are not filtered; the sidebar list and flat list are.
- Detection is path-based (`/.dsh/state/superagent[-<profile>]/work/`). If a
  future profile changes its state layout, update the regex.
- The patch is version-specific; re-generate against a new bundle when upgrading.

## Roadmap

- Filter subagent sessions in search results.
- A persistent "Subagents" section instead of a filter-only view.
- Optional pinning/grouping of long-lived executor sessions.

## License

MIT + NO CLAUDE License (MITNC-1.0). See [LICENSE](LICENSE).
