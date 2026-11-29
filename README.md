# ✨ AureumAI — IA Completa, Otimizada e em PT-BR para Ragnarok Online

![Versão](https://img.shields.io/badge/versão-v3.1.3-d8a547?style=flat-square)
![Windows App](https://img.shields.io/badge/Windows-AureumAI.exe%20(Zero--CMD)-201d27?style=flat-square)
![Lua](https://img.shields.io/badge/Lua-5.0%20%26%205.1-38bdf8?style=flat-square)
![Testes](https://img.shields.io/badge/testes-144%2F144%20passando-22c55e?style=flat-square)
![Idioma](https://img.shields.io/badge/idioma-PT--BR-c69a5c?style=flat-square)

O **AureumAI** é uma inteligência artificial moderna, rápida, 100% em português (PT-BR) e pronta para **Homúnculos Transclasse**, **Espíritos do Espiritualista (`/merai` — Rebalance Taekwon)**, **Mercenários / Assistentes (`/merai`)** e **Homúnculos S** no Ragnarok Online — com suporte nativo às **habilidades reformuladas do AureumRO** (Bioexplosão 9×9, S.B.R.44 5400%, Cura da Lif 1s e os **5 Espíritos de Invocação do Espiritualista**), **Prioridade para Monstros das Placas (Éden AureumRO)**, **PvP Facções em 3 modos (`@pk`)**, **Auto-Defesa Prioritária**, banco de busca com **518 monstros até o Episódio 13.3 — El Dicastes**, compatibilidade total com servidores **rAthena / Hercules** e clientes rodando **Lua 5.0** ou **Lua 5.1**.

> **Novidade v3.1.3:** Corrigidos **todos os IDs oficiais rAthena/AzzyAI `8201..8240`** (`MS_REFLECTSHIELD=8205`, `ML_DEFENDER=8219`, `ML_AUTOGUARD=8220`, `ML_DEVOTION=8221`, `MER_MAGNIFICAT=8222`, `MER_BLESSING=8239`, `MER_INCAGI=8240`), ajustados os **níveis exatos do AureumRO** (Templário Nv. 5, Magnificat Nv. 5, Sacerdote/Caçador/Bruxo/Cavaleiro Nv. 10), eliminada definitivamente a explosão de **`AAI_ERROR.log` (70 MB)** causada por `H_PVP_Tact.lua` legado e adicionado log diagnóstico leve (`AureumMercDiag.txt`, máx. 40 linhas)!

---

## 🚀 Principais Implementações

### ⚡ Combate, Habilidades Reformuladas (AureumRO) e Compatibilidade Private
- **👻 5 Espíritos de Invocação do Espiritualista (`AureumSpiritType = 1..5`, `/merai`)**:
  - **Espírito do Cavaleiro (`1`)**: Tanque de linha de frente — usa **Provocar** em monstros atacando você (inclusive MVPs) e **Brandir Lança (Nv. 10)** otimizado.
  - **Espírito do Templário (`2`)**: Guardião passivo colado em você — mantém **Redenção** (sem limite de distância), **Bloqueio**, **Escudo Refletor** e **Aura Sagrada** (todos Nv. 5) sem sair atacando.
  - **Espírito do Bruxo (`3`)**: Magia de área à distância (+50% dano final, sem ataque básico) — **Nevasca**, **Chuva de Meteoros**, **Ira de Thor** e **Fúria da Terra** (todos Nv. 10) com rotação inteligente ou prioridade elemental e posicionamento AoE otimizado em `O(1)`.
  - **Espírito do Sacerdote (`4`)**: Suporte passivo — **Curar** automático (2× cura abaixo de 80% HP), **Santuário** (Nv. 10) aos seus pés, **Bênção** (Nv. 10), **Aumentar Agilidade** (Nv. 10) e **Magnificat** (Nv. 5).
  - **Espírito do Caçador (`5`)**: Dano à distância — **Caminho do Vento** (Nv. 10) e **Rajada de Flechas** (Nv. 10) em combate.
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

### 🎨 Aplicativo Nativo `AureumAI.exe` (Zero-CMD) & Interface Temática AureumRO
- **✨ Executável Único com Ícone Temático (`AureumAI.exe`, Zero CMD)**: pacote ZIP super limpo contendo apenas `AureumAI.exe` e a pasta interna `app/` — sem telas pretas de prompt/PowerShell, sem instaladores duplicados; roda silenciosamente na bandeja do sistema (ícone dourado ao lado do relógio) com servidor local integrado na porta preferencial `47891`.
- **📂 Instalador Visual Integrado na Página**: detecta automaticamente pastas do AureumRO ou abre o seletor nativo do Windows, faz **backup automático** com data e hora de `AI\USER_AI`, verifica os arquivos base do **AzzyAI 1.56**, instala/atualiza o motor Lua e cria atalho na Área de Trabalho com 1 clique.
- **🖼️ Cards Ilustrados de Companheiros**: retratos artísticos exclusivos em estilo RPG para todos os **Homúnculos Transclasse** (`Filir`, `Vanilmirth`, `Amistr`, `Lif`), **Espíritos do Espiritualista** (`Cavaleiro`, `Templário`, `Bruxo`, `Sacerdote`, `Caçador`), **Mercenários Clássicos** (`Arqueiro`, `Espadachim`, `Lanceiro`, `Suporte`) e **Homúnculos S** (`Dieter`, `Sera`, `Eira`, `Bayeri`, `Eleanor`).
- **🔎 Busca de Monstros por Nome (518 monstros até o Episódio 13.3 — El Dicastes)**: pesquisa sem acento com 4 ações claras (`Focar Primeiro`, `Atacar normalmente`, `Ignorar`, `É MVP`).
- **💾 Perfis Persistidos em Disco (`AureumAI_Profiles.json`) + Exportar/Importar `.json`**: seus perfis nunca somem ao fechar e reabrir o aplicativo, e o último perfil ativo carrega automaticamente.

---

## 📦 Como Instalar e Usar (Windows — 1 Clique)

> **Pré-requisito:** tenha a base do **AzzyAI 1.56** (`AI.lua`, `Const_.lua`, `AzzyUtil.lua`, `Defaults.lua`, `H_SkillList.lua`) instalada em `<Pasta do RO>\AI\USER_AI\`.

1. Baixe **`AureumAI-v3.1.3.zip`** na aba [**Releases**](https://github.com/iOraculo/AureumAI/releases) e extraia a pasta `AureumAI`.
2. Dê um duplo clique em **`AureumAI.exe`** (ícone dourado temático — nenhuma tela preta de CMD!).
3. Na página que abrir no navegador:
   - Clique em **📂 Selecionar Pasta do Jogo** (ou clique em uma pasta do AureumRO detectada automaticamente).
   - Escolha seu **Homúnculo ou Mercenário**, ajuste KS, PvP Facções, Placas do Éden e habilidades.
   - Clique no botão dourado lá embaixo (**Instalar Motor e Salvar em `AI\USER_AI`**) — o motor é instalado com **backup automático** e seus arquivos `.lua` são gravados direto na pasta do jogo!
4. No jogo, digite `/hoai` (Homúnculo) ou `/merai` (Mercenário/Assistente) e **troque de mapa**.

Sempre que quiser ajustar alguma configuração depois, basta abrir o **`AureumAI.exe`** (ou clicar no ícone dourado na bandeja do Windows), editar e salvar com 1 clique.

---

## 📁 Estrutura do Repositório

```text
AureumAI/
├── launcher/
│   └── AureumAI.cs                         # Aplicativo Windows nativo Zero-CMD (tray + servidor + instalador)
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
