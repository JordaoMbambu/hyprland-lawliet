# Lawliet Ultime

Um ambiente de trabalho para o Hyprland 0.57 que se usa como o GNOME,
configurado em Lua nativo, com uma paleta creme de dia e azul-noite à noite,
que muda sozinha a horas fixas.

English version: [README.md](README.md) · Version française : [README.fr.md](README.fr.md)

![Lawliet Ultime, modo dia](screenshots/jour.png)

Nota: os comentários dos ficheiros de configuração, as mensagens dos scripts e
a ajuda dos atalhos no ecrã estão escritos em francês.

## 1. Galeria

| Dia | Noite |
|---|---|
| ![Modo dia](screenshots/jour.png) | ![Modo noite](screenshots/nuit.png) |

| Lançador | Janelas minimizadas, mostradas por cima do ambiente de trabalho escurecido (`SUPER + SHIFT + H`) |
|---|---|
| ![Lançador](screenshots/lanceur.png) | ![Janelas minimizadas](screenshots/fenetres-reduites.png) |

| Dock inteligente numa área de trabalho vazia | Ajuda dos atalhos (`SUPER + F1`) |
|---|---|
| ![Dock](screenshots/dock.png) | ![Ajuda dos atalhos](screenshots/raccourcis.png) |

| A paleta | Cores das pastas (dia: azul-aço, noite: dourado) |
|---|---|
| ![A paleta Lawliet, dia e noite](screenshots/palette.png) | ![Ícones de pastas em modo dia e noite](screenshots/dossiers.png) |

As capturas foram tiradas numa sessão aninhada e isolada, com uma pasta
pessoal nova e o exemplo de kitty da pasta `exemples/`. A barra superior fica
escondida até o rato tocar no topo do ecrã, por isso não aparece. O ecrã de
bloqueio é o do Noctalia e não é mostrado: não pode ser capturado.

## 2. O que o distingue

Cada ponto abaixo pode ser verificado no código.

- **Configuração Lua nativa e modular.** O `hyprland.lua` limita-se a carregar
  dez pequenos módulos de `config/hypr/lawliet/`. Um único ficheiro,
  `preferences.lua`, reúne o que o utilizador deve ajustar (aplicações,
  teclado, ecrãs, tamanhos, estilo).
- **Paleta de dia e de noite automática.** O Noctalia muda de tema às 07:00 e
  às 19:00 (`[location]` em `config.toml`, sem geolocalização). Um modelo
  reescreve o `couleurs_auto.lua`, e os contornos do Hyprland acompanham. GTK 3
  e 4, Qt e kitty são recoloridos pelo Noctalia. Um script (`scripts/mode.sh`)
  troca o tema de ícones e os fundos de ecrã organizados em pares
  `nome-jour` / `nome-nuit`.
- **Um único ficheiro de paleta.** Todas as cores vêm de
  `config/noctalia/palettes/Lawliet.json`. O `outils/contraste.py` mede o
  contraste WCAG de cada par de texto e fundo, e falha se algum for baixo.
- **Um rebordo 3D por baixo de cada janela, sem modificar o Hyprland.** É uma
  sombra nítida deslocada para baixo (`apparence.lua`).
- **Minimizar, como no GNOME.** O Hyprland não sabe minimizar: o `reduire.lua`
  guarda as janelas numa área à parte. `SUPER + H` minimiza, e uma janela
  restaurada volta à área de trabalho de onde veio.
- **Barra escondida, dock inteligente.** A barra superior aparece quando o rato
  toca no topo do ecrã. O dock fica visível numa área de trabalho vazia e
  esconde-se assim que se abre uma janela. Nenhum dos dois reserva espaço no
  ecrã.
- **Um menu de ecrãs como o Windows + P.** `SUPER + P` propõe: só o ecrã do
  portátil, duplicar, estender, só o ecrã externo (`ecrans.lua`). Os quatro
  modos foram testados. A configuração também volta a ligar o ecrã do portátil
  se o ecrã externo for desligado no modo "só o ecrã externo", mas esse caso
  não foi testado com um cabo realmente retirado.
- **Pastas cuja cor acompanha o modo.** O `outils/dossiers.py` cria dois
  pequenos temas de ícones que herdam do Papirus e só recolorem as pastas.
  Nada é escrito em `/usr/share`.
- **Atalhos que se documentam sozinhos.** Cada atalho é declarado com a sua
  descrição, e `SUPER + F1` mostra a lista gerada a partir dessas declarações.
- **Teclas das áreas de trabalho independentes da disposição do teclado.** As
  áreas 1 a 10 estão ligadas à posição das teclas (`code:10` a `code:19`):
  funcionam em AZERTY sem Shift.
- **Dois estilos e um modo de bateria.** `SUPER + F2` alterna entre plano
  (rebordo 3D) e vidro (desfoque, sombras suaves). `SUPER + F3` desliga as
  animações, o desfoque e a ondulação. As duas escolhas mantêm-se até ao fim
  da sessão, mesmo que a configuração seja recarregada.
- **Offline por omissão.** O Noctalia corre com `offline_mode = true`, sem
  telemetria, sem extensões e sem fontes de extensões.
- **Uma instalação que se pode desfazer.** Simulação, cópia de segurança datada
  de tudo o que é substituído, lista de tudo o que é criado, e um script de
  desinstalação.

## 3. Requisitos

| | |
|---|---|
| Hyprland | **0.57 ou mais recente**. A configuração é só em Lua, e o instalador recusa versões mais antigas. Testado com a 0.57.2. |
| Distribuição | **Fedora 44**. É a única testada, e o instalador só corre no Fedora (usa `dnf` e `rpm`). |
| Interface | Noctalia 5.4.1, dos repositórios do Fedora. |
| Sessão | Iniciada a partir do GDM como "Hyprland (uwsm-managed)". O GNOME continua instalado e utilizável. |

Instala primeiro o Hyprland (na máquina de teste vem deste repositório COPR):

```bash
sudo dnf copr enable lionheartp/Hyprland
sudo dnf install hyprland hyprland-uwsm
```

O instalador instala depois estes pacotes, com um único `sudo dnf install`:

```bash
sudo dnf install noctalia adw-gtk3-theme papirus-icon-theme qt6ct playerctl hyprpicker hyprlauncher flameshot
```

Devem já estar presentes: `python3`, `gsettings`, o tipo de letra
"Adwaita Sans", e as três aplicações por omissão do `preferences.lua` (kitty,
nautilus, firefox), que podes mudar. Opcionais: `python3-pillow` para o
`outils/avatar-rond.py`, o tipo de letra "JetBrains Mono" e o `tmux` para os
exemplos.

## 4. Instalação

**Antes de começar**, abre `config/hypr/lawliet/preferences.lua` e verifica a
disposição do teclado (francês AZERTY por omissão), as aplicações e os nomes
dos ecrãs.

1. A partir da tua sessão GNOME, vê o que vai acontecer e depois instala:

   ```bash
   bash 1-installer-depuis-gnome.sh --dry-run
   bash 1-installer-depuis-gnome.sh
   ```

2. Termina a sessão. No ecrã de início de sessão, clica no teu nome, depois na
   roda dentada, e escolhe **Hyprland (uwsm-managed)**.

3. No Hyprland, abre um terminal (`SUPER + Enter`) e corre a verificação:

   ```bash
   bash 2-configurer-dans-hyprland.sh
   ```

Para experimentar sem instalar, a partir do GNOME:
`bash outils/essai-isole.sh`. Tudo é instalado em `~/.cache/lawliet-essai` e o
Hyprland abre numa janela. Nesse ensaio, a tecla principal é Alt em vez de
Super.

### O que faz cada script

`1-installer-depuis-gnome.sh`:

1. verifica o Fedora, o Hyprland 0.57 ou mais recente, e a sessão uwsm;
2. instala os pacotes em falta (único uso de `sudo`);
3. guarda o que vai substituir em `~/.config/lawliet-sauvegardes/<data>/`,
   escreve lá o `restaurer.sh`, e o `crees.txt`, a lista dos ficheiros que
   cria e que não existiam antes;
4. substitui `~/.config/hypr`, copia a configuração do Noctalia para
   `~/.config/noctalia`, repõe os dois `gtk.css` e aponta o `qt6ct` para as
   cores do Noctalia;
5. copia os fundos de ecrã para `Fonds-ecran`, dentro da tua pasta de Imagens,
   cria os dois temas de ícones de pastas, usa os teus favoritos do GNOME para
   o dock, e neutraliza o serviço de utilizador `dunst`, se existir;
6. valida o resultado com `Hyprland --verify-config` e
   `noctalia config validate`.

Nunca escreve em `/etc` nem em `/usr`. As tuas configurações de kitty e tmux
não são tocadas, a não ser que acrescentes `--avec-kitty-tmux`, que instala os
exemplos da pasta `exemples/`. Outra opção: `--sans-paquets` (instalas tu os
pacotes). Pode ser corrido de novo sem risco: o resultado é o mesmo, e cada
execução acrescenta uma cópia de segurança.

`2-configurer-dans-hyprland.sh` não muda quase nada. Verifica que cada peça
está a correr (configuração, Noctalia, cores, notificações, portal, ecrãs),
aplica as cores uma primeira vez, e diz o que está mal se houver um problema.

## 5. Desinstalação

```bash
bash 3-desinstaller.sh --dry-run
bash 3-desinstaller.sh
```

O script repõe a cópia de segurança **mais antiga**, ou seja, o estado
anterior à primeira instalação: ficheiros de configuração, tema GTK, tema de
ícones, preferência claro ou escuro, e o serviço `dunst`. Remove os temas de
ícones de pastas e todos os ficheiros listados em `crees.txt`. A configuração
Lawliet não é destruída: fica posta de lado em
`~/.config/hypr.lawliet-retire-*` e `~/.config/noctalia.lawliet-retire-*`. Os
pacotes não são removidos.

Para voltar a uma cópia de segurança específica:
`bash ~/.config/lawliet-sauvegardes/<data>/restaurer.sh`.

## 6. Atalhos principais

`SUPER` é a tecla Windows. A lista completa está em
[RACCOURCIS.md](RACCOURCIS.md) (em francês), e no ecrã com `SUPER + F1`.

| Teclas | Ação |
|---|---|
| `SUPER` (toque) | Lançador de aplicações |
| `SUPER + Enter` | Terminal |
| `SUPER + E` / `SUPER + B` | Ficheiros / navegador |
| `SUPER + Q` | Fechar a janela |
| `SUPER + F` / `SUPER + SHIFT + F` | Maximizar / ecrã inteiro |
| `SUPER + H` / `SUPER + SHIFT + H` | Minimizar ou restaurar / ver as janelas minimizadas |
| `SUPER + W` | Flutuante ou em mosaico |
| `SUPER + setas` | Ir para a janela vizinha |
| `SUPER + SHIFT + setas` | Mover a janela |
| `SUPER + CTRL + setas` | Redimensionar |
| `SUPER + 1` a `0` (fila dos números) | Área de trabalho 1 a 10 |
| `SUPER + SHIFT +` fila dos números | Enviar a janela para essa área |
| `ALT + Tab` | Alternar entre janelas |
| `SUPER + N` | Definições rápidas e notificações |
| `SUPER + V` | Histórico da área de transferência |
| `SUPER + P` | Menu de ecrãs: duplicar, estender, um só ecrã |
| `SUPER + L` | Bloquear |
| `Print` / `SUPER + SHIFT + S` | Captura de uma zona |
| `SUPER + SHIFT + T` / `SUPER + CTRL + T` | Dia ou noite agora / voltar ao automático |
| `SUPER + F2` / `SUPER + F3` | Estilo plano ou vidro / modo de bateria |
| `CTRL + ALT + Delete` | Menu desligar, reiniciar, terminar sessão |

## 7. Personalização

- **As definições do dia a dia**: `~/.config/hypr/lawliet/preferences.lua`.
  Guarda o ficheiro e o Hyprland recarrega sozinho.
- **O fundo de ecrã**: põe duas imagens em `Fonds-ecran`, dentro da tua pasta
  de Imagens, com os nomes `qualquercoisa-jour.png` e
  `qualquercoisa-nuit.png` (a mesma extensão para as duas). Escolhe uma com
  `SUPER + SHIFT + W`. A outra entra em cena na mudança de modo.
- **As cores**: edita `~/.config/noctalia/palettes/Lawliet.json` e depois
  verifica os contrastes com `python3 outils/contraste.py`. Para as pastas,
  corre de novo o `outils/dossiers.py` com outras cores (`--help` mostra as
  opções).
- **As horas de mudança**: `sunrise` e `sunset` na secção `[location]` de
  `~/.config/noctalia/config.toml`.
- **Os atalhos**: em `raccourcis.lua`, acrescenta uma linha como
  `lier("SUPER + G", "Super + G", "Abrir o GIMP", cmd("gimp"))`. Também
  aparece na ajuda `SUPER + F1`. Os teus acrescentos pessoais podem ir para
  `lawliet/perso.lua`, carregado em último lugar se existir.
- **Os ecrãs**: em `preferences.lua`, ajusta `ecran_portable` e
  `ecran_externe_nom` (nomes dados por `hyprctl monitors all`),
  `ecran_externe` (`"droite"`, `"gauche"`, `"dessus"`, `"miroir"`, ou seja,
  direita, esquerda, por cima, espelho) e `frequence_externe` (`"preferred"`
  ou `"highrr"`). Para uma mudança temporária, usa `SUPER + P`.
- **A barra e o dock**: `~/.config/noctalia/config.toml`, ou a janela de
  definições (`SUPER + I`). O que se muda nessa janela fica guardado em
  `~/.local/state/noctalia/settings.toml` e tem prioridade sobre o
  `config.toml`.
- **kitty e tmux**: há exemplos de configuração em `exemples/`. Para que o teu
  kitty acompanhe o dia e a noite, acrescenta `include themes/noctalia.conf`
  no fim de `~/.config/kitty/kitty.conf`.

## 8. Resolução de problemas

1. **O Noctalia aparece com o aspeto de origem e mostra um assistente "Welcome
   to Noctalia".** Um único erro de sintaxe num ficheiro `.toml` faz com que
   toda a configuração seja ignorada. Corre `noctalia config validate`: indica
   o ficheiro e a linha.
2. **Não há notificações, ou aparecem com outro estilo.** Um programa de
   notificações mais antigo ficou com o lugar. Corre
   `systemctl --user mask dunst.service`, depois termina a sessão e volta a
   entrar.
3. **Os contornos das janelas não mudam de cor na passagem de dia para
   noite.** Verifica que `~/.config/hypr/lawliet/couleurs_auto.lua` existe.
   Correr `bash 2-configurer-dans-hyprland.sh` volta a escrevê-lo.
4. **Disposição do teclado errada, ou ecrã externo ignorado ou instável.** As
   duas coisas ajustam-se em `preferences.lua`. `hyprctl monitors all` dá os
   nomes dos ecrãs. Se a imagem ficar preta com
   `frequence_externe = "highrr"`, volta a `"preferred"`.
5. **Num portátil com leitor de impressões digitais, o ecrã de bloqueio só
   aceita a palavra-passe ao fim de cerca de 25 segundos.** No Fedora com o
   perfil de impressão digital, o serviço PAM usado pelo ecrã de bloqueio
   (`login`) espera pelo leitor antes de verificar a palavra-passe. Esta
   configuração já define `[lockscreen] fingerprint = false`. O resto da
   correção está fora deste projeto e mexe num ficheiro do sistema: na máquina
   de teste, `auth substack system-auth` foi trocado por
   `auth substack password-auth` em `/etc/pam.d/login`. Guarda uma cópia do
   ficheiro antes, e só o faças se conheceres o PAM.

Se a própria configuração estiver estragada, o Hyprland mantém três atalhos de
emergência: `SUPER + Q` abre um terminal, `SUPER + R` um lançador, `SUPER + M`
sai.

## 9. Estrutura dos ficheiros

```
1-installer-depuis-gnome.sh     instalação, a partir do GNOME (aceita --dry-run)
2-configurer-dans-hyprland.sh   verificação, a partir do Hyprland
3-desinstaller.sh               desinstalação, repõe a cópia de segurança
config/
  hypr/
    hyprland.lua                carrega os módulos abaixo, nada mais
    lawliet/
      preferences.lua           as tuas definições
      palette.lua               cores dos contornos, lidas em couleurs_auto.lua
      entrees.lua               teclado, rato, painel tátil, ambiente
      ecrans.lua                disposição dos ecrãs e menu SUPER + P
      apparence.lua             contornos, rebordo 3D, desfoque, estilos plano e vidro
      animations.lua            curvas e animações
      regles.lua                regras de janelas e de camadas
      reduire.lua               minimizar e restaurar
      raccourcis.lua            todos os atalhos e a ajuda SUPER + F1
      demarrage.lua             inicia o Noctalia, mensagem de boas-vindas
      perso.lua                 os teus acrescentos pessoais, carregados no fim
  noctalia/
    config.toml                 barra, dock, painéis, tema, horários
    palettes/Lawliet.json       a paleta
    templates/                  modelo das cores para o Hyprland
    scripts/mode.sh             ícones e fundo que acompanham o dia e a noite
exemples/
  kitty/                        exemplo de configuração do kitty e a sua imagem de fundo
  tmux/                         exemplo de configuração do tmux
fonds/                          fundos de ecrã (um par dia e noite)
icones/                         ícone do kitty usado pelo exemplo do kitty
outils/
  contraste.py                  verificação dos contrastes WCAG da paleta
  dossiers.py                   cria os temas de ícones de pastas
  avatar-rond.py                fotografia redonda para o ecrã de bloqueio
  essai-isole.sh                experimentar numa janela, a partir do GNOME
screenshots/
RACCOURCIS.md                   todos os atalhos (em francês)
ESSENTIEL.md                    o guia de dois minutos (em francês)
```

## 10. Créditos e licença

- [Hyprland](https://hypr.land/), pela equipa hyprwm: o gestor de janelas.
- [Noctalia](https://docs.noctalia.dev/): barra, dock, lançador, notificações,
  ecrã de bloqueio, fundo de ecrã, tema.
- [Tema de ícones Papirus](https://github.com/PapirusDevelopmentTeam/papirus-icon-theme)
  (GPL-3.0): os ícones das pastas são recoloridos na tua máquina a partir do
  pacote instalado, e a pré-visualização das pastas acima mostra ícones que
  derivam dele.
- [summer-day-and-night](https://github.com/MathisP75/summer-day-and-night),
  por MathisP75: a configuração que inspirou o contorno espesso, o rebordo 3D
  e a ideia do dia e da noite. Os seus fundos de ecrã não estão incluídos
  aqui: vai buscá-los a esse repositório se quiseres o par a condizer.
- adw-gtk3, qt6ct, kitty, tmux, Flameshot, hyprpicker, hyprlauncher.

O código, os scripts e os ficheiros de configuração estão sob a **licença
MIT**, copyright 2026 Lawliet06: ver [LICENSE](LICENSE). Mantém essa menção em
qualquer cópia.

As imagens de `fonds/`, `icones/` e `exemples/kitty/` mostram a personagem L
de Death Note. São fornecidas tal como estão, não estão cobertas pela licença
MIT, e Death Note pertence aos seus detentores de direitos.
