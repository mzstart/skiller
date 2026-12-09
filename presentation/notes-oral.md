# Notes pour l'oral — Présentation de **Skiller**

- **Support visuel** : `slides.html` (14 slides autonomes à ouvrir dans le navigateur — raccourcis : `←/→`, `Espace` ou `Entrée` pour avancer, `F` plein écran, `G` plan des slides, `S` ou `N` pour les antisèches intégrées, `Ctrl+P` pour export PDF propre).
- **Durée cible** : **15 à 20 minutes** de présentation cool + **5 min de démo live** + questions/discussion.
- **Ton** : entre potes devs — direct, concret, zéro bullshit corporate, avec un peu d'autodérision sur le « vibe-coding ».

---

## Fil conducteur (slide par slide) + 3 Q&R anticipées par page

---

### Slide 1 — Skiller 🔥 *(~1 min)*
**Objectif** : poser le contexte en 30 secondes et donner envie d'écouter la suite.

> « Je voulais vous montrer un projet perso que j'utilise maintenant tous les jours avec mes agents de code — Claude Code, Antigravity ou Gemini CLI.
> En une phrase : **Skiller**, c'est un workflow en pur Markdown + Git qui apprend à un agent IA à bosser comme un vrai dev : il réfléchit avant, code par petites tranches testées, et prouve que ça marche avant d'ouvrir une PR. Ça dure ~15 min, plus une démo live si ça vous chauffe. »

**Questions probables sur cette slide :**
1. **« C'est un outil/CLI que t'as codé en Python/TS ou juste des prompts ? »**
   > Ni un CLI lourd ni un simple prompt unique : ce sont 10 *Agent Skills* en Markdown structuré, avec des templates, des règles partagées et une machine à états stockée dans Git (`state.yaml`). Zéro binaire à maintenir, juste 70 lignes de bash pour les symlinks.
2. **« Ça marche sur quel langage / quelle stack ? »**
   > N'importe laquelle — TypeScript, Rust, Python, PHP, Go… Skiller ne présuppose aucun langage : à l'init, il détecte et enregistre tes vraies commandes (`test`, `lint`, `typecheck`, `build`) dans `.skiller/config.yaml`.
3. **« C'est open-source ou perso ? »**
   > C'est mon repo perso `skiller`, conçu dès le départ pour rester générique et partageable (d'ailleurs `/skiller-retro` interdit explicitement de mettre des noms de projets ou chemins internes dans les skills).

---

### Slide 2 — Pourquoi le vibe-coding dérape *(~1 min 30)*
**Objectif** : créer la complicité immédiate — tout le monde a déjà vécu ces 4 murs.

> « On a tous testé les agents de code. Sur un petit script de 50 lignes, c'est bluffant. Dès que tu touches à un vrai repo, tu te prends toujours les mêmes 4 murs :
> 1. **Il devine au lieu de demander** : tu lui donnes un truc un peu vague, il pond 400 lignes sur la mauvaise hypothèse.
> 2. **Le "tout passe, promis"** : il te dit que tout est vert alors qu'il n'a pas lancé les tests, ou pire, il a modifié une assertion pour faire taire le test. *(Demandez autour de la table qui a déjà vécu celui-là !)*
> 3. **Le diff qui déborde** : tu veux un fix sur 2 fichiers, il te refactorise 9 fichiers bonus au passage.
> 4. **La mémoire de poisson rouge** : tu fermes la session, le lendemain plus personne ne sait où on en était et la doc est périmée. »

**Questions probables sur cette slide :**
1. **« Mais avec les derniers modèles (Opus / Sonnet / Gemini récents), ces problèmes disparaissent pas tout seuls ? »**
   > Ils diminuent sur des tâches courtes, mais dès qu'une tâche touche plusieurs fichiers ou dure plus d'une session, le modèle reste optimiste par nature : il veut finir vite, donc il comble les blancs par des hypothèses et a tendance à « lisser » les erreurs si rien ne l'oblige à prouver.
2. **« Le coup du test modifié pour passer au vert, ça arrive vraiment encore ? »**
   > Oui, surtout sur du refactor ou quand un test échoue après un gros edit : l'agent suppose que « le test est obsolète » au lieu de se demander s'il a cassé un comportement. C'est exactement pour ça que Skiller gèle les assertions en mode refactor.
3. **« Pourquoi le contexte qui sature pose problème si les fenêtres font 200k–1M tokens ? »**
   > Plus la conversation est longue, plus le modèle perd en précision sur les consignes du début (« lost in the middle ») et traîne des essais ratés dans son historique. Repartir avec un état propre sur disque (`state.yaml` + specs) bat toujours un fil de chat kilométrique.

---

### Slide 3 — L'intuition : le cadre plutôt que la magie *(~1 min)*
**Objectif** : marquer un temps d'arrêt clair avant de plonger dans les inspirations.

> « Le point de départ est super simple : **le problème, ce n'est pas le modèle — c'est qu'on le fait bosser sans aucun process**.
> Un junior brillant sans cadre fait n'importe quoi. Avec un vrai cadre d'ingénierie — comprendre avant de coder, écrire ce qu'on va faire, tester, se faire relire — il devient redoutable.
> Concrètement, Skiller c'est juste **10 skills** en Markdown, **6 playbooks** adaptés au risque, et **0 serveur** à héberger. »

**Questions probables sur cette slide :**
1. **« Pourquoi pas juste un bon `CLAUDE.md` ou un gros system prompt ? »**
   > Un `CLAUDE.md` donne des règles statiques (stack, conventions, commandes), mais pas un **workflow à états** : il ne route pas selon le type de tâche, n'impose pas de pauses humaines, ne gère pas de reprise entre sessions ni de double review. Skiller s'appuie sur `AGENTS.md` / `CLAUDE.md` — les deux se complètent.
2. **« Est-ce que l'agent respecte vraiment des instructions en Markdown ? Il peut pas juste les ignorer ? »**
   > Un bon modèle suit très bien des skills courtes, chargées à la demande (pas un pavé de 1000 lignes d'un coup), surtout quand les étapes s'appuient sur des preuves vérifiables : fichier `evidence.md`, `git status`, matrice de traçabilité et checkpoints humains (Gates).
3. **« Ça te ralentit pas trop d'avoir un process complet ? »**
   > Au début tu passes 2 minutes de plus à valider le plan, mais tu gagnes des heures en évitant les allers-retours « non c'est pas du tout ce que je voulais » et les régressions silencieuses. Et pour les petits trucs, il y a `quickfix` sans cérémonie.

---

### Slide 4 — Les 3 références : pstack, OpenSpec & Matt Pocock *(~1 min 30)*
**Objectif** : expliquer simplement ce que sont ces 3 références à des potes devs qui ne les connaissent pas forcément, et montrer leurs limites pris séparément.

> « Avant de vous montrer comment Skiller marche, un mot rapide sur les **3 approches** dont je me suis inspiré dans la communauté *agentic engineering* :
> - **pstack** (de *poteto*) : un pack de skills très pragmatiques pour agents de code, obsédé par le terrain — lire le code réel avant d'agir, faire le diff minimal, et prouver par de vraies commandes que ça passe.
> - **OpenSpec** : une approche *spec-driven* 100 % dans Git, sans outil externe — les specs vivent en Markdown à côté du code, et chaque ticket travaille dans un dossier isolé avant d'être fusionné et archivé.
> - **La méthode Matt Pocock** : des pratiques de craft logiciel appliquées aux agents IA — clarifier l'intention par interview avant de coder, découper en tranches verticales en TDD strict, tenir un glossaire métier et sortir des PRs courtes.
>
> Chacun est excellent sur son axe… mais pris seul, chacun a un angle mort. C'est là que Skiller arrive. »

**Questions probables sur cette slide :**
1. **« C'est qui poteto et Matt Pocock ? »**
   > *poteto* est une ingénieure staff (ex-Airbnb / X / open-source) connue pour ses workflows agentiques très concrets (`pstack`). *Matt Pocock* est très connu dans l'écosystème TypeScript (`Total TypeScript`) et partage beaucoup de méthodes de dev assisté par IA orientées TDD, tranches verticales et specs.
2. **« OpenSpec, c'est un vrai outil à installer ou juste une convention ? »**
   > C'est une approche / outillage léger autour de dossiers `specs/` + `changes/` en Markdown dans le repo. Dans Skiller, je n'ai pas eu besoin de dépendance externe : j'ai repris directement le format de dossiers, de delta specs et de cycle de vie en pur Markdown + Git.
3. **« Est-ce que d'autres frameworks du genre existent (BMAD, Spec-Kit, Superpowers…) ? »**
   > Oui, tout un écosystème pousse dans le même sens (*spec-driven agentic engineering*). L'intérêt de monter mon propre set de skills léger, c'est d'avoir exactement les garde-fous dont j'ai besoin au quotidien sans 40 fichiers de cérémonie inutile.

---

### Slide 5 — Ce qu'on a pris de chacun pour construire Skiller *(~1 min 30)*
**Objectif** : montrer concrètement l'assemblage — chaque brique vient d'un besoin précis.

> « Et voilà exactement ce que j'ai pioché dans chaque approche :
> - De **pstack** : le routeur unique `/skiller`, les playbooks par tâche, le *Laziness Protocol*, *Prove It Works*, l'exploration `trace`/`why` et les contrats d'archi avant de coder.
> - D'**OpenSpec** : les specs vivantes `.skiller/specs/`, les dossiers isolés `.skiller/changes/<slug>/`, les delta specs `REQ-*` + `Given/When/Then`, `state.yaml` pour la reprise, et le cycle `sync → archive`.
> - De **Matt Pocock** : le verrouillage d'intention (*Grill + Gate 1*), les tranches verticales, le TDD strict, la double review parallèle, `GLOSSARY.md`, les ADRs et la PR relisable en moins de 60 secondes.
>
> Et j'y ai ajouté mon 10ᵉ skill maison, **`/skiller-retro`**, qui analyse ce qui a coincé pour améliorer le process au fil de l'eau — uniquement avec ton accord. »

**Questions probables sur cette slide :**
1. **« Pourquoi avoir assemblé les 3 plutôt que d'en choisir un seul ? »**
   > Parce que les trois se verrouillent mutuellement : les specs d'OpenSpec sans *Prove It Works* de pstack peuvent mentir ; *Prove It Works* sans les *vertical slices* et le *Grill* de Matt Pocock te livre un truc qui marche… mais pas ce que tu voulais.
2. **« À quoi sert vraiment `GLOSSARY.md` ? C'est pas de la paperasse ? »**
   > C'est un mini tableau `Terme métier (FR) -> Identifiant code (EN)`. Ça évite que la spec parle de « relevé » pendant que le code crée `Statement`, `Report` et `SalesFile` dans 3 fichiers différents. L'agent le lit avant d'explorer et avant de coder.
3. **« Est-ce que `/skiller-retro` tourne automatiquement après chaque ticket ? »**
   > Non, jamais sans demander ! À la fin de `/skiller-pr`, Skiller le propose en une ligne *uniquement* s'il y a eu de la friction (un `FAIL` avant de passer, plus d'une passe de review, une reclassification ou un rejet à Gate 2).

---

### Slide 6 — Sous le capot : 100% repo-first & multi-outils *(~2 min)*
**Objectif** : rassurer sur la simplicité technique (zéro infra) et lâcher l'astuce du Mode Local.

> « Techniquement, rien de magique : tout vit dans ton repo en Markdown et YAML, et un script `install.sh` de 70 lignes symlinke les 10 skills dans `~/.agents/skills`, Claude Code, Antigravity et Gemini CLI.
>
> Quand tu lances `/skiller-init`, ça crée `AGENTS.md` (avec un bridge `CLAUDE.md` → `@AGENTS.md`), `GLOSSARY.md`, `docs/adr/` et `.skiller/`.
>
> Deux détails que j'adore :
> - **Le Mode Local** : sur un repo d'équipe où personne n'utilise Skiller, tu ajoutes `.skiller/` dans `.git/info/exclude`. Tu profites de tout le workflow chez toi sans rien imposer ni committer, et tes collègues ne voient que du code propre !
> - **Règle brownfield** : sur un vieux projet, `/skiller-init` ne génère jamais de fausses specs pour tout le legacy — elles poussent incrémentalement. Et il exécute vraiment tes commandes de test pour éviter les "pass vides". »

**Questions probables sur cette slide :**
1. **« Mes collègues vont râler si je pollue le repo avec `.skiller/` et `AGENTS.md`… »**
   > C'est exactement pour ça que le **Mode Local** existe : `.git/info/exclude` n'est jamais versionné (contrairement au `.gitignore`) et s'applique même à tous tes worktrees. Tu gardes tout Skiller en local et tu ne commites que ton code et tes tests.
2. **« Ça marche aussi avec Cursor, Codex ou d'autres outils ? »**
   > `./install.sh` symlinke aussi dans `~/.agents/skills/`, qui est devenu le standard cross-tool repris par de plus en plus d'agents. Et comme tout est en Markdown pur, il suffit d'un symlink supplémentaire si un outil lit un autre dossier.
3. **« C'est quoi un "pass vide" à `/skiller-init` ? »**
   > Un piège classique : une commande de lint ou de test qui sort avec `exit 0` sans avoir rien vérifié (par exemple 0 test trouvé, ou un linter qui liste les fichiers via `git` dans un conteneur qui ne voit pas `.git`). `/skiller-init` rejette un `exit 0` si la sortie ne prouve pas un travail réel.

---

### Slide 7 — Un routeur `/skiller` et 6 playbooks *(~2 min)*
**Objectif** : répondre d'avance à l'objection « c'est pas trop lourd pour un petit truc ? ».

> « Pas besoin de retenir 10 commandes : tu tapes `/skiller` suivi de ta demande en langage naturel — ou `/skiller` tout seul pour reprendre un travail en cours grâce à `state.yaml`.
>
> Le routeur choisit l'un des **6 playbooks** selon le vrai poids de la tâche :
> - `quickfix` : voie express, ≤ 3 fichiers, 0 question, mais vérif *Prove It Works* obligatoire.
> - `bugfix` : on **reproduit le bug avant de toucher au code**, puis test rouge et fix minimal.
> - `feature` : le pipeline complet.
> - `refactor` : comportement strictement inchangé — assertions existantes gelées.
> - `migration` : contrat de parité + tests Golden + migration Strangler incrémentale.
> - `discovery` : étude / benchmark avec **zéro edit en prod**, juste un `report.md` sourcé.
>
> Et si le routeur s'est trompé (ton `quickfix` déborde sur 5 fichiers ou change une API), Skiller **stoppe et promeut** vers le bon playbook sans perdre ton diff. »

**Questions probables sur cette slide :**
1. **« Et si le routeur se trompe de playbook au départ ? »**
   > Il annonce toujours son choix en 1–2 lignes avant de démarrer, donc tu peux le corriger direct (`/skiller bugfix ...`). Et en cours de route, les règles de reclassification détectent les dépassements (ex. `quickfix` > 3 fichiers ou `refactor` qui casse une assertion) et promeuvent proprement.
2. **« Que se passe-t-il si je travaille sur plusieurs tâches en parallèle ? »**
   > Chaque changement a son dossier `.skiller/changes/<slug>/state.yaml` et sa branche dédiée. Si tu tapes `/skiller` sans argument et qu'il y a plusieurs changements actifs, il liste leur `slug`, playbook, phase et date, et te demande lequel reprendre.
3. **« Pourquoi interdire au playbook `discovery` de se transformer en branche de code ? »**
   > Parce qu'un spike a du code jetable et des hypothèses exploratoires. Skiller t'oblige à archiver le `report.md` proprement, puis à ouvrir une *nouvelle* branche propre (`feat/` ou `migrate/`) qui référence le rapport.

---

### Slide 8 — Le cycle complet d'une feature *(~1 min 30)*
**Objectif** : donner la carte mentale globale avant de zoomer sur les garde-fous.

> « Voilà le cycle complet d'une feature en 10 étapes.
> Le truc à remarquer : il n'y a que **deux feux rouges humains** :
> - **Gate 1** : tu valides la spec, le design et les tranches *avant* qu'une seule ligne de code soit écrite.
> - **Gate 2** : tu valides la review et les preuves avant d'archiver.
>
> **L'humain garde la main sur le quoi, l'IA s'occupe du comment.** Et si tu veux laisser dérouler après Gate 1, tu passes juste `--auto`. »

**Questions probables sur cette slide :**
1. **« En mode `--auto`, qu'est-ce qui peut encore arrêter l'agent ? »**
   > Tout ce qui est risqué : Gate 1 n'est **jamais** skippé, un échec au bout de 3 essais sur une slice stoppe, un souci persistant après 2 tours de review stoppe, et **tout conflit de merge Git** à `/skiller-archive` stoppe immédiatement même en `--auto`.
2. **« Et si je rejette à Gate 2 parce que le résultat ne me convient pas ? »**
   > Skiller distingue deux cas : si c'est juste un ajustement d'implémentation, il rouvre une slice et repart en `build` ; si c'est le scope ou les besoins qui ont changé, il repasse en `spec` avec `gate1_approved: false` pour re-valider le contrat.
3. **« Est-ce qu'on est obligé de tout passer par `/skiller`, ou on peut appeler un skill seul ? »**
   > Les helpers `/skiller-explore`, `/skiller-grill`, `/skiller-review --drift` et `/skiller-retro` s'utilisent super bien en standalone ! En revanche les phases de livraison (`spec`, `build`, `archive`, `pr`) sont protégées contre le déclenchement accidentel (`disable-model-invocation: true`).

---

### Slide 9 — Garde-fou n° 1 : Explore, Grill & Specs *(~2 min)*
**Objectif** : rendre le `/skiller-grill` ultra concret grâce à la carte d'exemple.

> « Premier garde-fou, et celui qui évite 80% des bugs : on verrouille l'intention **avant** d'écrire la moindre ligne.
> 1. `/skiller-explore` est 100% lecture seule (`trace` des appelants/contrats + `why` via `git blame`), en citant `fichier:ligne`.
> 2. `/skiller-grill` te présente d'abord **un brouillon complet**, chaque point sourcé (ta demande, le code, ou une hypothèse), puis pose **au plus 3 questions groupées** dans un seul message — regardez l'exemple à droite : 2 à 4 options, une recommandation appuyée sur le code qu'il vient d'explorer (`export.py:42`). Tu corriges le brouillon ou tu réponds juste *"ok"*, et c'est plafonné en tours par playbook.
> 3. Les delta specs utilisent une règle bilingue maligne : mots-clés en anglais (`ADDED`, `REQ-*`, `SHALL`, `Given/When/Then`) pour rester propres et parsables, prose en français.
> 4. Dès que tu dis go à **Gate 1**, l'issue GitHub est créée (si activé), la branche est ouverte et la spec est commitée. »

**Questions probables sur cette slide :**
1. **« Ça fait encore beaucoup de questions sur une feature, non ? »**
   > Au plus 2 tours et 6 questions, et c'est un **plafond**, pas un quota ! Tout le reste est déjà tranché dans le brouillon, visible et corrigeable : l'agent ne demande que ce qui change le périmètre ou la structure. Comme `/skiller-explore` a déjà lu le code, les ADRs et les specs, c'est souvent 0 à 3 questions. Et à tout moment tu peux répondre « ok ».
2. **« Et si je n'utilise pas GitHub (GitLab, Bitbucket, repo local) ? »**
   > Dans `.skiller/config.yaml`, `github.enabled` et `github.issues` sont configurables — si c'est `false` (ou si `gh` n'est pas installé/authentifié), Skiller ne bloque jamais : il logue `GITHUB-ISSUE: skipped` et continue normalement.
3. **« Pourquoi garder les mots-clés en anglais dans les specs si on parle en français ? »**
   > Pour que tous les skills et les outils de recherche/parsing (et les différents LLMs) reconnaissent de façon fiable `ADDED`, `MODIFIED`, `REQ-*`, `SHALL`, `Given/When/Then` sans variantes de traduction, tout en te laissant lire et discuter confortablement en français.

---

### Slide 10 — Garde-fou n° 2 : Tranches verticales, Subagents & TDD *(~2 min)*
**Objectif** : expliquer l'isolation par subagent frais et le TDD réaliste.

> « Deuxième garde-fou : on ne code pas tout d'un bloc. On avance **tranche verticale par tranche verticale** (`SLICE-01..NN`), chacune fonctionnelle de bout en bout, avec 1 commit atomique par tranche.
>
> Chaque tranche part dans un **sous-agent tout neuf** qui ne reçoit qu'un *Slice Brief* chirurgical : objectif, `REQ-*`, interfaces, `Allowed Files`. Zéro pollution du contexte des étapes d'avant ! (Et si l'outil n'a pas de subagents, bascule propre en séquentiel.)
>
> Côté TDD, 4 modes adaptés au terrain :
> - Classique (*Red → Green → Refactor*) pour features/bugfixes.
> - `characterize` sur du legacy : vert sur l'existant + **vacuity check** (l'agent casse une valeur pour prouver que le test peut vraiment échouer !).
> - `invariant` pour les refactors : *Green → Refactor → Green* avec **gel des assertions**.
> - `escape-hatch` assumé pour du pur CSS/infra, justifié dans `design.md` + preuve alternative obligatoire. »

**Questions probables sur cette slide :**
1. **« Lancer un sous-agent par tranche, ça consomme pas une blinde de tokens ? »**
   > C'est souvent **l'inverse** : un agent principal qui traîne 80k tokens d'exploration + 4 slices ratées paie ce contexte à chaque tour. Un sous-agent frais ne reçoit que son petit *Slice Brief* ciblé, résout sa tranche proprement en quelques tours, et évite les boucles coûteuses.
2. **« Pourquoi exécuter les slices en séquentiel et pas toutes en parallèle ? »**
   > Pour éviter les conflits d'édition entre tranches qui touchent les mêmes modules et garantir que chaque commit repose sur un état testé et vert. La parallélisation, Skiller la réserve à la **Dual Review** qui est 100% lecture seule.
3. **« C'est quoi exactement le *vacuity check* sur les tests de caractérisation ? »**
   > Sur du code legacy, un test de caractérisation doit passer au vert immédiatement — donc tu n'as pas d'étape Red pour prouver qu'il teste vraiment quelque chose. Pour vérifier qu'il n'est pas bidon, l'agent modifie temporairement une valeur attendue, vérifie que le test échoue bien, annule la modif, et logue les deux runs dans `evidence.md`.

---

### Slide 11 — Garde-fou n° 3 : Prove It Works & 4 verrous *(~2 min)*
**Objectif** : la slide « déclic » pour les devs sceptiques.

> « Troisième garde-fou, et celui qui fait toute la différence : **« ça marche » ne suffit jamais**.
> 1. **Laziness Protocol** : pas de zèle, le coordinateur vérifie `git diff --name-only` contre les `Allowed Files`.
> 2. **Prove It Works (`evidence.md`)** : le coordinateur **ne croit jamais** un sous-agent sur parole. Il relance lui-même test/lint/typecheck/build et consigne **PASS et FAIL** avec la commande exacte verbatim — tu peux copier-coller et rejouer.
> 3. **Boucles bornées** : max 3 essais par tranche, max 2 passes de review. Si ça coince encore, il s'arrête et t'escalade le diagnostic exact au lieu de brûler des tokens en boucle.
> 4. **Git Guardrails** : jamais de commit direct sur `main`, staging explicite, jamais de `git push` ou `reset --hard` sans ordre explicite. »

**Questions probables sur cette slide :**
1. **« Si le sous-agent a déjà fait tourner les tests, pourquoi le coordinateur les relance encore une fois ? »**
   > Séparation des rôles ! Le sous-agent peut avoir filtré un seul test, oublié le typecheck, ou mal rapporté un warning. Que le coordinateur ré-exécute lui-même la commande réelle dans le workspace élimine 99% des « faux verts ».
2. **« Pourquoi garder aussi les `FAIL` dans `evidence.md` au lieu de ne garder que le vert final ? »**
   > Deux raisons : d'abord ça prouve que l'étape Red du TDD a vraiment eu lieu, et ensuite c'est la matière première de `/skiller-retro` pour repérer quelles tranches ont galéré et pourquoi.
3. **« Que se passe-t-il si une slice échoue 3 fois et escalade ? Tout est perdu ? »**
   > Rien n'est perdu : les tranches précédentes sont déjà commitées proprement, `state.yaml` garde le compteur exact (`slice_attempts: 3`) et `evidence.md` contient les 3 erreurs observées. Tu corriges ou tu réorientes, puis `/skiller` reprend exactement sur cette slice.

---

### Slide 12 — Garde-fou n° 4 : Dual Review, Archive, PR & Retro *(~2 min)*
**Objectif** : montrer la boucle fermée (doc toujours à jour + workflow auto-apprenant).

> « Une fois toutes les tranches vertes :
> 1. **`/skiller-review`** lance **2 relecteurs read-only en parallèle** sur deux questions simples :
>    - **Reviewer A** : *« A-t-on fait ce qui était demandé ? »* (`REQ-*` → test → `evidence.md`)
>    - **Reviewer B** : *« Est-ce que c'est bien fait ? »* (qualité, glossaire, code mort, zèle)
>    - Plus `/skiller-review --drift` pour traquer les specs qui ont dérivé par rapport au code.
> 2. **`/skiller-archive`** tourne **sur la branche avant la PR** : merge `base_branch` (stop net si conflit), anti-collision d'IDs `REQ-*`, fusion dans `.skiller/specs/`, `git mv` vers `.skiller/archive/`. **Le code et la doc à jour voyagent dans la même PR.**
> 3. **`/skiller-pr`** génère une PR relisable en moins de 60 secondes avec les vraies preuves et `Closes #N`.
> 4. **`/skiller-retro`** mine les frictions réelles et propose des diffs séparés pour `AGENTS.md` (projet) ou pour les skills Skiller (universel). »

**Questions probables sur cette slide :**
1. **« Pourquoi `git merge` plutôt que `git rebase` au moment de `/skiller-archive` ? »**
   > Parce que `rebase` réécrit l'historique (ce qui casse la branche si elle a déjà été poussée et oblige un force-push) et multiplie les conflits commit par commit. `merge` est non destructif, préserve l'historique des slices, et si le merge ramène de nouveaux commits, Skiller relance toute la suite (`POST-SYNC`).
2. **« Est-ce que la double review IA remplace la review humaine ? »**
   > Non, elle la **pré-mâche** ! Elle élimine les oublis bêtes (spec oubliée, code mort, naming hors glossaire, test manquant) pour que le relecteur humain passe ses 60 secondes sur le design et les choix métier plutôt que sur la plomberie.
3. **« Comment `/skiller-review --drift` sait si le code a dérivé des specs ? »**
   > Il lit les specs vivantes dans `.skiller/specs/`, regarde les commits récents et le code/tests réels, puis classe les écarts en 3 catégories : **Missing** (REQ sans code/test), **Diverged** (code qui contredit un `Given/When/Then`), et **Undocumented** (nouveau comportement ajouté hors Skiller).

---

### Slide 13 — Retour d'expérience & Dogfooding réel *(~2 min)*
**Objectif** : prouver que ça tourne en vrai avec une anecdote concrète irréfutable, et amener la démo.

> « Et la preuve que la boucle marche vraiment : sur mon projet compagnon **`skiller-worldmap`** (5 changes archivés, 17 `REQ` vivantes, 26 Ko de specs), Reviewer A a bloqué une slice en `REVIEW-1` parce que l'agent avait abrégé une commande en `<yaml assertion>` dans `evidence.md`.
>
> Juste après, j'ai lancé `/skiller-retro` : il a miné cette boucle `REVIEW-1 → REVIEW-2`, et m'a proposé 2 diffs directement dans le repo `skiller` (`skiller-core.md` et `skiller-build/SKILL.md`), qui sont devenus le commit `5731818` pour interdire définitivement les placeholders !
>
> Et **`skiller-worldmap`**, c'est justement une **carte du monde 3D interactive** (12 scénarios, 8 vaisseaux-agents) construite avec Skiller pour visualiser Skiller en action. »

**Questions probables sur cette slide :**
1. **« T'as vraiment tout codé `skiller-worldmap` (la scène Three.js 3D + React + tests) avec Skiller ? »**
   > Oui, de bout en bout sur 5 changements archivés (`skiller-worldmap`, `planetary-holomap-3d`, `scenario-clarity-actor-identity`, `spatial-holo-hud`, `retro-link-archived-issues`), avec 17 exigences vivantes et toute la suite Vitest + ESLint + TypeScript vérifiée à chaque slice.
2. **« Qu'est-ce qui a le plus coincé en conditions réelles ? »**
   > Des petits détails de workflow qu'on ne voit qu'en pratiquant : des collisions d'IDs `REQ-*` entre deux branches, un `master` local en retard de 23 commits avant Gate 1, ou un agent qui résumait sa commande dans `evidence.md`. Chaque fois, ça a durci les règles.
3. **« Est-ce que `skiller-worldmap` montre déjà les 6 playbooks ? »**
   > Bonne remarque : la carte 3D modélise les 4 playbooks de la V1 (`feature`, `bugfix`, `quickfix`, `migration`) à travers 12 scénarios ; `refactor` et `discovery` viennent d'être ajoutés dans `skiller` et restent à brancher sur la carte.

---

### Slide 14 — Quickstart & Questions *(~1 min)*
**Objectif** : conclure sur une phrase forte et ouvrir sur la démo live.

> « Pour conclure : **moins de magie, plus de méthode — l'IA code, et toi tu gardes la main.**
> Si vous voulez tester chez vous (ou discrètement au taf avec le mode local), ça prend 30 secondes : clone, `./install.sh`, `/skiller-init`, `/skiller`.
> Des questions ? Ou on lance la **Worldmap 3D** en live et on ouvre une vraie archive `.skiller/` ? »

**Questions probables sur cette slide :**
1. **« Si je veux tester demain sur un projet existant, je commence par quel playbook ? »**
   > Commence par un `/skiller discovery` (zéro risque, 100% lecture seule) ou un petit `/skiller bugfix` en **Mode Local** (`.git/info/exclude`). En 15 minutes tu vois tout le cycle sans rien engager sur le repo.
2. **« Si je n'aime pas, c'est facile à désinstaller ? »**
   > Ultra propre : `./install.sh --uninstall` supprime tous les symlinks `skiller*` en une commande, et dans ton projet il suffit de supprimer `.skiller/` (ou d'enlever les lignes de `.git/info/exclude` en mode local). Aucune dépendance résiduelle.
3. **« C'est quoi la suite / les prochaines évolutions que tu imagines pour Skiller ? »**
   > Continuer à le durcir par `/skiller-retro` sur de vrais projets (notamment du legacy brownfield), ajouter `refactor` et `discovery` dans la Worldmap 3D, et affiner encore le routage et les limites configurables par projet (ex. `quickfix_max_files`).

---

## Plan de démo live (3 à 5 min, optionnel)

### Démo A — L'effet « Wahou » visuel (`skiller-worldmap`)
```bash
cd /home/mo/Vault/skiller-worldmap
npm run dev
```
1. Montrer la carte planétaire 3D avec un scénario interactif (ex. *Feature Interactive (OAuth2)* avec choix Gate 1/2, ou *Promotion Quickfix → Feature* / *Retry 3/3 → Escalation*).
2. Ouvrir ensuite `/home/mo/Vault/skiller-worldmap/.skiller/` pour montrer le dogfooding réel :
   - `.skiller/specs/worldmap.md` (les 17 `REQ-WORLDMAP-*` vivantes)
   - `.skiller/archive/2026-11-23-retro-link-archived-issues/retro.md` (la vraie rétro qui a patché `skiller` !).

### Démo B — L'anatomie d'un skill Skiller
Ouvrir rapidement 2 fichiers courts dans `/home/mo/Vault/skiller/` :
- `install.sh` (le multi-outils en 70 lignes)
- `skills/skiller/references/skiller-core.md` (les règles cœur en 52 lignes).
