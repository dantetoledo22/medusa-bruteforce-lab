# Como entregar o desafio

> Este arquivo é só um guia para você — **não** faz parte do repositório.

## 1. Texto para o botão "Entregar Projeto" (descrição breve)

> Laboratório prático de força bruta com **Medusa** e **Kali Linux** contra o **Metasploitable 2**,
> em rede isolada (host-only). O projeto cobre os três cenários do desafio — **força bruta em FTP**,
> **automação de login em formulário web (DVWA)** e **password spraying em SMB com enumeração de
> usuários** — documentando ambiente, comandos, wordlists, evidências (prints) e **recomendações de
> mitigação** para cada serviço. Repositório com README detalhado, wordlists e scripts reproduzíveis.

## 2. Subir para o GitHub

1. Crie um repositório **público** vazio no GitHub (ex.: `medusa-bruteforce-lab`), **sem** README/License.
2. Abra o terminal **dentro da pasta `medusa-bruteforce-lab`** e rode os comandos abaixo,
   trocando `SEU-USUARIO` pelo seu usuário do GitHub.

```powershell
git init
git add .
git commit -m "Laboratorio de forca bruta com Medusa e Kali (desafio DIO)"
git branch -M main
git remote add origin https://github.com/SEU-USUARIO/medusa-bruteforce-lab.git
git push -u origin main
```

3. Confira no navegador se as imagens aparecem no README e se o repositório está **público**.
4. Cole o link do repositório no botão **"Entregar Projeto"** junto com a descrição acima.

## 3. Checklist final

- [ ] Repositório **público**
- [ ] `README.md` detalhado aparece na página inicial
- [ ] Pasta `/images` com os 7 prints carregando no README
- [ ] Pastas `/wordlists` e `/scripts` presentes
- [ ] Seção de **mitigação** incluída
- [ ] Link colado no "Entregar Projeto"
