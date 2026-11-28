# AureumAI — IA Otimizada, Inteligente e em PT-BR para Ragnarok Online

Este repositório contém uma versão **otimizada, corrigida, expandida e 100% traduzida para português (PT-BR)** do **AzzyAI 1.56** para Homúnculos e Assistentes no Ragnarok Online — com foco em **Dieter** (**Errupção de Magma / Lava Slide**, **Cinzas Vulcânicas / Volcanic Ash**, **Armadura de Granito** e **Piroclástico**), presets prontos para todos os Homúnculos S, pacotes modulares de MVPs, **Configurador Web Visual** e **Instalador Automático para Windows**.

Compatível com clientes Ragnarok Online rodando **Lua 5.0** e **Lua 5.1** (servidores clássicos, renewal e private).

---

## ✨ Principais Recursos

### Combate Inteligente & MVP
- **Modo Boss Dinâmico (`DynamicBossMode`)**: detecta MVPs (`TACT_ATTACK_TOP`) na tela automaticamente, reduz o limiar de AoE (`BossAutoMobCount = 1`), trava foco no MVP evitando troca oportunista para minions (`BossPriorityOnly`) e pode ativar **Armadura de Granito** automaticamente no Dieter (`BossUseGraniticArmor`).
- **Reação Defensiva a Conjuração de MVP (`BossCastReact`)**: reage instantaneamente quando um MVP inicia conjuração (*cast*) usando **Troca de Lugar / Castling** (Amistr), **Stein Wand** (Bayeri) ou **Brisa Silenciosa** (Eira).
- **Gestão Dinâmica de SP (`DynamicSPScale`)**: reduz automaticamente o nível de habilidades ofensivas/AoE quando o SP cai abaixo de `SPScaleMidPercent` / `SPScaleLowPercent`, preservando debuffs críticos como **Cinzas Vulcânicas** e buffs.
- **Piroclástico Inteligente (`SmartPyroclastic` + `PyroclasticCustomDuration`)**: conjura Piroclástico do Dieter apenas quando o dono está em combate ou há MVP na tela, com suporte a duração customizada (ms) para servidores private.
- **Reaplicação Automática de Debuffs (`ReapplyAttackDebuff`)**: reaplica **Cinzas Vulcânicas (Volcanic Ash)** automaticamente em lutas longas contra MVPs.
- **Desvio Inteligente de Obstáculos (`SmartObstacleAvoid`)**: realiza passos laterais perpendiculares (`AdjustCW`/`AdjustCCW`) quando o homúnculo trava em colunas/paredes antes de desistir do alvo.
- **Proteção contra MVPs ao Telar (`AvoidMVPMode`)**: `0` = combate normal, `1` = congela totalmente ao avistar MVP (sem andar, atacar ou conjurar, preservando a invulnerabilidade pós-teleporte), `2` = apenas ignora MVPs e continua caçando monstros comuns.
- **Proteção de Lealdade / Modo Sobrevivência (`SurvivalRetreatHP` + `SurvivalResumeHP`)**: quando o HP cai abaixo de `SurvivalRetreatHP%`, interrompe o ataque, corre para perto do dono e prioriza cura/defesa até recuperar para `SurvivalResumeHP%`.
- **Modo Guarda-Costas / Foco Sincronizado (`AssistOwnerMode`)**: não puxa monstros passivos aleatórios; foca imediatamente o alvo que o dono está atacando ou monstros que encostarem no dono/companheiro.
- **Controle Configurável de KS (`AllowKS`)**:
  - `AllowKS = 0` — Proteção anti-KS ativada (`KS_NEVER` no padrão, servidores oficiais).
  - `AllowKS = 1` — KS liberado para monstros comuns (`KS_ALWAYS` no padrão), respeitando exceções de MVPs.
  - `AllowKS = 2` — KS liberado globalmente em **todos os monstros** (inclusive MVPs, ideal para servidores private sem restrição de KS).

### Performance, Ferramentas & Diagnóstico
- **Otimização AoE em `O(1)` por célula (`USER_AI/H_Extra.lua`)**: `GetBestAoECoord` com **Soma de Prefixos 2D** para posicionar *Lava Slide*, *Volcanic Ash*, *Poison Mist* e *Xeno Slasher* no ponto de maior concentração sem queda de FPS.
- **Cache por Ciclo (`OnAIstart`)**: cache de posições (`AureumGetPos`) e de táticas (`GetTact`) limpo automaticamente a cada tick.
- **Modo Telemetria / Diagnóstico Opcional (`EnableTelemetry`)**: desativado por padrão (`0`). Quando ativado (`1`), grava estatísticas leves em `USER_AI/data/AureumStats_<H/M>.txt` (ciclos, atraso médio/máximo, conjurações, falhas, alvos inalcançáveis e detecções de MVP).
- **Configurador Web Visual (`docs/index.html`)**: página offline em PT-BR com abas separadas para **Homúnculos Transclasse**, **Mercenários / Assistentes (`/merai`)** e **Homúnculos S**, seletor de **Raio de Caça** (Curto/Médio/Largo), **Busca de Monstros por Nome**, **Perfis Salvos no navegador (`localStorage`) + Restaurar Padrão**, e download de `H_Config.lua`/`H_Tactics.lua` ou `M_Config.lua`/`M_Tactics.lua`.
- **Instalador Automático para Windows (`instalar.bat` + `instalar.ps1`)**: detecta a pasta do Ragnarok Online, faz backup automático de `AI\USER_AI`, aplica o preset escolhido, ajusta `AllowKS` e vincula os pacotes de táticas.
- **Pacotes Modulares de Táticas (`presets/taticas/`)**: Cheffênia, BioLab 3/4/5, Instâncias e Farm AFK.
- **Release ZIP Automática (`.github/workflows/release.yml`)**: cria automaticamente pacotes prontos para extração ao publicar tags `v*`.

---

## 📁 Estrutura do Repositório

```text
AureumAI/
├── USER_AI/                         # Arquivos principais para copiar em AI\USER_AI do jogo
│   ├── AI_main.lua                  # Motor principal otimizado, corrigido e traduzido
│   ├── H_Config.lua                 # Configuração padrão do Homúnculo (Dieter MVP)
│   ├── H_Tactics.lua                # Táticas base de monstros e MVPs
│   ├── H_Extra.lua                  # Otimizações AoE 2D, cache por tick e telemetria
│   ├── M_Config.lua                 # Configuração do Assistente / Mercenário
│   ├── M_Tactics.lua                # Táticas do Assistente / Mercenário
│   └── M_Extra.lua                  # Extensão para Assistente (reutiliza H_Extra.lua)
├── presets/                         # Configurações prontas por Homúnculo S
│   ├── Dieter_MVP_Config.lua
│   ├── Sera_Suporte_Config.lua
│   ├── Eira_Ofensivo_Config.lua
│   ├── Bayeri_Tank_Config.lua
│   ├── Eleanor_Combo_Config.lua
│   └── taticas/                     # Pacotes modulares de táticas (Cheffênia, BioLab, Instâncias, Farm)
│       ├── Cheffenia_Tactics.lua
│       ├── BioLab_Tactics.lua
│       ├── Instancias_Tactics.lua
│       └── Farm_AFK_Tactics.lua
├── docs/
│   └── index.html                   # Configurador Web Visual em PT-BR (offline / GitHub Pages)
├── instalar.bat                     # Atalho do Instalador Automático para Windows
├── instalar.ps1                     # Script PowerShell do Instalador Interativo
├── tests/
│   └── run_tests.lua                # Suíte de 91 testes automatizados (Lua 5.0/5.1)
└── .github/workflows/
    ├── lua-ci.yml                   # CI de sintaxe e testes
    └── release.yml                  # Publicação automática de Release ZIP em tags v*
```

---

## ✅ Requisitos

Você precisa da instalação base do **AzzyAI 1.56 original** (`AI.lua`, `Const_.lua`, `AzzyUtil.lua`, `Defaults.lua`, `H_SkillList.lua`, etc.) dentro da pasta `AI\USER_AI` do seu Ragnarok Online antes de aplicar o AureumAI.

- AzzyAI base: [https://github.com/SpenceKonde/AzzyAI](https://github.com/SpenceKonde/AzzyAI)

---

## 📦 Instalação

### Opção 1 — Instalador Automático (Windows — Recomendado)
1. Baixe a versão mais recente (ZIP da aba **Releases** ou `Code > Download ZIP`) e extraia.
2. Dê um duplo clique em **`instalar.bat`**.
3. Escolha a pasta do Ragnarok Online, o **preset do Homúnculo S**, a política de **KS (`AllowKS`)** e os **pacotes de táticas**.
   - Um backup automático de `AI\USER_AI` será salvo com data e hora antes da cópia.
   - O configurador visual também é copiado automaticamente para **`AI\USER_AI\AureumAIConfig.html`**.

### Opção 2 — Instalação Manual
1. Instale o [AzzyAI original](https://github.com/SpenceKonde/AzzyAI) em `<Pasta do RO>\AI\USER_AI\`.
2. Copie todos os arquivos da pasta `USER_AI/` deste repositório para `<Pasta do RO>\AI\USER_AI\`, substituindo os arquivos existentes.
3. *(Opcional)* Copie um preset de `presets/` para `USER_AI/H_Config.lua` ou abra **`AureumAIConfig.html`** (ou `docs/index.html`) no navegador.

---

## 🎨 Configurador Web Visual (`AureumAIConfig.html` / `docs/index.html`)

Basta dar um duplo clique em **`AI\USER_AI\AureumAIConfig.html`** (instalado automaticamente) ou abrir **`docs/index.html`** no navegador — não precisa de internet nem servidor — ou publicar via **GitHub Pages** (`Settings > Pages > Branch: main / Folder: /docs`):

- Alterne entre **Homúnculos Transclasse** (`Lif`, `Amistr`, `Filir`, `Vanilmirth`), **Mercenários / Assistentes** (`Arqueiro`, `Espadachim`, `Lanceiro`, `Suporte`) e **Homúnculos S** (`Dieter`, `Sera`, `Eira`, `Bayeri`, `Eleanor`).
- Configure `AllowKS`, **Proteção contra MVPs (`AvoidMVPMode`)**, **Raio de Caça** (Curto/Médio/Largo), **Modo Guarda-Costas**, **Proteção de Lealdade (HP baixo)** e pacotes de táticas.
- Pesquise monstros pelo nome (sem precisar decorar IDs) e salve múltiplos perfis no navegador (`localStorage`) com botão **Restaurar Padrão**.
- Importe seu `H_Config.lua` ou `M_Config.lua` atual e baixe os arquivos prontos em Lua 5.0/5.1.

---

## ⚙️ Ativando no Jogo

No chat do Ragnarok Online, digite:

```text
/hoai
```

Para assistentes (mercenários), digite também:

```text
/merai
```

---

## 🛠️ Testes Automatizados e Release

Para rodar a validação de sintaxe, compatibilidade Lua 5.0/5.1 e todos os testes unitários/funcionais localmente:

```bash
lua5.1 tests/run_tests.lua
```

Para gerar uma nova Release ZIP automaticamente via GitHub Actions, crie e envie uma tag `v*` (ex.: `git tag v2.0.0 && git push origin v2.0.0`) ou execute o workflow **Publicar Release AureumAI (ZIP)** manualmente na aba Actions.

---

## 🤝 Créditos

- AzzyAI original criado por [Dr. Azzy (Spence Konde)](https://github.com/SpenceKonde/AzzyAI)
- Configuração funcional (Lava Slide) ajustada sem afetar as funcionalidades da AzzyAI **[Eukanhart]**

---

## 📜 Licença

Distribuído sob a licença [CC BY-NC 4.0](https://creativecommons.org/licenses/by-nc/4.0/).
Você pode compartilhar e modificar, **mas é proibido o uso comercial** deste conteúdo.
