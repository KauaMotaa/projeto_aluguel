# Instalar do zero, no Windows

Para quem está num computador novo, sem nada instalado. Leva uns 40 minutos,
e quase tudo é tempo de download.

Se o Flutter e o Python **já estão instalados**, pule para o
[COMECE_AQUI.md](COMECE_AQUI.md), que é bem mais curto.

## O que vai ser instalado, e por quê

| Programa | Para quê |
| --- | --- |
| Git | baixar o projeto do GitHub |
| Android Studio | o SDK do Android e o emulador — e traz o Java junto |
| Flutter | compilar o app |
| Python | rodar o MockServer |

Você **não** precisa instalar Java separado. O Flutter usa o que vem dentro
do Android Studio.

---

## 1. Git, Android Studio e Python

No PowerShell:

```powershell
winget install --id Git.Git -e
```

```powershell
winget install --id Google.AndroidStudio -e
```

```powershell
winget install --id Python.Python.3.13 -e
```

> **Feche o PowerShell e abra outro** depois de instalar. Os programas só
> entram no `PATH` em terminais abertos daí em diante — é a causa número um
> de "mas eu acabei de instalar".

Confira:

```powershell
git --version; python --version
```

## 2. Flutter

O Flutter **não tem pacote no winget** — procurar por "flutter" lá só
devolve aplicativos feitos com ele. A instalação é manual:

1. Baixe o `.zip` em <https://docs.flutter.dev/get-started/install/windows>
2. Extraia em **`C:\flutter`**

Sobre a pasta, três armadilhas reais:

- **sem espaços no caminho** — nada de `Arquivos de Programas`;
- **fora do OneDrive** — não use `Documentos` se o OneDrive sincroniza ela,
  porque a sincronização corrompe o SDK no meio de um build;
- **fora de `C:\Program Files`** — o Flutter escreve na própria pasta, e lá
  ele não tem permissão.

Depois, coloque `C:\flutter\bin` no `PATH`:

1. Tecla Windows → digite "variáveis de ambiente" → *Editar as variáveis de
   ambiente do sistema*
2. Botão **Variáveis de Ambiente**
3. Em *Variáveis de usuário*, selecione **Path** → **Editar** → **Novo**
4. Cole `C:\flutter\bin` → OK em tudo

**Abra um PowerShell novo** e confira:

```powershell
flutter --version
```

## 3. O SDK do Android e o emulador

Abra o Android Studio uma vez e deixe ele baixar o SDK sozinho na primeira
execução. Depois, na tela inicial:

1. **More Actions** → **SDK Manager** → aba **SDK Tools** → marque
   **Android SDK Command-line Tools (latest)** → Apply.
   Sem isso o `flutter doctor` reclama e as licenças não têm como ser
   aceitas.
2. **More Actions** → **Device Manager** → **Create Device** → escolha o
   **Pixel 6** → avance até Finish.

## 4. Aceitar as licenças do Android

```powershell
flutter doctor --android-licenses
```

Responda `y` em todas. São várias. Sem isso o build do Android falha.

## 5. Conferir se está tudo de pé

```powershell
flutter doctor
```

O que importa é **Flutter** e **Android toolchain** com `[√]`.

Duas linhas que podem aparecer e **não atrapalham este projeto**:

- `[X] Visual Studio` — só serve para compilar app de Windows. O trabalho é
  de Android.
- `[!] Android Studio` reclamando de plugin — o build não depende disso.

---

## 6. Baixar o projeto

```powershell
git clone https://github.com/KauaMotaa/projeto_aluguel.git
```

```powershell
cd projeto_aluguel
```

## 7. Subir o MockServer

Sem ele o app abre, mas não tem o que mostrar. Num PowerShell **só para
isso**, que fica aberto:

```powershell
cd api_mock
```

```powershell
python -m venv .venv
```

```powershell
.venv\Scripts\python -m pip install -r requirements.txt
```

```powershell
.venv\Scripts\python -m uvicorn main:app --reload --host 0.0.0.0 --port 8000
```

Confira abrindo <http://localhost:8000/docs> no navegador. **Deixe esse
terminal aberto.**

O `--host 0.0.0.0` é o que permite o emulador e o celular enxergarem a API.
Sem ele, só o próprio computador acessa.

## 8. Rodar o app

Em **outro** PowerShell:

```powershell
cd projeto_aluguel\aluguel_app
```

```powershell
flutter emulators --launch Pixel_6
```

Espere o Android terminar de iniciar e então:

```powershell
flutter run
```

O primeiro build demora alguns minutos; os seguintes são rápidos.

Entre com `kaua@exemplo.com` (proprietário) ou `maria@exemplo.com`
(inquilino), senha `123456` nos dois.

### Em celular físico, em vez do emulador

Celular e computador no **mesmo Wi-Fi**. Descubra o IP da máquina com
`ipconfig` (procure *Endereço IPv4*) e passe na hora de rodar:

```powershell
flutter run --dart-define=API_URL=http://192.168.0.15:8000/api/v1
```

Troque pelo seu IP de verdade. Na primeira vez o firewall do Windows
costuma perguntar sobre a porta 8000 — libere.

O motivo de ser diferente: o app vem apontado para `10.0.2.2`, que é o
apelido que **o emulador** usa para falar com o computador que o hospeda.
No celular esse endereço não existe.

---

## Problemas comuns

**"flutter não é reconhecido como nome de cmdlet"** — ou o `C:\flutter\bin`
não entrou no `PATH`, ou o terminal foi aberto antes. Abra um novo.

**"Não consegui falar com o servidor"** no app — o MockServer não está
rodando, ou o endereço está errado. Confira se o terminal do uvicorn ainda
está aberto e se ele subiu com `--host 0.0.0.0`.

**O build do Android falha falando de licença** — faltou o passo 4.

**O emulador não aparece em `flutter devices`** — ele ainda está iniciando.
A primeira inicialização é lenta.

**Os dados somem quando reinicio o MockServer** — é de propósito. Ele guarda
tudo em memória, e reiniciar devolve o cenário ao estado inicial. Útil para
refazer a demonstração do zero.
