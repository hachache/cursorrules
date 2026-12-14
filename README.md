# cursorrules

Configuration Cursor portable : **rules**, **subagents**, **AGENTS.md** — une source, n'importe quelle machine.

Repo : [github.com/hachache/cursorrules](https://github.com/hachache/cursorrules)

## Structure

```
cursorrules/
├── AGENTS.md                 # Instructions agent (workspace)
├── install.sh                # Symlinks agents + rules + AGENTS.md
├── README.md
├── rules/                    # → <workspace>/.cursor/rules/
│   ├── global-standards.mdc       (alwaysApply)
│   ├── security-standards.mdc     (alwaysApply)
│   ├── gitignore-protection.mdc   (alwaysApply)
│   ├── git-commits.mdc            (alwaysApply)
│   └── ansible-standards.mdc      (globs Ansible)
└── agents/                   # → ~/.cursor/agents/ (user-level)
    ├── shell-specialist.md
    ├── ansible-specialist.md
    ├── design-specialist.md
    └── …
```

## Installation (nouvelle machine)

```bash
git clone git@github.com:hachache/cursorrules.git ~/cursorrules
cd ~/cursorrules
chmod +x install.sh verify.sh uninstall.sh
./install.sh                    # défaut : ~/Documents
./install.sh ~/projects/mon-app # autre workspace
DRY_RUN=1 ./install.sh          # dry-run sans rien modifier
```

Le script crée des symlinks :

| Cible | Source |
|-------|--------|
| `~/.cursor/agents/` | `~/cursorrules/agents/` |
| `<workspace>/.cursor/rules/` | `~/cursorrules/rules/` |
| `<workspace>/AGENTS.md` | `~/cursorrules/AGENTS.md` |

Tout fichier existant non-symlink à la cible est sauvegardé dans `~/.cursor/.cursorrules-backup-<timestamp>/`. Idempotent : relancer le script ne casse rien.

## Vérification

```bash
./verify.sh                     # par défaut ~/Documents
./verify.sh ~/projects/mon-app
```

Sortie attendue : `All checks passed.`

## Désinstallation

```bash
./uninstall.sh                  # retire uniquement les symlinks pointant vers ce repo
```

## Mise à jour

```bash
cd ~/cursorrules && git pull
```

Les symlinks pointent vers le repo — un `git pull` suffit. Redémarrer Cursor pour recharger les rules.

## Claude Code et Codex

`~/.agents/bin/sync-ai-tools.sh`, lancé au démarrage de chaque session Claude Code, diffuse le reste :

- liens vers `agents/` dans `~/.claude/agents` et rôles générés dans `~/.codex/agents` ;
- copies des rules dans `<workspace>/.claude/rules` (Claude Code ignore les rules en lien symbolique), sauf `git-commits`, propre à Cursor ; les copies dont la source a disparu sont supprimées ;
- copie de `AGENTS.md` en `<workspace>/.claude/rules/project-agents.md`.

Modifier les agents et les rules ici uniquement.

Les consignes globales de `~/.codex/AGENTS.md` (langue, commits, attribution, Infra DS, Jira) ne sont pas dans ce dépôt. Claude Code les importe par `~/.claude/CLAUDE.md`, Codex les lit nativement, et Cursor les reçoit par le hook `sessionStart` de `~/.cursor/hooks.json` (`~/.agents/bin/cursor-context.py`). Cursor ignore un contexte de plus de 10 000 caractères : au-delà, le script injecte un renvoi au fichier, ou le découpe avec `--part=N/M`.

## Subagents

shell, docker, ansible, terraform, aws, security-auditor, python, react, vite, tailwind, design-specialist, devops-expert, monitoring-specialist, planner.

Aucun modèle n'est imposé : ne pas ajouter de champ `model`, l'outil choisit.

## Rules — alwaysApply

Ces rules sont injectées à **chaque** session Cursor (mécanisme fiable) :

- `global-standards.mdc` — conventions du projet d'abord, erreurs explicites, automatisations relançables
- `security-standards.mdc` — comportement sécurisé de l'agent, choix techniques imposés, contrôles automatiques
- `gitignore-protection.mdc` — vérification avant commit des fichiers sensibles / artefacts IA
- `git-commits.mdc` — Conventional Commits anglais (`type(scope): subject`)

`ansible-standards.mdc` s'active via ses `globs` (playbooks, rôles, inventaires).

Une rule ne contient que ce que le modèle ne ferait pas de lui-même : conventions de l'environnement, chemins, scripts, choix imposés. Les bonnes pratiques génériques d'un langage n'y ont pas leur place ; préférer un linter ou un hook quand c'est vérifiable.

## AGENTS.md vs rules

| Fichier | Rôle | Fiabilité injection |
|---------|------|---------------------|
| `rules/*.mdc` avec `alwaysApply: true` | Standards code, sécurité, commits | **Garanti** |
| `AGENTS.md` | Vue d'ensemble, doc humaine + agent | Variable selon version Cursor |

Si `AGENTS.md` n'est pas injecté : `@AGENTS.md` en début de chat.

## Ajouter une rule

```bash
# Dans ~/cursorrules/rules/
cat > ma-rule.mdc <<'EOF'
---
description: Ma règle
globs: "**/*.go"
alwaysApply: false
---
# Contenu…
EOF
git add rules/ma-rule.mdc && git commit -m "feat(rules): add Go deployment conventions" && git push
```

## Ajouter un subagent

Créer `~/cursorrules/agents/mon-specialist.md` :

```markdown
---
name: mon-specialist
description: Expert … Use proactively for …
---

# Prompt système…
```

Ne pas ajouter de champ `model`. Puis : `git add agents/mon-specialist.md && git commit -m "feat(agents): add mon-specialist" && git push`.

## Troubleshooting

| Symptôme | Solution |
|----------|----------|
| `AGENTS.md` pas injecté dans le chat | Démarrer le chat avec `@AGENTS.md` |
| Subagent utilise un modèle inattendu | Normal : aucun modèle n'est imposé, Cursor choisit |
| Symlinks cassés après déplacement du repo | Relancer `./install.sh` (idempotent) |
| Vérifier les rules actives en session | Demander à l'agent : « liste tous les `always_applied_workspace_rule` par nom » |

## Licence

MIT — voir [LICENSE](./LICENSE).
