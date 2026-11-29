# ✨ AureumAI — IA Completa, Otimizada e em PT-BR para Ragnarok Online

![Versão](https://img.shields.io/badge/versão-v2.8.1-f5b932?style=flat-square)
![Lua](https://img.shields.io/badge/Lua-5.0%20%26%205.1-38bdf8?style=flat-square)
![Testes](https://img.shields.io/badge/testes-127%2F127%20passando-22c55e?style=flat-square)
![Idioma](https://img.shields.io/badge/idioma-PT--BR-c084fc?style=flat-square)

O **AureumAI** é uma inteligência artificial moderna, rápida, 100% em português (PT-BR) e pronta para **Homúnculos Transclasse**, **Mercenários / Assistentes (`/merai`)** e **Homúnculos S** no Ragnarok Online — com suporte nativo às **habilidades reformuladas do AureumRO** (Bioexplosão 9×9, S.B.R.44 5400%, Cura da Lif 1s), **Prioridade para Monstros das Placas (Éden AureumRO)**, **PvP Facções em 3 modos (`@pk`)**, **Auto-Defesa Prioritária**, banco de busca com **518 monstros até o Episódio 13.3 — El Dicastes**, compatibilidade total com servidores **rAthena / Hercules** e clientes rodando **Lua 5.0** ou **Lua 5.1**.

> **Destaques:** Instalador automático para Windows (`instalar.bat`), **Configurador Fácil Visual** com **salvamento direto em `AI\USER_AI`**, **Monstros das Placas do Éden**, **PvP Facções em 3 modos (`@pk`)**, **Bioexplosão / S.B.R.44 com mínimo de mobs e foco em Placas/MVP**, **Auto-Defesa Prioritária**, ataque + skill instantâneos ao telar (**0 ms**), Dance Attack para ASPD, Proteção Pós-Teleporte contra MVPs e Proteção de Lealdade com controle duplo.

---

## 🚀 Principais Implementações

### ⚡ Combate, Habilidades Reformuladas (AureumRO) e Compatibilidade Private
- **💥 Bioexplosão (Vanilmirth) & S.B.R.44 (Filir) como Prioridade #1 (`UseVanilBioExplosion` + `UseFilirSBR44`)**:
  - **Vanilmirth evoluído**: dispara **Bioexplosão (`8016`, Nv. 3 — 1500% ATQM em área 9×9, alcance 9)** como prioridade #1 escolhendo automaticamente o alvo que atinge **mais monstros no 9×9**; com controle de **mínimo de monstros (`VanilBioExplosionMinMobs`)** e opção de **guardar para alvos prioritários (`AureumSpecialPriorityOnly`)**; respeita recarga de 10 s usando *Capricho* no intervalo e **reseta o delay automaticamente ao telar**!
  - **Filir evoluído**: dispara **S.B.R.44 (`8012`, Nv. 3 — até 5400% ATQ + crítico)** como prioridade #1 a cada 10 s (com opção `AureumSpecialPriorityOnly` para guardar contra alvos de Placa/MVP) e imediatamente ao telar!
  - **Lif (`AureumLifFastHeal = 1`)**: ajusta a recarga da **Cura pelas Mãos (`HLIF_HEAL`)** para **1 segundo** (cura dobrada e sem consumo de poção).
- **🏴 Modo PvP Facções / `@pk` em 3 Modos (`PVPmode`)**:
  - `0` — **Desligado**: nunca ataca jogadores.
  - `1` — **🛡️ Defesa / Revidar**: só ataca players se alguém atacar você/homúnculo ou se você mirar no rival (evita testar ataque em aliados da mesma facção ou em cidades).
  - `2` — **🏴 Agressivo**: ataca proativamente qualquer jogador não-amigo na tela (pausa automaticamente aliados/cidade segura após 3 ciclos rejeitados) e pula Bioexplosão/S.B.R.44 em players.
- **📜 Pacote Monstros das Placas — Éden AureumRO (`presets/taticas/Placas_Eden_Tactics.lua`)**: dá prioridade alta (`TACT_ATTACK_H`, peso `2`) para todos os monstros das missões de caça dos livros **10+, 26+, 51+, 70+ e 91+** do Éden AureumRO.
- **Ataque + Skill Instantâneos ao Telar (`SpawnDelay = 0` + `FastChange` + Sync Pós-Teleporte)**: elimina o atraso de 500–1000 ms após usar Asa de Mosca, Teleporte ou trocar de mapa, e corrige o bug clássico do AzzyAI em que `OwnerPosX[1..10]` ficava preso em `MobileAggroDist` por 10 ticks (~1,5 s) após telar — garantindo engajamento imediato no **1º ciclo (0 ms)** tanto em monstros colados quanto afastados (até o raio completo de caça).
- **💃 Dance Attack para ASPD (`UseDanceAttack = 1` + `Berserk_Dance = 1`)**: dá 1 passo lateral entre golpes básicos corpo-a-corpo para cancelar a animação de ataque e aumentar a velocidade de ataque (já ativado por padrão para Filir, Vanilmirth, Amistr e Homúnculos S, com botão liga/desliga no configurador).
- **Correção Crítica para Servidores rAthena / Hercules**: monstros com GID `>= 110.000.000` não são mais confundidos com jogadores (`IsPlayer` / `GetTargetClass`), garantindo detecção e ataque automático imediato em emuladores modernos.
- **Suporte Nativo a Transclasse (`CLASS_BOTH` + `AttackSkillReserveSP = 0`)**: habilidades clássicas (*Capricho*, *Pica-Pau*, *Bênção Caótica*, *Mãos Curativas*, *Fortaleza*, *Troca de Lugar*, *Voo Frenético/Acelerado*) funcionam prontamente sem exigir evolução para Homúnculo S.
- **Controle Configurável de KS (`AllowKS`)**:
  - `AllowKS = 2` — **Liberado Total (Private)**: ataca qualquer monstro na tela, inclusive MVPs, sem travar por KS.
  - `AllowKS = 1` — **Só Monstros Comuns**: ataca monstros comuns livremente, respeitando outros jogadores em MVPs.
  - `AllowKS = 0` — **Proteção Anti-KS**: nunca ataca um monstro que já esteja sendo enfrentado por outro jogador.

### 🛡️ Sobrevivência, Proteção e Controle Tático
- **🎯 Focar quem bate em você primeiro (`DefendOwnerFirst = 1`)**: prioriza imediatamente qualquer monstro ou rival que estiver batendo em você (protegendo seu cast e HP) antes de ir atrás de monstros passivos ou no homúnculo.
- **🥶 Proteção Pós-Teleporte contra MVPs (`AvoidMVPMode`)**:
  - `0` — Combate normal contra MVPs (prioridade máxima + Modo Boss).
  - `1` — **Congelar ao ver MVP (Seguro ao Telar!)**: ao detectar qualquer MVP vivo na tela, congela totalmente ações automáticas (não anda, não ataca, não usa skill nem cura), preservando a invulnerabilidade pós-teleporte até você telar novamente.
  - `2` — **Apenas Ignorar MVPs**: nunca encosta em MVPs, mas continua caçando monstros comuns normalmente.
- **❤️ Proteção de Lealdade / Modo Sobrevivência (`SurvivalRetreatHP` + `SurvivalResumeHP`)**: controle duplo para escolher quando recuar (ex.: `20%`) e quando voltar a atacar (ex.: `55%`), mantendo automaticamente pelo menos `+15%` de folga para evitar oscilações e perda de lealdade.
- **🤝 Modo Guarda-Costas / Foco Sincronizado (`AssistOwnerMode`)**: não sai puxando monstros passivos aleatórios — foca imediatamente **o mesmo alvo em que você bater** ou qualquer monstro que atacar você/ele.
- **🧭 Desvio Inteligente de Obstáculos (`SmartObstacleAvoid`)**: realiza passos laterais perpendiculares (`AdjustCW`/`AdjustCCW`) quando o companheiro trava em colunas ou paredes antes de desistir do alvo.
- **⚡ Gestão Dinâmica de SP (`DynamicSPScale`)**: reduz automaticamente o nível de habilidades ofensivas/AoE quando o SP cai abaixo de `SPScaleMidPercent` / `SPScaleLowPercent`, preservando buffs e debuffs críticos.

### 🌋 Recursos Avançados de Boss & Homúnculos S (Prontos para Expansão)
- **Modo Boss Dinâmico (`DynamicBossMode`)**: detecta MVPs (`TACT_ATTACK_TOP`), reduz o limiar de AoE (`BossAutoMobCount = 1`), trava foco no MVP evitando troca oportunista para minions (`BossPriorityOnly`) e ativa **Armadura de Granito** automaticamente no Dieter (`BossUseGraniticArmor`).
- **Reação Defensiva a Conjuração de MVP (`BossCastReact`)**: reage ao *cast* de MVPs usando **Troca de Lugar** (Amistr), **Stein Wand** (Bayeri) ou **Brisa Silenciosa** (Eira).
- **Piroclástico Inteligente (`SmartPyroclastic` + `PyroclasticCustomDuration`)**: conjura apenas em combate ou com MVP presente, com suporte a duração customizada (ms).
- **Reaplicação Automática de Debuffs (`ReapplyAttackDebuff`)**: reaplica **Cinzas Vulcânicas** automaticamente em lutas longas contra MVPs.
- **Otimização AoE em `O(1)` por célula (`USER_AI/H_Extra.lua`)**: `GetBestAoECoord` com **Soma de Prefixos 2D** + **Cache por Ciclo (`OnAIstart`)** + **Telemetria Opcional (`EnableTelemetry`)**.

### 🎨 Configurador Fácil Visual & Salvamento Direto em `AI\USER_AI`
Interface amigável e lúdica (`docs/index.html`, instalada automaticamente como `AI\USER_AI\AureumAIConfig.html` + `Abrir_Configurador.bat`):
- **💾 Salvamento Direto com 1 Clique (`Abrir_Configurador.bat` + `AureumAIConfigServer.ps1`)**: servidor local leve em `localhost` (`HttpListener` + fallback `TcpListener`, sem precisar de Administrador) que grava `H_Config.lua`, `H_Tactics.lua`, `M_Config.lua` e `M_Tactics.lua` **direto na pasta `AI\USER_AI`** informada na instalação — sem passar por Downloads!
- **🌟 Abas Separadas por Categoria**:
  - **Homúnculos Transclasse (`/hoai`)**: `Filir`, `Vanilmirth`, `Amistr` e `Lif`.
  - **Mercenários / Assistentes (`/merai`)**: `Arqueiro`, `Espadachim`, `Lanceiro` e `Suporte` (gera `M_Config.lua` e `M_Tactics.lua`).
  - **Homúnculos S (Expansão Futura)**: `Dieter`, `Sera`, `Eira`, `Bayeri` e `Eleanor`.
- **📏 Seletor Visual de Raio de Caça**: Curto (`6 células`), Médio (`10 células`) ou Largo (`14 células`).
- **🔎 Busca de Monstros por Nome (518 monstros até o Episódio 13.3 — El Dicastes)**: pesquisa sem acento (ex.: `scaraba`, `tita de gelo`, `anubis`, `golem de bradium`, `bafome`, `orc arqueiro`, `ghostring`, `raydric`) com **4 ações claras e sem ambiguidade**:
  - `🎯 Focar Primeiro (Prioridade Alta)` — `TACT_ATTACK_H` (foca antes de monstros comuns, sem nunca acionar congelamento de MVP)
  - `⚔️ Atacar normalmente` — `TACT_ATTACK_M`
  - `🚫 Ignorar este monstro` — `TACT_REACT_L` + `SKILL_NEVER`
  - `👑 / 🥶 / 🚫 É MVP` — `TACT_ATTACK_TOP` com texto dinâmico que reflete automaticamente a regra de MVP escolhida no Passo 2
- **💾 Múltiplos Perfis Salvos (`localStorage`) + ↺ Restaurar Padrão**: salve diferentes perfis no navegador (ex.: *Vanil UP Seguro*, *Filir Farm*, *Mercenário Arqueiro*) e alterne com 1 clique.
- **📂 Importar Configuração Existente**: abra qualquer `H_Config.lua` ou `M_Config.lua` atual para editar visualmente.

---

## 📦 Como Instalar (Windows — Recomendado)

> **Pré-requisito:** tenha a base do **AzzyAI 1.56** (`AI.lua`, `Const_.lua`, `AzzyUtil.lua`, `Defaults.lua`, `H_SkillList.lua`) instalada em `<Pasta do RO>\AI\USER_AI\`.

1. Baixe o arquivo **`AureumAI-v2.8.1.zip`** na aba [**Releases**](https://github.com/iOraculo/AureumAI/releases) e extraia.
2. Dê um duplo clique em **`instalar.bat`**.
3. Siga os passos na tela:
   - Informe (ou selecione na janela gráfica) a pasta do seu Ragnarok Online — um **backup automático** de `AI\USER_AI` é criado com data e hora.
   - Escolha seu **Homúnculo Transclasse** (`Filir`, `Vanilmirth`, `Amistr` ou `Lif`), ou acesse o submenu de **Homúnculos S** (`[5]`), ou escolha **`[6]`** para manter seu `H_Config.lua` atual ao apenas atualizar a IA.
   - Escolha a regra de **KS** e os **pacotes de táticas** (já incluindo **Placas do Éden AureumRO** + MVPs no padrão `[1]`).
   - Ao final, pressione **Enter** para abrir o **Configurador Visual** já conectado à sua pasta `AI\USER_AI`!
4. No jogo, digite `/hoai` (para Homúnculo) ou `/merai` (para Mercenário/Assistente) e **troque de mapa** (ou invoque novamente).

Sempre que quiser mudar alguma opção depois, basta dar um duplo clique em **`Abrir_Configurador.bat`** dentro da pasta `AI\USER_AI` do seu jogo, ajustar e clicar em **`💾 Salvar direto em AI\USER_AI`**.

---

## 📁 Estrutura do Repositório

```text
AureumAI/
├── USER_AI/                                # Núcleo da IA copiado para AI\USER_AI
│   ├── AI_main.lua                         # Motor principal otimizado, corrigido e traduzido (Lua 5.0/5.1)
│   ├── H_Config.lua                        # Configuração padrão do Homúnculo
│   ├── H_Tactics.lua                       # Táticas base de monstros e MVPs
│   ├── H_Extra.lua                         # AoE 2D O(1), cache por tick, fix GID rAthena/Hercules e telemetria
│   ├── M_Config.lua                        # Configuração do Assistente / Mercenário (/merai)
│   ├── M_Tactics.lua                       # Táticas do Assistente / Mercenário
│   └── M_Extra.lua                         # Extensão para Assistente (reutiliza H_Extra.lua)
├── presets/                                # Presets prontos (Transclasse + Homúnculos S)
│   ├── Filir_Transclasse_Config.lua
│   ├── Vanilmirth_Transclasse_Config.lua
│   ├── Amistr_Transclasse_Config.lua
│   ├── Lif_Transclasse_Config.lua
│   ├── Dieter_MVP_Config.lua
│   ├── Sera_Suporte_Config.lua
│   ├── Eira_Ofensivo_Config.lua
│   ├── Bayeri_Tank_Config.lua
│   ├── Eleanor_Combo_Config.lua
│   └── taticas/                            # Pacotes modulares de táticas
│       ├── Placas_Eden_Tactics.lua         # Prioridade para monstros das Placas (Éden AureumRO 10+ a 91+)
│       ├── Cheffenia_Tactics.lua           # 45 MVPs clássicos / Cheffênia
│       ├── BioLab_Tactics.lua              # MVPs de BioLab 3, 4 e 5
│       ├── Instancias_Tactics.lua          # Chefes de instâncias
│       └── Farm_AFK_Tactics.lua            # Prioridades de mapas clássicos de UP/Farm
├── docs/
│   ├── index.html                          # Configurador Fácil Visual (offline / local / GitHub Pages)
│   └── AureumAIConfigServer.ps1            # Servidor local para salvamento direto em AI\USER_AI
├── instalar.bat                            # Atalho do Instalador Automático para Windows
├── instalar.ps1                            # Instalador Interativo PowerShell 5.1 / 7+ (UTF-8 BOM)
├── tests/
│   └── run_tests.lua                       # Suíte com 127 testes automatizados (sintaxe Lua 5.0/5.1 + simulação)
├── CHANGELOG.md                            # Histórico completo de versões e implementações
└── .github/workflows/
    ├── lua-ci.yml                          # CI automático de sintaxe e testes a cada push/PR
    └── release.yml                         # Empacotamento e publicação automática de Release ZIP em tags v*
```

---

## 🛠️ Testes Automatizados & CI

Todos os arquivos Lua são validados quanto à sintaxe, compatibilidade estrita com **Lua 5.0 e Lua 5.1** (sem `#`, `%`, `string.gmatch` ou `...`) e comportamento em combate através de **113 testes automatizados**:

```bash
lua5.1 tests/run_tests.lua
```

---

## 📋 Histórico de Versões

Consulte o arquivo completo [**CHANGELOG.md**](CHANGELOG.md) para ver todas as novidades de cada versão (`v2.0.0` até `v2.6.0`).

---

## 🤝 Créditos & Licença

- Baseado no **AzzyAI 1.56** por [Dr. Azzy (Spence Konde)](https://github.com/SpenceKonde/AzzyAI).
- Distribuído sob a licença [CC BY-NC 4.0](https://creativecommons.org/licenses/by-nc/4.0/) (uso não comercial).
