# 📋 Changelog — AureumAI

Todas as implementações, melhorias e correções relevantes do **AureumAI** organizadas por versão.

---

## [v3.1.5] — 2026-11-29
### Otimizado — Modo Silencioso para `/merai` & Pausa Inteligente para Skills `< 8000` (Limitação `Ragexe.exe`)
- **🔇 Log Diagnóstico Silencioso por Padrão ([USER_AI/AI_main.lua](USER_AI/AI_main.lua))**:
  - `AureumMercDiag.txt` agora só é gravado quando `EnableTelemetry == 1` (zero arquivos extras criados em disco no uso normal).
  - `AureumScanMercSkills` varre apenas as faixas oficialmente permitidas pelo `Ragexe.exe` (`8201..8241` e `8400..8457`, `<0.1 ms` por troca de mapa), pronto para auto-detectar automaticamente caso o servidor migre skills de Espíritos para `82xx`/`84xx` no futuro.
- **⏱️ Pausa Inteligente de 10 min (`600s`) após `CYCLE_FAIL` + Sondagem Enxuta ([USER_AI/AI_main.lua](USER_AI/AI_main.lua))**:
  - Habilidades com ID `< 8000` descartadas pela trava nativa do `Ragexe.exe` (`IsMercenarySkill`) completam apenas 1 sondagem enxuta e entram em pausa de **10 minutos (`600s`)** em vez de tentar a cada 30s — evitando qualquer interferência no `AutoSkillTimeout` durante o combate.
- **💡 Dica Integrada no Painel dos Espíritos ([docs/index.html](docs/index.html))**:
  - Exibe uma orientação discreta explicando a limitação do `Ragexe.exe` (`8201..8241`) e a dica prática de arrastar buffs do `Ctrl+R` para a barra `F1–F9`.
- **✅ Testes 32c & 33b ([tests/run_tests.lua](tests/run_tests.lua))**: validam modo silencioso (`EnableTelemetry=0`), scanner nas faixas `8201..8241`/`8400..8457` e pausa de `600s` após `CYCLE_FAIL` (**146/146 testes passando**).

---

## [v3.1.4] — 2026-11-29
### Melhorado — Scanner Automático de Skills do `Ctrl+R`, Prioridade `82xx` Primeiro e Proteção contra Falso Positivo de SP
- **🔎 Scanner Automático `AureumScanMercSkills` no `doInit()` ([USER_AI/AI_main.lua](USER_AI/AI_main.lua))**:
  - Escaneia `GetV(V_SKILLATTACKRANGE)` e `V_SKILLATTACKRANGE_LEVEL` uma única vez por mapa (`<2 ms`) e registra em `AI\USER_AI\data\AureumMercDiag.txt` (`SCAN baseR=... found: ...`) os IDs exatos que o servidor enviou ao `Ctrl+R` da invocação — com **auto-detecção imediata** de qualquer ID custom `82xx+` de *Caminho do Vento* no Espírito do Caçador.
- **🎯 Prioridade `82xx` Primeiro em Todos os Espíritos ([USER_AI/AI_main.lua](USER_AI/AI_main.lua))**:
  - Como o rAthena (`clif_parse_skill_toid`) roteia `SKILL_CHK_MERC` (`8201..8240+`) diretamente ao mercenário, os Espíritos agora tentam primeiro os IDs oficiais `82xx` (`ML_AUTOGUARD=8220`, `MS_REFLECTSHIELD=8205`, `ML_DEFENDER=8219`, `ML_DEVOTION=8221`, `MER_MAGNIFICAT=8222`, `MER_BLESSING=8239`, `MER_INCAGI=8240`, `MA_DOUBLE=8207`, `ML_BRANDISH=8217`, `MER_PROVOKE=8232`), com fallback imediato para os IDs de jogador se necessário.
- **🛡️ Guarda de Custo Mínimo de SP (`minSpDrop`) ([USER_AI/AI_main.lua](USER_AI/AI_main.lua))**:
  - Impede que habilidades auto-conjuradas pelo servidor (como a *Rajada de Flechas* `-12 SP` a cada 5 golpes básicos do Caçador) confirmem falsamente buffs de custo maior (*Caminho do Vento* exige queda `>= 35 SP`; *Magnificat* `>= 20 SP`).
- **✅ Teste 33 ([tests/run_tests.lua](tests/run_tests.lua))**: valida `minSpDrop` contra falso positivo de `-12 SP` e auto-detecção de ID custom `82xx+` pelo `AureumScanMercSkills` (**145/145 testes passando**).

---

## [v3.1.3] — 2026-11-29
### Corrigido — IDs Oficiais rAthena `82xx`, Níveis Exatos do AureumRO e Fim do Spam de 70 MB em `AAI_ERROR.log`
- **🎯 IDs Oficiais rAthena/AzzyAI `8201..8240` Corrigidos ([USER_AI/AI_main.lua](USER_AI/AI_main.lua))**:
  - Auditados diretamente contra `rathena/src/map/skill.hpp` e `AzzyAI/USER_AI/M_SkillList.lua` e corrigidos os fallbacks desalinhados: `MS_REFLECTSHIELD = 8205` (antes caía em `8221 = ML_DEVOTION`), `MA_DOUBLE = 8207`, `MA_SHOWER = 8208`, `ML_BRANDISH = 8217`, `ML_DEFENDER = 8219` (antes caía em `8232 = MER_PROVOKE`), `ML_AUTOGUARD = 8220`, `ML_DEVOTION = 8221`, `MER_MAGNIFICAT = 8222` (antes caía em `8208 = MA_SHOWER`), `MER_BLESSING = 8239` e `MER_INCAGI = 8240`.
- **📊 Níveis Exatos das Habilidades dos Espíritos no AureumRO ([USER_AI/AI_main.lua](USER_AI/AI_main.lua), [docs/index.html](docs/index.html))**:
  - **Espírito do Templário (Paladino)**: todas as 4 habilidades ajustadas para **Nv. 5** (`Redenção`, `Bloqueio`, `Escudo Refletor`, `Aura Sagrada`).
  - **Espírito do Sacerdote**: `Curar`, `Bênção`, `Aumentar Agilidade` e `Santuário` em **Nv. 10**; `Magnificat` em **Nv. 5**.
  - **Espírito do Bruxo (HW)**: todas as magias (`Nevasca`, `Chuva de Meteoros`, `Ira de Thor`, `Fúria da Terra`) em **Nv. 10** (com fallback automático se o servidor usar nível menor).
  - **Espírito do Caçador (Sniper)** & **Espírito do Cavaleiro**: todas em **Nv. 10**.
- **🛑 Fim da Explosão de 70 MB em `AAI_ERROR.log` ([USER_AI/AI_main.lua](USER_AI/AI_main.lua))**:
  - `doInit()` agora normaliza automaticamente os índices `1..13` ausentes em `MyPVPTact[0]` e `MyTact[0]` legados (ex.: `H_PVP_Tact.lua` do AzzyAI 1.55 sem colunas `11..13`), eliminando definitivamente o spam contínuo de `Default PVP tactic 11/13 is undefined!` a cada tick.
- **🔎 Log Diagnóstico Leve para `/merai` (`AI\USER_AI\data\AureumMercDiag.txt`) ([USER_AI/AI_main.lua](USER_AI/AI_main.lua))**:
  - Limitado a **40 linhas (<3 KB)** e reiniciado a cada troca de mapa: registra o estado inicial (`INIT v3.1.3`, `SpiritType`, `MercClass`, `SP`), cada tentativa/confirmação de buff (`CAST`/`OK`/`MISS`) e comandos manuais do `Ctrl+R` (`MANUAL_OBJ`/`MANUAL_AREA`).
- **✅ Teste 32 ([tests/run_tests.lua](tests/run_tests.lua))**: valida todos os IDs oficiais `82xx`, buffs do Templário em Nv. 5 com fallback `MS_REFLECTSHIELD (8205)`, normalização de `MyPVPTact[0][11..13]` e gravação do log `AureumMercDiag.txt` (**144/144 testes passando**).

---

## [v3.1.2] — 2026-11-29
### Corrigido — Self-Buffs / Buffs de Grupo (`Magnificat`, `Caminho do Vento` e demais buffs `/merai`)
- **🧠 Novo Agendador com Confirmação Real (`AureumCastSmartBuff` + `AureumCheckPendingBuffs`) ([USER_AI/AI_main.lua](USER_AI/AI_main.lua))**:
  - Identificado o padrão pelo qual buffs direcionados ao dono (`Bênção` e `Agi`) funcionavam enquanto self-buffs (`Magnificat`, `Caminho do Vento`, `Bloqueio`, `Escudo Refletor`, `Aura Sagrada`, `Rapidez`, `Aparar Golpe`) falhavam:
    1. **Colisão de Pós-Conjuração (ACD)**: `Aumentar Agilidade` Nv.10 tem `1.0s` de ACD, mas o motor tentava lançar `Magnificat` `500ms` depois (durante o ACD) e já travava o timer em `60s`. Agora cada buff aplica seu ACD real (`1300ms` pós-Agi, `1500ms` pós-Magnificat/Santuário, `700ms` pós-Bênção).
    2. **Trava Prematura de Recarga (60s–240s)**: anteriormente o timer longo (`60s`/`240s`) era gravado no momento da tentativa sem confirmar se o SP caiu ou a conjuração iniciou. Agora a recarga longa só é gravada **após confirmação real** de queda de SP ou `MOTION_CASTING`/`MOTION_SKILL`!
    3. **Alvo Untargetable (`myid`) & Níveis**: para todos os self/party buffs, se a primeira tentativa não confirmar em ~0.5–1.4s, o motor sonda automaticamente **`myid → dono → 0`**, IDs **jogador ↔ mercenário `82xx`** (`PR_MAGNIFICAT 74 ↔ MER_MAGNIFICAT 8208`) e níveis **`10 → 5 → 3 → 1`** em ~1s até travar no combo aceito pelo servidor.
- **🧹 Painel de Mercenários & Espíritos Limpo e Focado ([docs/index.html](docs/index.html))**:
  - Como Mercenários/Espíritos não têm lealdade e Espíritos não podem ser alvo/mortos, foram ocultadas automaticamente na aba `/merai` todas as opções inúteis: **Proteção de Lealdade (recuar por HP)**, **Modo Fúria quando cercado**, **Economizar SP (exclusivo Homúnculo)**, **Dance Attack**, **AggroHP**, **Kiting** e **Empurrar inimigos** — além de ocultar controles puramente ofensivos (KS, Raio de Caça, PvP, Auto-Defesa, Guarda-Costas, Modo Boss) nos Espíritos passivos (**Sacerdote** e **Templário**) e ajustar textos para `Ctrl+T` e `AureumStats_M.txt`.
- **✅ Teste 31 ([tests/run_tests.lua](tests/run_tests.lua))**: valida ACD `Agi → Magnificat`, sondagem `74/myid → 8208/myid → 74/owner` e `Caminho do Vento` `myid → owner` com confirmação de 240s apenas após consumo de SP (**140/140 testes passando**).

---

## [v3.1.1] — 2026-11-29
### Corrigido — Skills Automáticas de Mercenários & Espíritos (`/merai`)
- **🔧 Correção de `IsHomun()` em Clientes Ragexe Modernos ([USER_AI/M_Extra.lua](USER_AI/M_Extra.lua), [USER_AI/AI_main.lua](USER_AI/AI_main.lua))**:
  - Em clientes modernos onde `GetV(V_HOMUNTYPE, merc)` retorna `0` em vez de `nil`, o `AzzyUtil.lua` original retornava `IsHomun == 1` dentro do `/merai`, desativando todas as habilidades de Mercenários e Espíritos. Agora `M_Extra.lua` e `doInit()` impõem `AureumIsMercContext = 1` / `IsHomun() -> 0` de forma garantida.
- **⚔️ Motor Nativo para Mercenários Clássicos (`AureumMercClass = 1..4` + Auto-Detecção por Alcance) ([USER_AI/AI_main.lua](USER_AI/AI_main.lua), [USER_AI/M_Config.lua](USER_AI/M_Config.lua), [docs/index.html](docs/index.html))**:
  - Em servidores private onde o `GetMerType()` do AzzyAI retorna `0` (por HP/SP diferente do iRO), o motor agora dispara automaticamente skills e buffs de **Arqueiro** (`MA_SHOWER`, `MA_DOUBLE`), **Espadachim** (`MS_BOWLINGBASH`, `MS_BASH`, `MER_QUICKEN`, `MS_PARRYING`), **Lanceiro** (`ML_BRANDISH`, `ML_PIERCE`, `ML_AUTOGUARD`, `ML_REFLECTSHIELD`, `ML_DEVOTION`) e **Suporte** (`MER_BLESSING`, `MER_INCAGI`, `MER_KYRIE`, `MER_MAGNIFICAT`).
- **🧠 Sondagem Adaptativa de ID & Nível (`AureumCastSmartSkill`) ([USER_AI/AI_main.lua](USER_AI/AI_main.lua))**:
  - Alterna automaticamente entre IDs de jogador e IDs oficiais de Mercenário (`8201..8238`) e faz fallback de nível (`10 → 5 → 1`) caso o servidor rejeite silenciosamente um ID/nível sem consumir SP — garantindo disparo tanto em Mercenários de graus baixos quanto nos 5 Espíritos do Espiritualista.
- **🛡️ Proteção de Pacotes de Skill & Mira AoE + `AutoDetectPlant` em `/merai` ([USER_AI/AI_main.lua](USER_AI/AI_main.lua))**:
  - Evita que `Attack()` ou `Move()` sejam enviados **após** `SkillObject`/`SkillGround` na mesma tick (o que cancelava o pacote da skill no cliente RO) e mantém o Espírito do Bruxo à distância segura (`<= 9`).
  - Substituída a chamada quebrada `GetBestAoECoord(myid, 9, 4)` por `AureumFindBestGroundCoord()` (maximiza alvos no raio da magia) e corrigido `GetBestBrandishTarget(myid)`.
  - Corrigido o bug do `AutoDetectPlant` no `/merai` que ocultava monstros comuns parados (`MOTION_STAND`) de `Targets` mesmo quando o cliente expõe o ID real do monstro (`vtype >= 1000`).
- **⚡ Auto-Atualização do Motor no `AureumAI.exe` ([launcher/AureumAI.cs](launcher/AureumAI.cs), [docs/index.html](docs/index.html))**:
  - O aplicativo agora lê `-- AureumAI-Engine-Version: 3.1.1` direto de `AI_main.lua`, avisa se o motor instalado estiver desatualizado ou se faltarem arquivos base do `/merai` (`AI_M.lua`, `M_SkillList.lua`), e atualiza `AI_main.lua`/`M_Extra.lua` automaticamente (com backup!) ao clicar em **Salvar**.
- **✅ Teste 30 ([tests/run_tests.lua](tests/run_tests.lua))**: regressão completa cobrindo `IsHomun` em clientes modernos, as 4 classes de Mercenários com `GetMerType() == 0` e sondagem adaptativa `KN_BRANDISHSPEAR → ML_BRANDISH` (**138/138 testes passando**).

---

## [v3.1.0] — 2026-11-29
### Adicionado — Espíritos do Espiritualista (AureumRO Rebalance Taekwon)
- **👻 Aba "Mercenários & Espíritos (`/merai`)" Completa ([docs/index.html](docs/index.html), [USER_AI/AI_main.lua](USER_AI/AI_main.lua), [USER_AI/M_Config.lua](USER_AI/M_Config.lua))**:
  - Adicionados os **5 Espíritos de Invocação do Espiritualista** do AureumRO com retratos astrais temáticos (`docs/assets/spirit_*.webp`), suporte completo no motor Lua (`AureumSpiritType = 1..5`) e painel de habilidades exclusivas para cada um:
    1. **Espírito do Cavaleiro**: **Provocar** automático em monstros atacando o dono / prioritários + **Brandir Lança (Nv. 10)** otimizado.
    2. **Espírito do Templário**: modo Guardião colado no dono (`SuperPassive = 1`) com **Redenção** (sem limite de distância), **Bloqueio**, **Escudo Refletor** e **Aura Sagrada**.
    3. **Espírito do Bruxo**: conjuração de magias de área à distância sem ataque básico (`UseSkillOnly = 1`) — **Nevasca**, **Chuva de Meteoros**, **Ira de Thor** e **Fúria da Terra** com seletor de prioridade elemental ou rotação inteligente + mira AoE 2D otimizada.
    4. **Espírito do Sacerdote**: suporte passivo com **Curar** automático (2× cura abaixo de `HealOwnerHP`, padrão `80%`), **Santuário** aos pés do dono, **Bênção**, **Aumentar Agilidade** e **Magnificat**.
    5. **Espírito do Caçador**: **Caminho do Vento** automático e **Rajada de Flechas (Nv. 10)** à distância.
  - Importação de `M_Config.lua` agora reconhece automaticamente `AureumSpiritType = 1..5` e seleciona o card do Espírito correspondente.
  - Adicionado **Teste 29** em [tests/run_tests.lua](tests/run_tests.lua) validando os 5 Espíritos (**132/132 testes passando**).
### Corrigido
- **🗡️ Retrato do Espadachim Mercenário ([docs/assets/merc_sword.webp](docs/assets/merc_sword.webp))**: removida a segunda espada solta acima da mão direita — agora exibe apenas a espada dourada empunhada corretamente.

---

## [v3.0.0] — 2026-11-29
### Novidade Principal — Aplicativo Nativo Windows (Zero-CMD) & Visual AureumRO
- **✨ Executável Único `AureumAI.exe` com Ícone Dourado Temático e ZERO Janelas CMD ([launcher/AureumAI.cs](launcher/AureumAI.cs), [.github/workflows/release.yml](.github/workflows/release.yml))**:
  - Substituídos os antigos instaladores duplicados (`instalar.bat` + `instalar.ps1`) e as duas telas pretas de CMD/PowerShell por um único aplicativo nativo Windows compilado com `/target:winexe` e ícone temático embutido (`docs/assets/aureumai.ico`).
  - Roda silenciosamente na **bandeja do sistema (System Tray)** ao lado do relógio com menu rápido (*Abrir Configurador*, *Abrir pasta `AI\USER_AI`*, *Criar atalho na Área de Trabalho*, *Sair*) e servidor HTTP local integrado na porta preferencial `47891`.
  - **ZIP de Release limpo e organizado**: apenas **`AureumAI.exe`** na raiz + pasta interna **`app/`** (`USER_AI/`, `presets/`, `ui/`).
- **📂 Instalador Visual 100% Integrado na Página ([docs/index.html](docs/index.html), [launcher/AureumAI.cs](launcher/AureumAI.cs))**:
  - Removidos todos os menus de terminal (escolha de Homúnculo, KS e Táticas agora acontece 100% visualmente dentro da página!).
  - Novo painel superior **Conectar / Instalar Pasta do AureumRO**: detecta automaticamente instalações do jogo, abre o seletor nativo de pastas do Windows (`/api/browse-folder`), cria **backup automático** com data e hora antes de instalar/atualizar `AI\USER_AI` (`/api/install`), verifica a presença dos arquivos base do **AzzyAI 1.56** e permite instalar + salvar em 1 clique.
- **🎨 Redesign Completo — Identidade Visual AureumRO Alchemical Gold ([docs/index.html](docs/index.html), `docs/assets/`)**:
  - Nova paleta **Warm Obsidian & Burnished Gold** (`Cinzel` + `Plus Jakarta Sans` + `JetBrains Mono`) com brasão dourado temático no cabeçalho (`assets/emblem.webp`) no lugar do antigo bloco genérico.
  - **Cards Ilustrados de Companheiros**: retratos artísticos exclusivos em estilo RPG (`docs/assets/*.webp`) para todos os **Homúnculos Transclasse** (`Filir`, `Vanilmirth`, `Amistr`, `Lif`), **Mercenários / Assistentes** (`Arqueiro`, `Espadachim`, `Lanceiro`, `Suporte`) e **Homúnculos S** (`Dieter`, `Sera`, `Eira`, `Bayeri`, `Eleanor`), com tags de especialidade, efeito hover e mini-retrato dinâmico na barra inferior.

---

## [v2.8.1] — 2026-11-29
### Corrigido & Melhorado
- **💾 Perfis Persistidos em Disco (`AI\USER_AI\AureumAI_Profiles.json`) + Porta Fixa Preferencial (`47891`) ([docs/AureumAIConfigServer.ps1](docs/AureumAIConfigServer.ps1), [docs/index.html](docs/index.html))**:
  - Corrigido o bug onde perfis salvos no `Abrir_Configurador.bat` sumiam ao fechar e reabrir (o servidor local sorteava uma porta aleatória nova a cada abertura, zerando o `localStorage`, e ficava isolado do `AureumAIConfig.html` em `file://`).
  - Agora o servidor local usa porta fixa preferencial (`http://localhost:47891/`, reutilizando a instância se já estiver aberta na mesma pasta) e grava os perfis + último perfil ativo diretamente em **`AI\USER_AI\AureumAI_Profiles.json`** via `/api/profiles`, mesclando automaticamente perfis existentes no navegador.
- **⚡ Auto-Carregamento do Perfil Ativo + Sincronização Automática ao Salvar `.lua` ([docs/index.html](docs/index.html))**:
  - Ao abrir o Configurador, o **último perfil ativo já entra carregado automaticamente de primeira** (destacado em dourado com `✓`).
  - Ao clicar em **Salvar direto em `AI\USER_AI`** (ou baixar os `.lua`), o perfil ativo é atualizado automaticamente com suas alterações mais recentes para nunca reverter configurações ao clicar nele depois.
  - **`selectHomunculus()`** agora preserva todos os ajustes globais/de combate (`AggroHP`, `AggroSP`, `UseIdleWalk`, `UseDanceAttack`, `AutoMobCount`, `VanilBioExplosionMinMobs`, `AureumSpecialPriorityOnly`, `StickyStandby`, `SuperPassive`) ao alternar cards de companheiro.
- **📤 Exportar & 📥 Importar Perfis (`.json`) ([docs/index.html](docs/index.html))**:
  - Novos botões na barra de perfis permitem migrar em 1 clique qualquer perfil antigo salvo no `AureumAIConfig.html` (`file://`) para o `Abrir_Configurador.bat` (e fazer backup dos perfis).

---

## [v2.8.0] — 2026-11-28
### Adicionado
- **🏴 PvP Facções em 3 Modos (`PVPmode = 0 | 1 | 2`) ([USER_AI/AI_main.lua](USER_AI/AI_main.lua), [USER_AI/H_Extra.lua](USER_AI/H_Extra.lua), [docs/index.html](docs/index.html))**:
  - `0` — **Desligado (Só Monstros)**: nunca ataca jogadores.
  - `1` — **🛡️ Apenas Defesa / Revidar (`@pk`)**: só ataca players se alguém bater em você/homúnculo ou se **você** mirar no rival (evita testar ataque em aliados da mesma facção ou em cidades enquanto upa com `@pk` ligado).
  - `2` — **🏴 Agressivo (Ataca Rivais na Tela)**: ataca proativamente qualquer jogador não-amigo na tela, pausando automaticamente aliados da mesma facção / cidade segura após 3 ciclos rejeitados.
- **💥 Ajuste Fino para Bioexplosão & S.B.R.44 ([USER_AI/AI_main.lua](USER_AI/AI_main.lua), [docs/index.html](docs/index.html))**:
  - `VanilBioExplosionMinMobs` (`1` a `5`, padrão `1`): define o mínimo de monstros na área 9×9 para disparar Bioexplosão (`1` = dispara sempre; `2+` = guarda a recarga de 10 s para grupos e usa *Capricho* em mob solitário).
  - `AureumSpecialPriorityOnly` (`0` ou `1`, padrão `0`): quando há algum alvo prioritário (Monstro das Placas `TACT_ATTACK_H` ou MVP `TACT_ATTACK_TOP`) vivo na tela, guarda a recarga de 10 s da Bioexplosão / S.B.R.44 para acertar o alvo prioritário em vez de gastar em monstros comuns.
- **🎯 Modo Auto-Defesa Prioritária (`DefendOwnerFirst = 1`) ([USER_AI/AI_main.lua](USER_AI/AI_main.lua), [docs/index.html](docs/index.html))**:
  - Prioriza imediatamente (+15 de prioridade em `SelectEnemy`) qualquer monstro ou rival que estiver batendo em você (protegendo seu cast e HP) antes de ir atrás de monstros passivos ou no homúnculo.
### Corrigido
- **`MyTact[0]` base em [USER_AI/H_Tactics.lua](USER_AI/H_Tactics.lua)**: ajustado de `TACT_ATTACK_H` para `TACT_ATTACK_M`, garantindo que monstros das Placas do Éden (`Placas_Eden_Tactics.lua`, `TACT_ATTACK_H`) e `AureumSpecialPriorityOnly` tenham prioridade real acima de monstros comuns mesmo instalando direto via `instalar.bat`.
- **Testes**: adicionados **Testes 26 (3 modos PvP), 27 (Bioexplosão MinMobs + PriorityOnly) e 28 (`DefendOwnerFirst`)** em [tests/run_tests.lua](tests/run_tests.lua) (**127/127 testes passando**).

---

## [v2.7.1] — 2026-11-28
### Corrigido
- **🏴 Correção real de ataque a Players Rivais em Bandeira de Facções / `@pk` ([USER_AI/H_Extra.lua](USER_AI/H_Extra.lua), [USER_AI/AI_main.lua](USER_AI/AI_main.lua))**:
  - **Causa raiz #1 (`AzzyUtil.lua` + `H_PVP_Tact.lua`)**: no cliente do RO em mundo aberto com `@pk`, o servidor retorna `IsMonster(player) == 0`; o `GetPVPTact()` original do AzzyAI 1.56 tratava qualquer jogador com `IsMonster == 0` como `ALLY` (`TACT_IGNORE` / `SKILL_NEVER`) e só tinha 8 de 13 campos. Substituído em `USER_AI/H_Extra.lua` por um `GetPVPTact()` completo de 13 campos (`TACT_ATTACK_H`, `SKILL_ALWAYS`, `CLASS_BOTH`, `KS_ALWAYS`, `CHASE_ALWAYS`) com roteamento direto para jogadores em `GetTact()`.
  - **Causa raiz #2 (detecção proativa em `@pk` aberto)**: `AI_main.lua` agora engaja proativamente jogadores reais não-amigos (`IsPlayerActor` exclui NPCs/portais com `GID >= 100.000.000`) mesmo quando `IsMonster == 0`.
  - **Proteção contra mesma facção / cidade segura**: se o servidor rejeitar o ataque por 3 ciclos seguidos (aliado da mesma facção, `@pk` desligado ou cidade como Prontera), o jogador é pausado por 15 s (`PvpIgnoreUntil`) e removido dos alvos do ciclo imediatamente para o Homúnculo continuar caçando monstros sem travar (e após 3 rejeições seguidas em cidade segura pausa a sondagem proativa por 15 s, limpando o cache automaticamente ao telar/trocar de mapa).
  - Suíte [tests/run_tests.lua](tests/run_tests.lua) atualizada para espelhar o `GetTact`/`GetPVPTact` real do `AzzyUtil.lua` (**120/120 testes passando**).

---

## [v2.7.0] — 2026-11-28
### Adicionado
- **📜 Pacote de Prioridade: Monstros das Placas (Éden AureumRO)**:
  - Novo pacote modular [presets/taticas/Placas_Eden_Tactics.lua](presets/taticas/Placas_Eden_Tactics.lua) (102 entradas) e opção marcada por padrão no Passo 3 do Configurador Visual ([docs/index.html](docs/index.html)) e no instalador ([instalar.ps1](instalar.ps1)), configurando prioridade alta (`TACT_ATTACK_H`, peso `2`) para todos os monstros das missões de caça dos livros **10+, 26+, 51+, 70+ e 91+** do [Éden AureumRO](https://wiki.aureumro.com/wiki/%C3%89den_AureumRO).
- **🏴 Atacar Players Rivais — Bandeira de Facções / `@pk` (`PVPmode`)**:
  - Novo botão no Passo 2 do Configurador Visual (`🏴 Atacar Players Rivais (Bandeira de Facções / @pk)`) gerando `PVPmode` em `H_Config.lua` e `M_Config.lua`.
  - Motor [USER_AI/AI_main.lua](USER_AI/AI_main.lua) aprimorado com `IsPlayerActor(id)` compatível com rAthena/Hercules (Aether, Tártaro, Renegado):
    - Com `PVPmode = 0`, nunca ataca jogadores mesmo que o servidor marque `IsMonster(player) == 1`.
    - Com `PVPmode = 1`, ataca jogadores rivais hostis, que estejam atacando você/amigos ou que você esteja focando — protegendo sempre o dono e amigos.
    - `TryAureumSpecialSkill()` pula automaticamente **Bioexplosão (`8016`)** e **S.B.R.44 (`8012`)** contra jogadores (pois só acertam monstros no AureumRO), usando *Capricho* / *Pica-Pau* e golpes básicos imediatamente.
- **🔎 Banco de Dados Expandido até o Episódio 13.3 — El Dicastes ([docs/index.html](docs/index.html))**:
  - Busca por nome/ID no Passo 3 expandida para **518 monstros e mini-bosses/MVPs em PT-BR** até o **Episódio 13.3 (El Dicastes)** (Campos Clássicos, Glast Heim, Torre do Relógio, Tartaruga, Magma, Niflheim, BioLab 1–3, Juperos, Lago do Abismo, Thanatos, Kiel, Rachel, Caverna de Gelo, Thor, Ilha Esquecida, Moscóvia, Morroc, Brasilis, Ash Vacuum/Splendide/Manuk, Nidhogg e Scarabas de El Dicastes) — sem monstros de 3rd/4th pós-13.3, exibindo até 18 resultados por busca.
- **Testes**: adicionado **Teste 26 (PvP Facções)** e validação do pacote `Placas_Eden_Tactics.lua` em [tests/run_tests.lua](tests/run_tests.lua) (**119/119 testes passando**).
### Corrigido
- **Estabilidade do Salvamento Direto no Firefox ([docs/AureumAIConfigServer.ps1](docs/AureumAIConfigServer.ps1), [docs/index.html](docs/index.html), [instalar.ps1](instalar.ps1))**:
  - `HttpListener` blindado com `try/catch` no `GetContext()`, `$res.KeepAlive = $false`, limpeza automática do atributo `ReadOnly` antes de sobrescrever `.lua`, e `Poll` de 500 ms no fallback `TcpListener`.
  - `saveFilesSmart()` agora faz 1 nova tentativa automática em caso de reset transitório de socket `localhost` e exibe a mensagem real do erro (além de `if errorlevel 1 pause` no `Abrir_Configurador.bat`).

---

## [v2.6.1] — 2026-11-28
### Melhorado
- **Proteção de Lealdade com controle duplo ([docs/index.html](docs/index.html))**:
  - Adicionado 2º controle deslizante na mesma caixa para ajustar livremente tanto o HP de recuo (`SurvivalRetreatHP`, padrão `20%`) quanto o HP de retorno ao combate (`SurvivalResumeHP`, padrão `55%`), mantendo automaticamente pelo menos `+15%` de folga para evitar efeito ioiô.
  - Ambos os valores agora atualizam em tempo real no texto descritivo do botão e na barra de resumo inferior.

---

## [v2.6.0] — 2026-11-28
### Adicionado
- **Suporte nativo às Habilidades Reformuladas do AureumRO ([wiki.aureumro.com/wiki/Homúnculos](https://wiki.aureumro.com/wiki/Hom%C3%BAnculos))**:
  - **💥 Vanilmirth evoluído — Bioexplosão (`HVAN_EXPLOSION = 8016`, Prioridade #1)**: dispara Bioexplosão Nv. 3 (1500% ATQM em área 9×9, alcance 9, sem morte nem perda de lealdade) antes do Capricho, escolhendo automaticamente o alvo que maximiza monstros atingidos na explosão 9×9. Respeita recarga de 10 s (usando Capricho no intervalo) e **reseta o delay automaticamente ao telar / usar Asa de Mosca**!
  - **💥 Filir evoluído — S.B.R.44 (`HFLI_SBR44 = 8012`, Prioridade #1)**: dispara S.B.R.44 Nv. 3 (5400% ATQ + crítico, sem perda de lealdade) como prioridade #1 a cada 10 s e **reseta o delay automaticamente ao telar**!
  - **⚡ Lif — Cura Rápida (`AureumLifFastHeal = 1`)**: ajusta a recarga da Cura pelas Mãos (`HLIF_HEAL`) para **1 segundo** (cura dobrada e sem poção), com limiar padrão otimizado (`HealOwnerHP = 85`, `HealSelfHP = 70`).
  - Novos botões dedicados no Configurador Fácil ([docs/index.html](docs/index.html)) e descrições atualizadas dos 4 Homúnculos Transclasse.
  - Adicionado **Teste 25** em `tests/run_tests.lua` (**113/113 testes passando**).

---

## [v2.5.3] — 2026-11-28
### Corrigido
- **Salvamento Direto em `AI\USER_AI` ([docs/AureumAIConfigServer.ps1](docs/AureumAIConfigServer.ps1), [docs/index.html](docs/index.html), [instalar.ps1](instalar.ps1))**:
  - Servidor local atualizado para usar `HttpListener` (`http://localhost:<porta>/`, multi-conexão via `http.sys`, imune a travamento de *preconnect* do Chrome/Edge) com fallback automático para `TcpListener` não-bloqueante (`Poll` de 250 ms).
  - Novo endpoint `POST /api/save-file?name=<arquivo>` gravando os bytes UTF-8 puros diretamente (eliminando falhas de serialização JSON no PowerShell 5.1) e exibindo confirmação com horário e caminho exato na barra verde.
  - `Abrir_Configurador.bat` agora grava o caminho absoluto normalizado da pasta `AI\USER_AI` escolhida na instalação.
- **Campo de ID no Passo 3 ([docs/index.html](docs/index.html))**: largura aumentada para `140px` e setas nativas removidas para que `ID (ex: 1039)` não apareça cortado.

---

## [v2.5.2] — 2026-11-28
### Corrigido
- **Resposta instantânea em monstros afastados ao telar ([USER_AI/AI_main.lua](USER_AI/AI_main.lua))**:
  - Corrigido o bug clássico do AzzyAI em que `OwnerPosX[1..10]` ficava dessincronizado por 10 ticks (~1,5 s) após Asa de Mosca, Teleporte no mesmo mapa ou troca de mapa, reduzindo temporariamente o alcance de detecção de `StationaryAggroDist` (12–14 células) para `MobileAggroDist` (5–7 células).
  - Ao detectar spawn (`OwnerPosX[10] == 0`) ou salto de teleporte (`> 8 células` em 1 tick), o histórico `OwnerPosX/Y` e `MyPosX/Y` é sincronizado imediatamente e estados obsoletos de combate/perseguição são limpos para engajar monstros no novo local já no **1º tick (0 ms)**.
  - `OnCHASE_ST()` agora dispara a skill à distância (*Capricho* / *Pica-Pau*) e já envia `Move()` no mesmo tick para se aproximar sem esperar o ciclo seguinte.
### Documentação & GitHub
- `README.md` totalmente reescrito com todas as implementações (Transclasse, Mercenários, Homúnculos S, Configurador com salvamento direto e 108 testes).
- Criado `CHANGELOG.md` completo (`v2.0.0` até `v2.5.2`) e atualizados os metadados do repositório no GitHub.

---

## [v2.5.1] — 2026-11-28
### Corrigido / Melhorado
- **Seletor de Monstros sem ambiguidade ([docs/index.html](docs/index.html))**:
  - Separada a opção **`🎯 Focar Primeiro (Prioridade Alta)`** (`TACT_ATTACK_H`, peso `2`) da opção **`É MVP`** (`TACT_ATTACK_TOP`), impedindo que monstros comuns priorizados acionem o congelamento de MVP (`AvoidMVPMode = 1`).
  - `MyTact[0]` ajustado para `TACT_ATTACK_M` para que monstros priorizados (`TACT_ATTACK_H`) sejam realmente focados antes dos monstros comuns.
  - O rótulo da opção MVP no seletor e na tabela de monstros customizados agora se adapta dinamicamente ao modo escolhido no Passo 2 (`🥶 É MVP (Congelar ao ver)`, `🚫 É MVP (Ignorar chefe)` ou `👑 É MVP (Foco Máximo + Modo Boss)`).
  - Monstros comuns selecionados pela busca por nome já vêm pré-selecionados como `🎯 Focar Primeiro (Prioridade Alta)`.

---

## [v2.5.0] — 2026-11-28
### Adicionado
- **⚡ Ataque + Skill Instantâneos ao Telar (0 ms)**:
  - `SpawnDelay` alterado para `0` por padrão em `H_Config.lua`, `M_Config.lua`, todos os presets e no configurador visual.
  - `doInit()` garante `FastChange_I2C`, `FastChange_C2A`, `FastChange_F2I`, `FastChange_A2C` ativos e `FastChangeLimit >= 3`.
  - `OnCHASE_ST()` envia `DoSkill()` + `Attack()` juntos sem sobrescrever o cast com `Move()` no mesmo tick.
  - Adicionado Teste 24 em `tests/run_tests.lua` validando reação em 0 ms pós-teleporte (distância de skill e corpo-a-corpo).
- **💾 Salvamento Direto na Pasta da Instalação (`AI\USER_AI`)**:
  - Criado servidor local leve [docs/AureumAIConfigServer.ps1](docs/AureumAIConfigServer.ps1) (`127.0.0.1` via `TcpListener`, sem precisar de permissão de Administrador, com whitelist estrita de arquivos `.lua`).
  - `instalar.ps1` injeta o caminho da instalação no `AureumAIConfig.html`, gera `Abrir_Configurador.bat` dentro de `AI\USER_AI` e oferece abrir o configurador ao final da instalação.
  - Botão principal muda automaticamente para **`💾 Salvar direto em AI\USER_AI (2 arquivos)`** quando aberto via `Abrir_Configurador.bat`.
### Corrigido
- **🎨 Padronização de Fontes e Quebras de Texto ([docs/index.html](docs/index.html))**:
  - Corrigidas regras CSS (`.choice-card strong`, `.toggle-card strong`, `.pack-card strong`) que tornavam `<strong>` inline dentro de descrições em blocos com quebra de linha (`20%`, `o mesmo alvo em que você bater`, `Para que serve:`).
  - Padronizados família tipográfica, suavização de fontes, tamanhos (`0.92rem` títulos / `0.82rem` descrições) e espaçamentos.

---

## [v2.4.2] — 2026-11-28
### Adicionado
- **Presets Transclasse prontos em `presets/`**:
  - `presets/Filir_Transclasse_Config.lua`
  - `presets/Vanilmirth_Transclasse_Config.lua`
  - `presets/Amistr_Transclasse_Config.lua`
  - `presets/Lif_Transclasse_Config.lua`
- **Instalador atualizado ([instalar.ps1](instalar.ps1))**:
  - Etapa 2 agora destaca os 4 Homúnculos Transclasse logo de início (`Vanilmirth` como padrão).
  - Homúnculos S separados no submenu `[5]`.
  - Opção `[6]` preserva automaticamente o `H_Config.lua` anterior do backup ao atualizar apenas a IA/configurador.

---

## [v2.4.1] — 2026-11-28
### Adicionado
- **💃 Dance Attack (ASPD)** ativado por padrão (`UseDanceAttack = 1` e `Berserk_Dance = 1`) em `H_Config.lua`, presets de combate e configurador visual (com botão dedicado no Passo 2, oculto na aba de Mercenários).
- Adicionado Teste 23 em `tests/run_tests.lua` validando sequência `Move -> Attack -> Move` do Dance Attack.

---

## [v2.4.0] — 2026-11-28
### Adicionado
- **❤️ Proteção de Lealdade / Modo Sobrevivência (`SurvivalRetreatHP` + `SurvivalResumeHP`)**: recua para perto do dono quando o HP cai abaixo do limite, prioriza autocura/defesa e só volta a atacar ao recuperar o HP configurado (com histerese).
- **🤝 Modo Guarda-Costas / Foco Sincronizado (`AssistOwnerMode`)**: impede puxar monstros passivos aleatórios e foca imediatamente o alvo atacado pelo dono ou quem atacar dono/companheiro.
- **📏 Seletor Visual de Raio de Caça** (Curto: 6 / Médio: 10 / Largo: 14 células) no configurador web.
- **🔎 Busca de Monstros por Nome** (sem acento e por ID) no Passo 3 do configurador web.
- **💾 Múltiplos Perfis Salvos no Navegador (`localStorage`) + Botão `↺ Restaurar Padrão`**.
- Adicionados Testes 21 e 22 em `tests/run_tests.lua`.

---

## [v2.3.1] — 2026-11-28
### Melhorado
- Descrições detalhadas em PT-BR no Passo 3 explicando para que serve cada pacote de táticas, com texto dinâmico para pacotes de MVP conforme a opção de `AvoidMVPMode` escolhida no Passo 2.
- Removido artefato temporário `luac.out` e adicionado `.gitignore`.

---

## [v2.3.0] — 2026-11-28
### Adicionado
- **🥶 Proteção Pós-Teleporte contra MVPs (`AvoidMVPMode`)**:
  - `0` = combate normal contra MVPs.
  - `1` = congela totalmente ao ver qualquer MVP vivo na tela (0 ações — preserva invulnerabilidade pós-teleporte).
  - `2` = ignora MVPs e continua caçando monstros comuns.
- Adicionado Teste 20 em `tests/run_tests.lua`.

---

## [v2.2.1] — 2026-11-28
### Corrigido
- **Correção crítica para servidores rAthena / Hercules**: monstros com GID `>= 110.000.000` (`> MagicNumber2`) deixaram de ser classificados como jogadores (`AI_main.lua` + `H_Extra.lua`).
- `MyTact[0]` atualizado para `CLASS_BOTH` e `AttackSkillReserveSP = 0` para disparo imediato de skills Transclasse (*Capricho*, *Pica-Pau*).
- Adicionado Teste 19 em `tests/run_tests.lua`.

---

## [v2.2.0] — 2026-11-28
### Adicionado
- **Suporte completo a Mercenários / Assistentes (`/merai`)** no configurador visual com 4 perfis (`Arqueiro`, `Espadachim`, `Lanceiro` e `Suporte`) gerando `M_Config.lua` e `M_Tactics.lua`.

---

## [v2.1.0] — 2026-11-28
### Melhorado
- Redesign completo do configurador visual ([docs/index.html](docs/index.html)) em modo passo-a-passo lúdico para iniciantes, destacando **Homúnculos Transclasse** (`Filir`, `Vanilmirth`, `Amistr`, `Lif`) e separando **Homúnculos S** para expansão futura.
- Instalador e workflow de release passam a copiar `docs/index.html` automaticamente como `AI\USER_AI\AureumAIConfig.html`.

---

## [v2.0.1] — 2026-11-27
### Corrigido
- Corrigido `DriveNotFoundException` no PowerShell 5.1 em PCs sem unidade `D:` (`instalar.ps1`).
- Adicionado seletor gráfico de pasta (`-STA` em `instalar.bat`) e codificação UTF-8 BOM + CRLF para acentuação perfeita no Windows.

---

## [v2.0.0] — 2026-11-27
### Adicionado
- Tradução completa para PT-BR e otimização do motor AzzyAI 1.56 com compatibilidade estrita Lua 5.0 e Lua 5.1.
- **Modo Boss Dinâmico (`DynamicBossMode`)**, **Reação a Cast de MVP (`BossCastReact`)**, **Gestão Dinâmica de SP (`DynamicSPScale`)**, **Piroclástico Inteligente (`SmartPyroclastic`)**, **Reaplicação de Debuffs (`ReapplyAttackDebuff`)** e **Desvio Inteligente de Obstáculos (`SmartObstacleAvoid`)**.
- **AoE 2D em `O(1)` (`GetBestAoECoord`)**, **Cache por Tick (`OnAIstart`)** e **Telemetria Opcional (`EnableTelemetry`)** em `USER_AI/H_Extra.lua`.
- Pacotes modulares de táticas (`Cheffenia`, `BioLab`, `Instancias`, `Farm_AFK`), presets de Homúnculos S, Configurador Web Visual, Instalador Automático Windows, suíte de testes automatizados e CI/Release ZIP via GitHub Actions.
