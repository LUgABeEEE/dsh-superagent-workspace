# Design: workspace subagent filter

## Problem

The Superagent executor runs each ticket in its own Host workspace:

```
<dsh-home>/state/superagent[-<profile>]/work/<ticket-slug>
```

The workspace browser already hides sessions whose `origin === "subagent"`, but
these executor workers are separate Host workspaces, so they still appear as
ordinary groups. After a few tickets the sidebar is mostly worker workspaces.

## Change

Add a second visibility axis next to the archived filter.

### Store

`createWorkspaceViewStore()` gains:

```js
subagentFilter: "default"   // default | show | only
setSubagentFilter(d, filter)
```

Persisted in the existing `dsh.workspace.view.v5` store; old state defaults to
`"default"`.

### Detection

```js
function isSubagentCwd(cwd) {
  return typeof cwd === "string" &&
    /\/\.dsh\/state\/superagent(?:-[^/]+)?\/work(?:\/|$)/.test(cwd);
}
function subagentVisible(cwd, filter) {
  const is = isSubagentCwd(cwd);
  if (filter === "only") return is;
  if (filter === "show") return true;
  return !is;
}
```

The regex covers both the isolated `sau` instance (`state/superagent/work/...`)
and the todo instance (`state/superagent-todo/work/...`). Main Superagent
sessions live at `state/superagent[-<profile>]` without `/work/`, so they stay
visible.

### List projection

- `groupByWorkspace(...)` skips a workspace group when
  `!subagentVisible(workspace.path, subagentFilter)`.
- `deriveFlat(...)` skips a session when
  `!subagentVisible(session.cwd, subagentFilter)`.
- `rowState` carries `subagentFilter` so both projections share the choice.

### Menu

`ViewOptionsMenu` gains a **筛选子代理** section with three options, mirroring
the archived filter:

| id | behavior |
|---|---|
| `hide-subagents` | hide executor workspaces (default) |
| `show-subagents` | show everything |
| `only-subagents` | only executor workspaces |

Locale keys: `viewOptions.hideSubagents`, `viewOptions.showSubagents`,
`viewOptions.onlySubagents`, `filterBy.subagent`.

## Why a bundle patch

A DSH profile install ships the built `lib/client.js`; the TypeScript source is
not present. The patch is therefore a diff against that bundle. It is
version-specific: re-generate against a new bundle when upgrading
`@deepseek-ai/dsh-client-ui-workspace`.

## Upstream

The proper fix belongs in the DSH client UI package. Until it lands, this
repository is the downstream home. A future upstream change should:

1. add the same store field and menu section,
2. filter search results too,
3. consider a persistent "Subagents" section instead of a filter-only view.

## Verification

1. `./scripts/apply.sh ~/.dsh/profiles/web`
2. Refresh the page.
3. Open the workspace filter menu: **筛选子代理** shows three options.
4. Default: executor workspaces are gone; the main Superagent session remains.
5. **仅显示子代理**: only executor workspaces are shown.
6. `./scripts/rollback.sh ~/.dsh/profiles/web` restores the original bundle.
