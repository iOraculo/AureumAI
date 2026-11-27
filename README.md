# AureumAI — IA Otimizada e Traduzida para Ragnarok Online (Dieter Lava Slide + Táticas MVP)

Este repositório contém uma versão **otimizada, corrigida e traduzida para português (PT-BR)** do **AzzyAI 1.56** para Homúnculos e Assistentes no Ragnarok Online, com foco especial em **Dieter** (**Errupção de Magma / Lava Slide**, **Cinzas Vulcânicas / Volcanic Ash** com reaplicação automática em MVPs), além de presets prontos para todos os Homúnculos S.

Compatível com clientes Ragnarok Online rodando **Lua 5.0** e **Lua 5.1** (servidores clássicos, renewal e private).

---

## ✨ Principais Recursos e Melhorias

- **100% em Português (PT-BR)**: comentários, configurações, táticas, logs e documentação traduzidos.
- **Controle configurável de KS (`AllowKS`)**: ative ou desative facilmente em `USER_AI/H_Config.lua` e `USER_AI/M_Config.lua`:
  - `AllowKS = 0` — Proteção contra KS ativada (`KS_NEVER` no padrão, ideal para servidores oficiais).
  - `AllowKS = 1` — KS liberado para monstros comuns (`KS_ALWAYS` no padrão), respeitando táticas individuais de MVPs.
  - `AllowKS = 2` — KS liberado globalmente em **todos os monstros** (inclusive MVPs), ideal para servidores private sem restrição de KS.
- **Dieter Lava Slide funcional**: mantém `UseDieterLavaSlide` ativo mesmo em clientes/servidores que retornam alcance `1` erroneamente em `GetV(V_SKILLATTACKRANGE)`.
- **Reaplicação automática de debuffs (`ReapplyAttackDebuff`)**: reaplica automaticamente **Cinzas Vulcânicas (Volcanic Ash)** em lutas longas contra MVPs assim que a duração expira.
- **Otimização de AoE em `O(1)` por célula (`USER_AI/H_Extra.lua`)**: `GetBestAoECoord` reescrito com Soma de Prefixos 2D para posicionar *Lava Slide*, *Volcanic Ash*, *Poison Mist* e *Xeno Slasher* no ponto de maior concentração de monstros sem queda de FPS.
- **Performance e Estabilidade**: redução expressiva de chamadas `GetV()`/`GetTick()`, eliminação de leituras repetidas em disco a cada tick, correção de bugs críticos do AzzyAI 1.56 (`UseSmartBulwark`, `CAST_REACT`, modos `7`/`9` em `OnPROVOKE_ST`, `convpriority`, `AdjustOpp`, `FailSkillUse`, `GetBestBrandishTarget`, entre outros).
- **Presets prontos por Homúnculo S**: arquivos configurados em `presets/` para **Dieter**, **Sera**, **Eira**, **Bayeri** e **Eleanor**.

---

## 📁 Estrutura do Repositório

```text
AureumAI/
├── USER_AI/                         # Arquivos prontos para copiar na pasta AI\USER_AI do jogo
│   ├── AI_main.lua                  # Motor principal otimizado, corrigido e traduzido
│   ├── H_Config.lua                 # Configuração padrão do Homúnculo (Dieter MVP)
│   ├── H_Tactics.lua                # Táticas de monstros e MVPs
│   ├── H_Extra.lua                  # Otimizações e correções extras sobre AzzyUtil.lua
│   ├── M_Config.lua                 # Configuração do Assistente / Mercenário
│   ├── M_Tactics.lua                # Táticas do Assistente / Mercenário
│   └── M_Extra.lua                  # Extensão para Assistente (reutiliza H_Extra.lua)
├── presets/                         # Configurações prontas por Homúnculo S
│   ├── Dieter_MVP_Config.lua
│   ├── Sera_Suporte_Config.lua
│   ├── Eira_Ofensivo_Config.lua
│   ├── Bayeri_Tank_Config.lua
│   └── Eleanor_Combo_Config.lua
├── tests/
│   └── run_tests.lua                # Suíte de testes automatizados e checagem Lua 5.0/5.1
└── .github/workflows/lua-ci.yml     # Integração contínua (GitHub Actions)
```

---

## ✅ Requisitos

Você precisa da instalação base do **AzzyAI original** antes de aplicar os arquivos da pasta `USER_AI` deste repositório.

---

## 📦 Instalação — Passo a Passo

### 1. Baixe o AzzyAI original

- Acesse: [https://github.com/SpenceKonde/AzzyAI](https://github.com/SpenceKonde/AzzyAI)
- Clique em `Code > Download ZIP`
- Extraia o conteúdo.

### 2. Copie para a pasta do Ragnarok

- Localize a pasta `USER_AI` dentro do arquivo extraído.
- Copie a pasta `USER_AI` para dentro da pasta `AI` no diretório do seu **Ragnarok Online**.
  Exemplo de caminho:
  ```text
  C:\Gravity\Ragnarok\AI\USER_AI
  ```

> Se a pasta `AI` não existir, crie-a manualmente.

### 3. Aplique os arquivos do AureumAI

- Baixe este repositório (`Code > Download ZIP` ou `git clone`).
- Copie todos os arquivos da pasta `USER_AI/` deste repositório e **substitua os arquivos correspondentes na pasta `AI\USER_AI` do jogo.**

---

## ⚙️ Personalização Rápida

### Ativar ou Desativar KS (`AllowKS`)

Abra `USER_AI/H_Config.lua` (ou `USER_AI/M_Config.lua`) e ajuste a opção `AllowKS`:

```lua
-- 0 = Desativado (respeita proteção contra KS)
-- 1 = Ativado para monstros comuns (mantém KS_NEVER em MVPs)
-- 2 = Ativado globalmente (ignora KS em todos os monstros, inclusive MVPs)
AllowKS = 1
```

### Usar um Preset de Outro Homúnculo S

Escolha o arquivo desejado na pasta `presets/` (por exemplo, `presets/Sera_Suporte_Config.lua`), copie-o para `USER_AI/` e renomeie para `H_Config.lua`.

### Reaplicação de Cinzas Vulcânicas em MVPs Longos

Em `USER_AI/H_Config.lua`:

```lua
ReapplyAttackDebuff      = 1  -- 1 = reaplica automaticamente; 0 = aplica apenas 1 vez por alvo
AttackDebuffReapplyDelay = 0  -- 0 = usa a duração padrão da skill (20s em Cinzas Vulcânicas nv. 5)
```

---

## 🧪 Ativando a IA no Jogo

No chat do jogo, digite:

```text
/hoai
```

Para assistentes (mercenários), digite também:

```text
/merai
```

---

## 🛠️ Testes Automatizados

Para validar sintaxe, compatibilidade Lua 5.0/5.1, táticas, presets e comportamento da IA localmente:

```bash
lua5.1 tests/run_tests.lua
```

---

## 🤝 Créditos

- AzzyAI original criado por [Dr. Azzy (Spence Konde)](https://github.com/SpenceKonde/AzzyAI)
- Configuração funcional (Lava Slide) ajustada sem afetar as funcionalidades da AzzyAI **[Eukanhart]**

---

## 📜 Licença

Distribuído sob a licença [CC BY-NC 4.0](https://creativecommons.org/licenses/by-nc/4.0/).
Você pode compartilhar e modificar, **mas é proibido o uso comercial** deste conteúdo.
