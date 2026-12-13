<h1 align="center">Nanostack</h1>
<p align="center">
  Un harness para planificar, revisar y probar el código que publicás.<br>
  <em>Un proceso de trabajo para tu agente de programación.</em><br>
  Dale a tu agente un proceso repetible, con planes y resultados que podés inspeccionar. Usá las skills incluidas o armá tu propio workflow.<br>
  <strong>Open source. Skills editables. Resultados que podés inspeccionar.</strong>
</p>

<br>

<p align="center">
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-Apache%202.0-blue.svg" alt="License"></a>
  <a href="https://github.com/garagon/nanostack/stargazers"><img src="https://img.shields.io/github/stars/garagon/nanostack?style=flat" alt="GitHub Stars"></a>
</p>

<p align="center">
  <strong>English version (canonical):</strong> <a href="README.md">README.md</a>
</p>

<p align="center">
  <a href="#ejemplo">Ejemplo</a> &middot;
  <a href="#instalación">Instalación</a> &middot;
  <a href="#dos-perfiles-mismo-rigor">Perfiles</a> &middot;
  <a href="#el-sprint">El sprint</a> &middot;
  <a href="#autopilot">Autopilot</a> &middot;
  <a href="#guard">Guard</a> &middot;
  <a href="#problemas-comunes">Problemas</a>
</p>

---

> **Nota:** la versión en inglés ([README.md](README.md)) es la canónica. Si encontrás divergencias o algo desactualizado en este documento, por favor abrí un issue.

Nanostack suma planificación, revisión de código, controles de seguridad y pruebas al trabajo con tu agente. Guarda el plan y los resultados en archivos para que puedas ver qué cambió y cómo se verificó.

Adapters verificados: **Claude Code, Cursor, OpenAI Codex, OpenCode y Gemini CLI**. Claude Code admite hooks de bloqueo; los demás adapters usan instrucciones guiadas. Consultá [qué se aplica en cada agente](#qué-se-aplica-en-cada-agente) y los [registros de verificación](adapters/) para ver fechas y alcance de las pruebas. Verificar la instalación no garantiza un sprint completo en cada versión del agente.

## Ejemplo

Usá `/nano-think` para definir una idea, `/nano` para armar un plan, `/nano-feature <objetivo>` para implementar y verificar un cambio o `/nano-review` para revisar el diff. Aprobar el plan no autoriza la publicación.

**¿Ya lo tenés instalado?** Para evitar conflictos, `/think`, `/feature` y `/review` ahora llevan el prefijo `nano-`. [Actualizá tu instalación](#actualizar-nanostack) para usar los nombres nuevos.

- **Planificá el cambio.** Definí alcance, archivos, riesgos y pruebas antes de implementar.
- **Revisá el resultado.** Compará el código con el plan, auditá seguridad y probá el comportamiento.
- **Inspeccioná el trabajo.** Leé los reportes o abrilos como [artefactos visuales](#artefactos-visuales) en el navegador.
- **Adaptá el proceso.** Editá las skills o agregá fases con [workflows propios](#construí-tu-propio-workflow-stack).

Inspirado en [gstack](https://github.com/garrytan/gstack) de [Garry Tan](https://x.com/garrytan). Apache 2.0. Sin Nanostack cloud. Consultá [Privacidad](#privacidad) para conocer la telemetría y los servicios del proveedor de tu agente, y las [notas de versión](RELEASE_NOTES.md) para ver los cambios recientes.

## Instalación

### Con el CLI

```bash
npx create-nanostack
```

Escribí `y` cuando Nanostack te pregunte si querés instalar o actualizar las skills para los agentes que detectó. Enter cancela la operación. Después de instalar, abrí una sesión nueva en tu proyecto y elegí `nano-run`.

npm puede pedirte permiso para descargar [el CLI](https://www.npmjs.com/package/create-nanostack) antes de que Nanostack te pida confirmación. Si lo ejecutás sin argumentos y redirigís la entrada o la salida, el CLI muestra la ayuda sin instalar nada.

Para comprobar los archivos y enlaces de la instalación, corré:

```bash
npx create-nanostack doctor
```

Para confirmar qué skills cargó el agente, abrí su selector de skills en una sesión nueva.

### Desde Git

Usá Git en lugar del CLI si querés elegir un solo cliente o instalar sin Node.js:

```bash
git clone https://github.com/garagon/nanostack.git
cd nanostack
./setup --host auto
```

Para instalar en un solo cliente, reemplazá `auto` por `claude`, `codex`, `cursor`, `opencode` o `gemini`.

### Actualizar Nanostack

Si usaste el CLI, corré `npx create-nanostack update`. Si clonaste el repositorio, corré `bin/upgrade.sh` desde esa carpeta. Para renovar los enlaces de los clientes configurados, usá `./setup --host configured`. Si lo instalaste solo en el proyecto, ejecutá el script `setup` del repositorio actualizado con `--local` desde ese proyecto.

El instalador respalda los alias anteriores si no tienen cambios y se detiene si no puede verificar una copia. Conserva los datos de tus sprints.

### Activación según el agente

Los ejemplos usan la sintaxis de Claude Code. En los demás clientes buscá el mismo nombre en el selector de skills. En Codex o al instalar como plugin, el nombre puede aparecer con un prefijo: `nanostack:nano-think`.

| Agente | Acción |
|--------|--------|
| Claude Code | Listo. Escribí `/nano-help` para ver los comandos. |
| Cursor | Volvé a abrir Cursor y buscá `nano-help` en el selector de skills. |
| Codex | Abrí una sesión nueva y buscá `nano-help` en el selector de skills. |
| OpenCode | Reiniciá tu sesión de OpenCode. |
| Gemini CLI | Comprobá las skills disponibles con `gemini skills list`. |

### Probar primero sin riesgo

La forma más rápida de entender Nanostack es correrlo en un proyecto que no importa todavía. Elegí un sandbox de la Examples Library:

| Ejemplo | Ideal para | Stack | Tiempo |
|---|---|---|---|
| [`starter-todo`](examples/starter-todo/) | usuarios nuevos o no técnicos | un HTML | 5-10 min |
| [`cli-notes`](examples/cli-notes/) | workflows CLI | Bash | 5-15 min |
| [`api-healthcheck`](examples/api-healthcheck/) | flujos backend | Node HTTP sin dependencias | 10-15 min |
| [`static-landing`](examples/static-landing/) | founders y diseño | HTML/CSS estático | 10-15 min |
| [`compliance-release`](examples/custom-stack-template/compliance-release/) | equipos armando un workflow stack custom | license + privacy + release gate | 15-30 min |

Cada ejemplo trae prompt para pegar, flujo esperado, criterios de éxito y pasos de reset. Library completa: [`examples/`](examples/).

`compliance-release` es avanzado. No es una starter app y no es una certificación de compliance. Muestra cómo varios skills custom pueden componerse en un solo workflow de release.

### Requisitos

- Bash
- [Git](https://git-scm.com/)
- Node.js 18 o posterior con npm y npx, solo para el CLI
- [jq](https://jqlang.github.io/jq/) (`brew install jq` en macOS, `apt install jq` en Linux, `choco install jq` en Windows)
- macOS, Linux o Windows (con Git Bash o WSL)
- Un agente de AI coding con adapter verificado: Claude Code, Cursor, OpenAI Codex, OpenCode o Gemini CLI

## Dos perfiles, mismo rigor

Guided cambia el lenguaje, no baja el estándar.

| Perfil | Qué cambia |
|---------|------------|
| **Guiado** | Lenguaje claro, una sola próxima acción, defaults más seguros, sin jerga oculta. |
| **Profesional** | Salida más densa, tradeoffs explícitos, archivos, comandos y riesgos nombrados. |

El modo local usa Guiado por defecto. Un proyecto con git también puede usar Guiado si querés explicaciones más simples.

Las reglas de lenguaje viven en [`reference/plain-language-contract.md`](reference/plain-language-contract.md). Los campos de sesión que seleccionan el perfil viven en [`reference/session-state-contract.md`](reference/session-state-contract.md).

## El sprint

Nanostack es un proceso, no una colección de herramientas. Las skills corren en el orden de un sprint:

```
/nano-think → /nano → build → /nano-review → /security → /qa → /ship
```

| Skill | Tu especialista | Qué hace |
|-------|-----------------|----------|
| `/nano-think` | **CEO / Founder** | Se activa antes de construir. Refina una idea cruda con preguntas, de a una. Explora 2-3 caminos con sus trade-offs. Recorre el diseño con vos, sección por sección. Guarda un brief que los próximos pasos leen. `--autopilot` corre el sprint completo después de aprobar el brief. `--retro` reflexiona sobre lo que ya se hizo. |
| `/nano` | **Eng Manager** | Genera specs de producto (alcance Mediano) o specs de producto + técnico (alcance Grande) antes de los pasos de implementación. Estándares por tipo de proyecto (web, CLI/TUI). |
| `/nano-review` | **Staff Engineer** | Revisión de código en dos pasadas: estructural y luego adversarial. Propone correcciones y señala decisiones que necesitan tu criterio. Detecta scope drift contra el plan. |
| `/qa` | **QA Lead** | Testing funcional + Visual QA. Toma screenshots y analiza la UI contra los estándares de producto. Modos browser, API, CLI y debug. Reporta errores reproducibles sin editar el código del producto. |
| `/security` | **Security Engineer** | Auto-detecta tu stack, escanea secretos, inyecciones, auth, CI/CD, vulnerabilidades de IA/LLM. Reporte calificado A-F. |
| `/ship` | **Release Engineer** | Pre-flight + checks de calidad del repo. Crea el PR, monitorea CI, genera el sprint journal. Después del commit pregunta: corro local, deploy a producción, o terminé. |

### Modos de intensidad

No todo cambio necesita una auditoría completa. `/nano-review`, `/qa` y `/security` soportan tres modos:

| Modo | Flag | Cuándo usar |
|------|------|-------------|
| **Quick** | `--quick` | Typos, configs, docs. Solo lo obvio. |
| **Standard** | (default) | Features y bug fixes normales. |
| **Thorough** | `--thorough` | Auth, pagos, infra. Marca todo lo sospechoso. |

## Autopilot

Partí de una idea y dejá que el agente coordine el trabajo:

```
/nano-think --autopilot
```

`/nano-think` le pasa el brief completo a `/nano-feature` en la misma sesión. El agente coordina el plan, la implementación y las pruebas. Para abrir un PR, hacer merge o desplegar necesita tu autorización.

```
/nano → build → /nano-review → /security → /qa → /ship
```

**Autopilot avanza con un brief completo, no adivinando.** `/nano-think --autopilot` siempre arma un brief primero. Si el brief tiene los campos requeridos (`value_proposition`, `target_user`, `narrowest_wedge`, `key_risk`, `premise_validated`), `/nano-feature` comienza por `/nano` sin pedirte que repitas el brief. Si falta alguno, `/nano-think` para una vez y hace una sola pregunta enfocada. No inventa campos para seguir.

Autopilot se detiene cuando necesita tu intervención. Por ejemplo:
- `/nano-think` no puede armar el brief desde el contexto (hace una pregunta y sigue)
- `/nano-review` encuentra issues bloqueantes que necesitan tu decisión
- `/security` encuentra vulnerabilidades críticas o altas
- `/qa` falla los tests
- Aparece una pregunta de producto que el agente no puede responder
- El loop guard detecta 2+ fases sin cambios en el repo (el agente está atascado)

## Guard

Los agentes cometen errores. Corren `rm -rf` cuando querían `rm -r`, hacen force push a main, mandan URLs a un shell. `/guard` los caza antes de que ejecuten.

### Seis tiers de seguridad

Cada comando de Bash pasa por estos seis tiers, en este orden. El orden importa: los gates globales corren antes del allowlist y del atajo in-project, así que un comando allowlisteado o in-project no puede saltearlos.

1. **Block rules**: las reglas de bloqueo corren primero. Cubren borrado masivo (`rm -rf .`, `find . -delete`), destrucción de historia (`git push --force`), lecturas de secretos (`.env`, `*.pem`), drops de DB, deploys a producción y ejecución remota (`curl | sh`). Una coincidencia bloquea aunque el binario esté en el allowlist de abajo. La fuente de verdad es [`guard/rules.json`](guard/rules.json); para ver el conteo actual: `jq '[.tiers.block.rules[].id] | length' guard/rules.json`.
2. **Concurrencia por fase**: durante fases read-only (review, security, qa), las operaciones de escritura quedan bloqueadas para que las fases que corren en paralelo no muten estado compartido. La detección cubre más que las utilidades obvias: redirección de salida, editores in-place (`sed -i`, `perl -i`), código inline de intérprete (`python -c`, `node -e`, `sh -c`, `eval`), escrituras de gestores de paquetes, y mutaciones de index, worktree o refs de git. Lock: `ci/e2e-read-phase-writes.sh`.
3. **Phase gate**: cuando hay un sprint activo, `git commit` y `git push` quedan bloqueados hasta que existan artifacts frescos de review, security y qa.
4. **Budget gate**: cuando el sprint tiene un presupuesto y se gastó 95%+, todos los comandos no-allowlist quedan bloqueados.
5. **Allowlist**: recién después de que pasen los gates de arriba, las lecturas seguras (`git status`, `ls`, `cat`, `jq`, etc.) saltan el resto. Correr el allowlist después de los gates globales es lo que evita que un binario allowlisteado se saltee una fase read-only o el phase gate.
6. **In-project**: operaciones que solo tocan archivos del repo actual pasan, después de que corrieron los gates. El control de versiones es la red de seguridad.

Mas un tier de reglas de advertencia (`warn`) para operaciones que requieren atención sin llegar a bloqueo. Las definiciones también viven en `guard/rules.json`.

Las herramientas Write, Edit y MultiEdit pasan por su propio hook (`guard/bin/check-write.sh`) que niega rutas protegidas: archivos de secretos (`.env` y variantes, `*.pem`, `*.key`, llaves SSH) y directorios de sistema o usuario-secreto (`/etc`, `/var`, `/usr/bin`, `~/.ssh`, `~/.aws`, `~/.kube`). Los symlinks se resuelven antes de matchear, así que un `mylink/config -> ~/.ssh/config` se trata como destino resuelto.

Cuando guard bloquea un comando, no solo dice "no". Sugiere una alternativa segura. El agente la lee y reintenta.

### Qué se aplica en cada agente

Honestidad por host: nanostack manda los mismos archivos de skills a todos los agentes soportados, pero la capa de **enforcement** (los hooks que bloquean acciones antes de ejecutarse) depende de lo que cada host expone. Cada adapter en [`adapters/`](adapters/) declara su capacidad real; setup, doctor, y este cuadro leen de esos archivos. Niveles según [`reference/host-adapter-schema.md`](reference/host-adapter-schema.md):

| Agente | Bash guard | Write/Edit guard | Phase gate | Qué significa |
|---|---|---|---|---|
| Claude Code | enforced (L3) | enforced (L3) | enforced (L3) | Hooks bloquean comandos peligrosos antes de correr. CI verifica continuamente. |
| Cursor | guided (L0) | guided (L0) | guided (L0) | Instalación verificada en `~/.agents/skills/`, sin prueba en el editor. |
| OpenAI Codex | guided (L0) | guided (L0) | guided (L0) | Skills disponibles, sin hooks de bloqueo. |
| OpenCode | guided (L0) | guided (L0) | guided (L0) | Skills disponibles, sin hooks de bloqueo. |
| Gemini CLI | guided (L0) | guided (L0) | guided (L0) | Directorio compartido o extensión opcional, sin hooks de bloqueo. |

Si querés enforcement duro, usá Claude Code. Si aceptás disciplina a nivel agente, los demás corren el mismo workflow guiado. Corré `/nano-doctor` después de instalar para ver el estado real de tu install.

Esta brecha es la mayor salvedad conocida del framework. El plan es sumar la misma capa de enforcement por agente a medida que cada herramienta exponga los hooks adecuados. Cada adapter lleva una fecha `last_verified` y una fuente de verificación, así podés ver qué garantías están aseguradas por CI hoy y cuáles son manuales.

## Problemas comunes

¿Las skills no aparecen? Abrí una sesión nueva y comprobá los archivos con `npx create-nanostack doctor`.

¿`jq: command not found`? Instalalo con `brew install jq` (macOS) o `apt install jq` (Linux).

¿Phase gate bloqueó tu commit? Completá `/nano-review`, `/security`, `/qa` para el sprint activo. O si el commit no es del sprint: `NANOSTACK_SKIP_GATE=1 git commit ...`.

Para la guía completa de problemas en español (slash commands, jq, phase gate, puerto en uso, Windows, sprints atascados, conflictos de nombres), ver [TROUBLESHOOTING.es.md](TROUBLESHOOTING.es.md). Para temas avanzados (proxy corporativo, doble ejecución en autopilot, telemetría) consultá la versión canónica en inglés: [TROUBLESHOOTING.md](TROUBLESHOOTING.md).

## Construí tu propio workflow stack

Usá Nanostack como viene, o construí tu propio workflow stack arriba. Tus skills custom pueden componerse en un workflow de dominio que controla `/ship`, y heredan el mismo artifact store, resolver, sprint journal, analytics, conductor y vault local que usan los skills built-in. Sin SaaS, sin daemon, sin build step.

### Un solo skill

Generá un skill desde el template, validalo, reiniciá tu agente:

```bash
bin/create-skill.sh license-audit --concurrency read --depends-on build
bin/check-custom-skill.sh .nanostack/skills/license-audit
```

Lo que ese skill hereda automáticamente, todo cubierto por `ci/e2e-custom-stack-flows.sh`:

- `save-artifact.sh license-audit` y `find-artifact.sh license-audit` aceptan la fase custom igual que una core.
- `resolve.sh license-audit` devuelve `phase_kind: "custom"` con `upstream_artifacts` derivados del `depends_on` del skill.
- `sprint-journal.sh` emite una sección `## /license-audit` con status, headline y artifact path.
- `analytics.sh --json` cuenta el skill en `sprints.custom.license-audit` y lo suma a `sprints.total`.
- `discard-sprint.sh --dry-run` lista los artefactos del skill junto con los core.
- `conductor/bin/sprint.sh start --phases <json>` acepta un grafo que incluye la fase custom; `batch` lee la `concurrency:` desde el `SKILL.md` del skill.

### Workflow stack

Un stack es varios skills custom unidos por un `phase_graph` para que el conductor sepa el orden de dependencias. El ejemplo `compliance-release` lo prueba: tres fases custom (`/license-audit` + `/privacy-check` + `/release-readiness`) componen una decisión de release antes de `/ship`. `ci/e2e-custom-stack-examples.sh` recorre el journey completo del usuario nuevo en un proyecto `/tmp` real (scaffold, validate, save, resolve, journal, analytics, discard, conductor scheduling) y corre en el workflow E2E opt-in. 15 celdas, 51 aserciones.

Copiá el starting point del stack:

```
examples/custom-stack-template/compliance-release/
```

El [README del stack](examples/custom-stack-template/compliance-release/README.md) muestra la instalación. El contrato de directorio para nuevos stacks está en [`reference/custom-stack-examples-technical-spec.md`](reference/custom-stack-examples-technical-spec.md); el contrato del framework que los skills heredan está en [`reference/custom-stack-contract.md`](reference/custom-stack-contract.md).

Un equipo de marketing arma `/audience` y `/campaign`. Un equipo de datos arma `/explore` y `/model`. Un equipo de compliance arma `/license-audit`, `/privacy-check` y `/release-readiness`. Todos componen con `/nano-think` para ideas, `/nano-review` para calidad y `/ship` para entrega.

Walkthrough completo: [`EXTENDING.md`](EXTENDING.md).

## Artefactos visuales

Cada artefacto de fase es JSON. El JSON es lo que leen los skills, lo que firma el hash de integridad y lo que agrega el sprint journal. Esa capa es la canónica.

Encima de eso, `bin/render-artifact.sh` renderiza artefactos de fases core y custom registradas, sprint journals y DAGs de workflow stacks como vistas HTML locales para que un humano pueda inspeccionar la misma evidencia en el navegador:

```bash
bin/render-artifact.sh plan --latest             # último /nano
bin/render-artifact.sh review --latest           # /nano-review con contadores de severidad
bin/render-artifact.sh security --latest         # OWASP / STRIDE
bin/render-artifact.sh license-audit --latest    # fase custom registrada
bin/render-artifact.sh journal --today           # timeline del sprint
bin/render-artifact.sh stack compliance-release  # DAG del workflow custom
```

El output queda en `.nanostack/visual/` al lado del JSON que lo originó. Cada render escribe un manifest que registra path origen, integridad SHA-256, timestamp y versión del renderer. Podés borrar el HTML cuando quieras: el JSON no cambia y la vista se regenera.

El renderer es offline: cada página trae su propio CSS, el Content-Security-Policy bloquea la red externa, no se cargan fonts ni scripts de CDN. El flag `--strict` falla si algún artefacto fuente tiene la integridad rota (`integrity_mismatch`) o sin firmar (`integrity_missing`).

`--interactive` suma botones de copia en las vistas `plan` y `review` (copy as prompt, copy as Markdown, copy as JSON patch). Usan solo el clipboard local. Sin escrituras a disco, sin llamadas de red, sin form submission.

Los artefactos visuales son una capa opcional de inspección. Nada depende de ellos: borrar `.nanostack/visual/` no cambia el comportamiento de ningún skill ni el estado del sprint. El contrato vive en `reference/visual-artifact-contract.md`.

## Privacidad

Nanostack no tiene un servicio cloud propio. Guarda planes, artefactos, journals y know-how localmente en `.nanostack/`. No envía tu código, prompts, nombres de proyecto ni rutas de archivo a servidores de Nanostack. Tu proveedor de agente de IA puede procesar el contexto que le des; usá las opciones de privacidad de tu proveedor y tus propias políticas de datos para trabajo sensible.

La telemetría es opt-in y se limita a eventos de uso agregados. No es necesaria para el workflow. Si la activás, los eventos van al Cloudflare Worker documentado en [`TELEMETRY.md`](TELEMETRY.md). El código del Worker, su schema, las invariantes de privacidad y los smoke tests adversarios viven en este repo.

Niveles: `off` (default), `anonymous`, `community`. Las instalaciones desde v0.4 y anteriores quedan en `off` y no ven prompt. Las instalaciones nuevas reciben un prompt una sola vez en el primer skill run.

## Más documentación

Esta es una traducción de las secciones críticas. Para los temas avanzados (know-how, compounding, conductor, analytics) consultá el [README en inglés](README.md):

- [Know-how y memoria entre sprints](README.md#know-how)
- [Sprints en paralelo (`/conductor`)](README.md#parallel-sprints)
- [Privacidad](README.md#privacy)

## Contribuir

Las contribuciones son bienvenidas. Ver [CONTRIBUTING.md](CONTRIBUTING.md) para setup, estructura del proyecto y guidelines de PR.

- [Reportar bugs](https://github.com/garagon/nanostack/issues/new?template=bug_report.yml)
- [Pedir features](https://github.com/garagon/nanostack/issues/new?template=feature_request.yml)
- Vulnerabilidades de seguridad: [SECURITY.md](SECURITY.md)

## Licencia

Apache 2.0
