# Standards de Développement

Instructions projet communes à Cursor, Claude Code et Codex — source canonique : [hachache/cursorrules](https://github.com/hachache/cursorrules). Les consignes globales (langue, commits, attribution, méthode) sont dans `~/.codex/AGENTS.md`.

## Comportement

- Documentation technique : suivre la langue du projet.
- **Proposer des refactorings** si le code viole les standards.

## Règles (`rules/*.mdc`)

- Toujours appliquées : `gitignore-protection`, `global-standards`, `security-standards`. `ansible-standards` selon ses `globs`.
- Cursor les charge nativement. Claude Code en reçoit des copies dans `.claude/rules`, avec des `paths` identiques aux `globs`. Codex les lit lui-même dans `.cursor/rules/` quand elles s'appliquent.
- `git-commits` ne concerne que Cursor : Claude Code et Codex ont la convention de commit dans `~/.codex/AGENTS.md`.
- Une règle ne contient que ce que le modèle ne ferait pas de lui-même : conventions de l'environnement, chemins, scripts, choix imposés. Pas de cours générique sur un langage.
- Modifier les règles et les sous-agents (`agents/*.md`) ici, jamais leurs copies.
