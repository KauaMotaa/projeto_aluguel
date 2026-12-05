# Projeto de Mobile II — app de gestão de aluguel

Duas partes, nesta pasta:

| Pasta | O que é |
| --- | --- |
| `api_mock/` | backend mock em FastAPI, com o cálculo do rateio |
| `aluguel_app/` | app Flutter em MVVM |

Suba o mock primeiro: sem ele o app abre, mas não tem o que mostrar.

---

## 1. Subir o mock

```bash
cd api_mock
pip install -r requirements.txt
uvicorn main:app --reload --host 0.0.0.0 --port 8000
```

Confira em http://localhost:8000/docs. Deixe esse terminal aberto.

O `--host 0.0.0.0` é o que permite o celular e o emulador enxergarem a API.
Sem ele, só o próprio computador acessa.

Nesta máquina já existe um ambiente pronto em `api_mock/.venv` (ignorado
pelo git, montado com Python 3.13), e dele dá para subir direto, sem
instalar nada:

```bash
cd api_mock
.venv/Scripts/python -m uvicorn main:app --reload --host 0.0.0.0 --port 8000
```

Um aviso para quando você for instalar do zero em outro lugar: em Python
3.15 o extra `uvicorn[standard]` não compila, porque o `pyyaml` dele pede o
compilador C da Microsoft. Nesse caso instale `fastapi`, `uvicorn` e
`pydantic` sem extras — o `--reload` funciona igual, só usa o vigia por
data de arquivo em vez do nativo. Em 3.12 ou 3.13 o `requirements.txt`
instala inteiro, sem contorno.

## 2. Baixar as dependências

A pasta `android/` **vem no repositório**, então não há passo de geração:

```bash
cd aluguel_app
flutter pub get
```

Os arquivos que são da máquina de quem gerou — o `local.properties` com o
caminho do SDK, o wrapper do Gradle, o registrador de plugins — ficam fora
do git, e o Flutter os regenera no primeiro build. É o `android/.gitignore`
que o próprio Flutter escreve que cuida disso.

> Se quiser rodar em **iOS, web ou desktop**, aí sim precisa gerar a pasta
> daquela plataforma: `flutter create . --platforms=web --project-name aluguel_app`.
> O `flutter create .` numa pasta que já tem `lib/` **não apaga o seu
> código** — ele só preenche o que está faltando.

## 3. Rodar

**No emulador Android**, direto:

```bash
flutter run
```

Já está apontado para `http://10.0.2.2:8000/api/v1`, que é o apelido que o
emulador usa para falar com o computador que o hospeda. Dentro do emulador,
`localhost` é o próprio emulador — por isso não funciona.

**No celular físico**, pegue o IP do seu computador na rede e passe na hora
de rodar. Celular e computador precisam estar no mesmo Wi-Fi:

```bash
# descubra o IP: ip addr (Linux) ou ipconfig (Windows)
flutter run --dart-define=API_URL=http://192.168.0.15:8000/api/v1
```

Troque `192.168.0.15` pelo seu IP de verdade.

**No navegador**, para quando não há emulador à mão — numa máquina fraca,
ou para mostrar o app em tela compartilhada. Gere a pasta `web/` uma vez
(ela fica fora do git) e sirva o build:

```bash
flutter create . --platforms=web --project-name aluguel_app
flutter build web --release --dart-define=API_URL=http://localhost:8000/api/v1
python -m http.server 5000 --directory build/web
```

Abra http://localhost:5000. Use **`--release`**: o modo de depuração na web
compila por outro caminho e abre em segundos contados, não em instantes.

Na web o app se desenha como um aparelho no meio da janela, em 412 px de
largura, com a borda arredondada e uma sombra — é a `MolduraDeCelular`, em
`core/widgets/`. A largura existe porque a interface foi desenhada para
telefone e esticada num monitor não se parece com o que foi projetado. A
margem e a sombra existem por um motivo menos óbvio: sem enxergar onde a
tela do aparelho termina, a lista encostada na borda inferior da janela
parece conteúdo cortado, e ninguém supõe que ela rola. Para rolar, o
cursor precisa estar dentro do aparelho.

O build da web é servido por um servidor de arquivos comum, que guarda em
cache com folga. Depois de reconstruir, se a tela não mudar, sirva numa
porta nova ou recarregue ignorando o cache (Ctrl-Shift-R).

## 4. Entrar

| Perfil | Email | Senha |
| --- | --- | --- |
| Proprietário | `kaua@exemplo.com` | `123456` |
| Inquilino | `maria@exemplo.com` | `123456` |

A tela de login já vem preenchida com o proprietário. Trocar de perfil não
pede reiniciar o app: o ícone de sair, no canto do cabeçalho, volta para o
login. O app escolhe a tela pelo perfil que o login devolve — proprietário
vai para o painel, inquilino vai para o painel dele.

---

## O que o app faz

O login decide a tela: proprietário e inquilino veem sistemas diferentes.

### Proprietário

O painel lista as unidades agrupadas por ponto, com subtotal de cada um, o
total faturado no mês e quanto disso está em aberto ou já foi recebido. O
mês fica no cabeçalho e é o único filtro do app: a lista de meses vem da
API, e o app abre no mais recente que tem lançamento.

O ciclo do mês tem três etapas. As **leituras** registram água e energia de
cada unidade, com a leitura anterior ao lado. A **fatura da concessionária**
registra o valor da conta e o consumo do relógio geral, um par por medidor.
A **prévia do fechamento** mostra o rateio calculado unidade por unidade e
os alertas que impedem fechar — fatura faltando, leitura faltando, medidor
que andou para trás. Confirmada, ela gera uma cobrança por contrato ativo.

Cada cobrança pode ser compartilhada com o inquilino pelo menu de
compartilhamento do sistema, ou ter o pagamento registrado — inclusive
parcial. O cadastro cobre unidade nova, que nasce vaga, e o contrato que a
aluga, com inquilino já cadastrado ou um nome novo.

### Inquilino

Vê as próprias cobranças com a conta explicada: cada parcela mostra quanto
o submedidor marcou, quanto coube de área comum e o preço da unidade de
consumo naquele mês. O histórico de consumo aparece em gráfico, com a
comparação com o mês anterior. Ele pode guardar o comprovante e avisar que
pagou — o que não quita a cobrança, apenas avisa o proprietário.

### O cenário que o mock carrega

Dois pontos. O primeiro, **Rua das Palmeiras, 240**, tem quatro unidades
(uma vaga) com leituras e faturas de novembro lançadas: fecha sem
pendência. O segundo, **Quadra 104 Sul**, está sem leituras e sem faturas,
e serve para ver os alertas da prévia. Setembro e outubro já vêm fechados,
para o histórico do inquilino não abrir vazio.

## Testes automatizados

Antes de abrir o app, dá para conferir que a lógica está de pé sem subir
nada — nem o mock, nem emulador:

```bash
cd aluguel_app
flutter test
```

São 131 testes. Eles trocam o cliente HTTP por um de mentira, então passam
pela conversão de JSON e pelo tratamento de erro de verdade. Detalhe do
que cobrem em [`aluguel_app/README.md`](aluguel_app/README.md).

O rateio tem os seus, em Python:

```bash
cd api_mock
.venv\Scripts\python -m pip install -r requirements-dev.txt
.venv\Scripts\python -m pytest -q
```

## Regras que a tela não explica sozinha

**Leitura menor que a anterior é recusada nos dois lados.** O app desabilita
o botão e a API devolve 422. A repetição é de propósito: o app evita a
viagem, a API garante a integridade de quem chamar por fora.

**Consumo da fatura abaixo da soma dos submedidores é barrado no campo.**
Essa a API não pega na entrada — ela aceita o lançamento e só acusa depois,
na prévia, com `consumo_medido_acima_da_fatura`. Barrar no campo evita
lançar, ir fechar e descobrir lá que não dá.

**Consumo fora do padrão é aviso, não erro.** Acima de três vezes a média
daquele medidor, o campo fica âmbar e o botão continua ligado. A regra de
"não pode ser menor que a anterior" não pega o erro mais comum, que é a
tecla a mais: 3650 no lugar de 365 passa por ela. Mas um mês de consumo
alto também acontece de verdade, e quem decide é quem está lançando.

**Sem sinal, a leitura fica guardada no aparelho.** Ler submedidor é na
garagem, no quadro de luz. A tela abre com o que foi carregado da última
vez, o lançamento responde "Guardado no aparelho" em vez de erro, e a
pendência sobe quando a rede volta. Falha de rede vira fila; recusa do
servidor não, porque repetir daria o mesmo erro.

**Unidade nova trava o fechamento até ter leitura.** Ela entra na divisão
do consumo comum, e fechar sem a leitura dela jogaria a conta daquela
kitnet nos vizinhos.

**Nome de unidade repetido no mesmo ponto é barrado só pelo app.** A API
aceita, e duas "Kitnet 01" no mesmo endereço viram problema depois, na hora
de lançar leitura.

**Pagamento parcial mantém a cobrança aberta.** A API soma os lançamentos e
só marca como paga quando eles cobrem o total; lançar de novo numa paga
devolve 409. Quem decide o status é ela, não o app.

**O aviso de pagamento não quita nada.** O inquilino informa valor, data e
forma; a cobrança segue em aberto, com a linha de que está aguardando. Do
lado do proprietário o card ganha destaque e a folha abre preenchida com o
que foi informado. Só o lançamento dele muda o status, e aí o aviso some
dos dois lados. Deixar o inquilino quitar sozinho faria a cobrança aparecer
paga para os dois sem ninguém ter conferido.

## Se reiniciar o mock

Os dados são em memória. Reiniciar o `uvicorn` devolve tudo ao estado
inicial, inclusive desfazendo o fechamento que você tiver feito. É útil para
testar o fluxo de novo do zero.

## Problemas comuns

**"Não consegui falar com o servidor"** — o mock não está rodando, ou o
endereço está errado. Confira se o uvicorn subiu com `--host 0.0.0.0` e se
o IP em `--dart-define` é o da sua máquina.

**Celular não conecta** — o firewall do Windows costuma bloquear a porta
8000 na primeira vez. Libere quando ele perguntar, ou desative
temporariamente para testar.

**`flutter create` reclamando do nome** — o nome do pacote tem que bater com
o `name:` do `pubspec.yaml`, que é `aluguel_app`. É por isso que o comando
leva `--project-name aluguel_app`.
