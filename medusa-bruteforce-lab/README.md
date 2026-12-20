# Simulação de BruteForce com Medusa e Kali Linux

Relatório de um laboratório prático de força bruta usando Medusa a partir do Kali Linux,
tendo como alvo o Metasploitable 2. O projeto faz parte de um desafio da DIO e cobre três
cenários: força bruta em FTP, força bruta no formulário web do DVWA e password spraying em
SMB com enumeração de usuários. No final deixei algumas recomendações de mitigação para
cada caso.

Autor: Dante Toledo

Todos os testes foram feitos em máquinas virtuais minhas, numa rede isolada (host-only) sem
acesso à internet. 

## Configuração do ambiente

Apesar de todo o curso da DIO trabalhar com Oracle, utilizei o VMWare. O motivo é que o
VMWare tem um desempenho um pouco melhor no meu sistema (que atualmente tem a RAM limitada).

Na prática, a única mudança significativa que tive foi que o caminho para mudar a rede para
host-only foi um pouco diferente no VMWare (através de Edit > Virtual Network Editor > Change
Settings para conferir o DHCP e através de Devices > Network Adapter para mudar os sistemas em
si para host-only).

Utilizei o Kali como sistema principal e o Metasploitable 2 como sistema-alvo, como sugerido
pelo curso, e fiz snapshots dos estados iniciais de cada um.

- IP do Metasploitable (com ifconfig): 192.168.23.128
- IP do Kali (com ip a): na mesma rede host-only

A conexão foi estabelecida e validada com ping para o IP do alvo.

![Validação de conectividade com ping](images/01-conectividade-ping.png)

## Varredura

Fiz a primeira checagem das portas principais (21, 22, 80, 445, 139) abertas com nmap e
confirmei que o FTP estava ativo ao tentar conectar com um login qualquer.

```bash
nmap -sV -p 21,22,80,139,445 192.168.23.128
```

A varredura mostrou o FTP (vsftpd 2.3.4), o SSH, o Apache na porta 80 e o Samba nas portas
139 e 445. A tentativa de login manual no FTP retornou "530 Login incorrect", o que já confirma
que o serviço responde a autenticação.

![Varredura nmap e teste do FTP](images/02-nmap-scan-ftp.png)

## Wordlists

Criei as duas wordlists básicas com:

```bash
echo -e "user\nmsfadmin\nadmin\nroot" > users.txt
echo -e "123456\npassword\nqwerty\nmsfadmin" > pass.txt
```

As wordlists estão na pasta wordlists deste repositório.

## Conexão com FTP

Utilizei o medusa e tive o retorno de sucesso do login e senha msfadmin.

```bash
medusa -h 192.168.23.128 -U users.txt -P pass.txt -M ftp -t 6
```

![Medusa encontrando a credencial do FTP](images/03-medusa-ftp-sucesso.png)

Em seguida estabeleci a conexão via FTP no 192.168.23.128 usando as credenciais encontradas.

## Ataque DVWA

O alvo foi o formulário em http://192.168.23.128/dvwa/login.php.

Primeiro utilizei um login e senha aleatório para entender quais os formatos que o formulário
espera receber. Olhando a requisição no navegador consegui ver os nomes dos campos (username,
password e Login).

![Inspeção dos campos do formulário do DVWA](images/04-dvwa-form-inspecao.png)

Utilizei as mesmas wordlists já criadas anteriormente e montei o comando do medusa com o
módulo http:

```bash
medusa -h 192.168.23.128 -U users.txt -P pass.txt -M http \
  -m PAGE:'/dvwa/login.php' \
  -m FORM:'username=^USER^&password=^PASS^&Login=Login' \
  -m 'FAIL=Login failed' -t 6
```

Consegui acessar com as credenciais username: user e password: msfadmin.

## Enumeração SMB via enum4linux

Fiz a enumeração SMB usando enum4linux e encontrei vários usuários do sistema.

```bash
enum4linux -a 192.168.23.128 | tee enum4_output.txt
```

![Enumeração de usuários com enum4linux](images/05-enum4linux-smb.png)

Com os usuários em mãos, criei a wordlist de usuários SMB e a de senhas para o spraying:

```bash
echo -e "user\nmsfadmin\nservice" > smb_users.txt
echo -e "password\n123456\nWelcome123\nmsfadmin" > senhas_spray.txt
```

Rodei o medusa com o módulo smbnt e tive sucesso com msfadmin / msfadmin, inclusive com acesso
ao ADMIN$.

```bash
medusa -h 192.168.23.128 -U smb_users.txt -P senhas_spray.txt -M smbnt -t 2 -T 50
```

![Password spraying no SMB com o medusa](images/06-medusa-smb-spray.png)

Testei a conexão com smbclient e consegui listar os compartilhamentos, confirmando o acesso.

```bash
smbclient -L //192.168.23.128 -U msfadmin
```

![Listagem dos compartilhamentos com smbclient](images/07-smbclient-shares.png)

## Resultados

Os três ataques funcionaram, o que mostra bem o problema de senhas fracas e serviços
desatualizados:

- FTP: acesso com msfadmin / msfadmin
- DVWA (web): acesso com user / msfadmin
- SMB: acesso com msfadmin / msfadmin, chegando até o ADMIN$

Em todos os casos a causa foi basicamente a mesma: credenciais padrão e fáceis, nenhum
bloqueio depois de várias tentativas e serviços antigos sem nenhum tipo de proteção.

## Recomendações de mitigação

Depois de ver como foi fácil entrar, vale listar o que poderia ter evitado cada ataque.

Medidas que valem para qualquer um dos serviços:

- Usar senhas fortes e longas, e bloquear senhas comuns ou já vazadas.
- Bloquear a conta ou atrasar a resposta depois de algumas tentativas erradas, para a força
  bruta não conseguir testar muita coisa rápido.
- Ativar autenticação em dois fatores (MFA), que é a proteção mais eficaz: mesmo com a senha
  certa o atacante não entra.
- Usar algo como o fail2ban para banir automaticamente IPs que erram o login muitas vezes.
- Monitorar os logs e criar alertas para muitos logins falhos, principalmente no spraying.
- Remover contas padrão (como a msfadmin) e dar o mínimo de privilégio possível.
- Manter os serviços atualizados, já que as versões antigas têm falhas conhecidas.
- Não expor os serviços para a rede inteira e usar firewall.

No FTP especificamente:

- Trocar o FTP por SFTP ou FTPS, porque o FTP manda a senha em texto puro.
- Desabilitar o login anônimo.
- Usar fail2ban para o vsftpd e limitar o acesso por IP.

No formulário web (DVWA e aplicações web em geral):

- Limitar a quantidade de tentativas e bloquear a conta depois de um número de falhas.
- Usar CAPTCHA depois de alguns erros para atrapalhar a automação.
- Mostrar sempre a mesma mensagem de erro ("usuário ou senha inválidos"), sem dizer se o
  usuário existe.
- Usar MFA e um WAF na frente da aplicação.

No SMB:

- Desabilitar o SMBv1 e usar o SMBv2/3 com assinatura.
- Restringir a enumeração anônima, já que foi ela que me entregou a lista de usuários.
- Não deixar as portas 139 e 445 abertas para fora e aplicar política de bloqueio de conta.

## Estrutura do repositório

- README.md: esta documentação
- images/: capturas de tela das evidências
- wordlists/: as wordlists usadas nos ataques
- scripts/: scripts que reproduzem cada etapa do laboratório

## Conclusão

O laboratório deixou claro como senhas fracas e serviços desatualizados tornam um sistema
muito fácil de invadir. Com wordlists pequenas e só o medusa deu para entrar em três serviços
diferentes em poucos minutos. O que aprendi de mais importante foi que cada serviço tem um
módulo e uma sintaxe própria no medusa, que para atacar formulário web é preciso entender a
requisição, e que entender como o ataque funciona é o que permite pensar na defesa.
