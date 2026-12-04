# Projeto de Mobile II — app de gestão de aluguel

Duas partes, nesta pasta:

| Pasta | O que é |
| --- | --- |
| `api_mock/` | backend mock em FastAPI, com o cálculo do rateio |
| `aluguel_app/` | app Flutter em MVVM |

> Está num computador novo, sem Flutter nem Python? Comece pelo
> **[INSTALAR.md](INSTALAR.md)**, que cobre desde o download do Android
> Studio. Este arquivo aqui assume que as ferramentas já estão de pé.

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

## O que dá para fazer no app hoje

1. **Entrar** como proprietário.
2. **Painel** com as unidades agrupadas por endereço, subtotal por ponto e
   o total faturado no topo, mais a linha de quanto está em aberto e quanto
   já foi recebido.
3. **Trocar de mês** — toque no nome do mês, no cabeçalho. A lista vem da
   API: os meses que têm lançamento, mais o mês corrente, com o quanto de
   cada um já foi fechado. O mock carrega setembro, outubro e novembro de
   2026.
4. **Leituras** — lançar água e energia de cada unidade, com a leitura
   anterior ao lado e recusa de valor menor que ela.
5. **Prévia do fechamento** — ver o rateio calculado unidade por unidade,
   com os alertas que travam o fechamento. Se a fatura da concessionária
   estiver faltando, o alerta traz o atalho para lançá-la; se já estiver
   lançada, o cartão dela tem *Corrigir*.
6. **Fatura da concessionária** — o valor da conta e o consumo do relógio
   geral, um par por medidor. A tela mostra quanto os submedidores já
   somam e recusa consumo menor que isso.
7. **Confirmar** e gerar as cobranças. O painel se atualiza sozinho na
   volta: os totais deixam de ser R$ 0,00 e os status aparecem.
8. **Registrar o pagamento** — toque no card de uma unidade com cobrança
   aberta. A folha mostra a quebra entre aluguel, água e energia, o valor
   já preenchido com o total e a forma de pagamento.
9. **Cadastrar uma unidade** — o botão *Nova unidade*, no canto do painel.
   Ela nasce vaga.
10. **Alugar** — toque num card vago, inclusive na Kitnet 03 que já vem
    vazia. Dá para escolher alguém já cadastrado ou cadastrar um nome novo
    ali mesmo.
11. **Compartilhar a cobrança** — na mesma folha, o botão manda a quebra
    para o inquilino pelo WhatsApp. Funciona também com a cobrança já
    paga, que aí vale de comprovante.
12. **Sair** e entrar como `maria@exemplo.com`. O painel dela mostra as
    cobranças com a conta explicada — cada parcela diz quanto foi medido,
    quanto coube de área comum e o preço do mês — e o histórico de consumo
    em gráfico, com a comparação com o mês anterior.
13. **Avisar que paguei**, no card da cobrança em aberto. Repare que a
    cobrança **continua em aberto** depois: o aviso é um recado, não um
    pagamento.
14. **Sair** e voltar como proprietário: o card da Kitnet 01 está em
    destaque, o cabeçalho avisa que há um pagamento informado, e a folha
    abre preenchida com o que a Maria disse. Confirme, e o aviso some.

O segundo ponto (Quadra 104 Sul) começa sem leitura e sem fatura. Abra a
prévia dele para ver os dois alertas e o botão desabilitado — e, se quiser,
leve ele até o fim sem sair do app: lance as leituras das duas casas, lance
as duas faturas pelo atalho do alerta e feche o mês.

## Testes automatizados

Antes de abrir o app, dá para conferir que a lógica está de pé sem subir
nada — nem o mock, nem emulador:

```bash
cd aluguel_app
flutter test
```

São 128 testes. Eles trocam o cliente HTTP por um de mentira, então passam
pela conversão de JSON e pelo tratamento de erro de verdade. Detalhe do
que cobrem em [`aluguel_app/README.md`](aluguel_app/README.md).

O rateio tem os seus, em Python:

```bash
cd api_mock
.venv\Scripts\python -m pip install -r requirements-dev.txt
.venv\Scripts\python -m pytest -q
```

## Testes que valem fazer na mão

Na tela de leituras, digite um valor **menor** que a leitura anterior. O
campo fica vermelho, a legenda explica, e o botão de salvar desabilita. Essa
mesma regra está repetida na API, que devolve 422 — validar nos dois lados é
de propósito: o app evita a viagem, a API garante a integridade.

Na tela de fatura, digite um consumo **menor** que a soma dos submedidores
que a legenda mostra. O campo barra. Essa é a regra que a API não pega na
entrada: ela aceita o lançamento e só acusa depois, na prévia, com
`consumo_medido_acima_da_fatura`. Barrar no campo evita lançar, ir fechar e
descobrir lá que não dá.

No seletor de mês, vá para **outubro de 2026**. A Kitnet 02 está
*atrasada*: toque nela e registre um pagamento **menor** que o total. A
folha avisa, antes de salvar, que a cobrança fica aberta pela diferença — e
depois de salvar ela continua atrasada no painel, porque a API só marca como
paga quando a soma dos lançamentos cobre o total. Registre a diferença e o
status vira *paga*. Tentar pagar de novo devolve 409, que aparece na folha.

O teste que mais vale é o **sem sinal**, porque é o cenário real: ler
submedidor é na garagem. Abra as leituras do primeiro ponto com o mock no
ar, volte, e então **pare o uvicorn** (Ctrl-C). Abra as leituras de novo:
a tela continua abrindo, com uma tarja dizendo que está mostrando o que
foi carregado da última vez. Digite uma leitura e salve: em vez de erro,
aparece "Guardado no aparelho". Volte e entre de novo — o valor está lá,
marcado como pendente. Suba o uvicorn, toque em salvar, e a pendência some.

Ainda nas leituras, digite um valor **dez vezes maior** que o normal
daquela unidade (3650 no lugar de 365, por exemplo). O campo fica âmbar e
diz quantas vezes passou da média. Note que o botão de salvar **continua
ligado**: é aviso, não erro. Um mês de consumo alto acontece de verdade, e
quem decide é quem está lá.

O cadastro tem um teste de duas pontas. Cadastre uma unidade nova no
primeiro ponto, alugue ela, e **abra a prévia desse ponto**: o fechamento
que antes passava agora trava, com `leitura_faltando` da unidade nova. É o
rateio levando a unidade a sério — ela entra na divisão do consumo comum, e
fechar sem a leitura dela jogaria a conta dessa kitnet nos vizinhos. Lance
as leituras dela e a prévia volta a passar, com o rateio recalculado entre
uma unidade a mais.

Ainda no cadastro: tente dar à unidade nova um nome que já existe no ponto
("Kitnet 01"). O campo barra. Essa validação é só do app — a API aceita
nome repetido, e duas "Kitnet 01" no mesmo endereço são um problema na hora
de lançar leitura, não agora.

O **aviso de pagamento** é um teste de duas pontas, e o detalhe que vale
observar é o que *não* acontece. Como Maria, avise que pagou e volte ao
card: a cobrança segue **em aberto**, com a linha dizendo que está
aguardando. Entre como proprietário e abra aquele card: o valor e a forma
já vêm preenchidos com o que ela informou, e é só conferir e lançar. Só
então o status vira *paga*, e o aviso some dos dois lados.

O último é a volta completa entre os dois perfis. Entre como proprietário,
feche novembro no primeiro ponto, saia e entre como `maria@exemplo.com`:
setembro e outubro aparecem pagos, e novembro aparece **em aberto**, com o
vencimento em 10/11 e o total somando no topo da tela. É o mesmo cálculo
do rateio chegando no inquilino.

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
