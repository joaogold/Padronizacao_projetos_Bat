# 📦 Instalador de Projetos RPA

Este projeto disponibiliza um **instalador em Batch (.bat)** para projetos de **RPA**, desenhado para ambientes corporativos e integrado a **SharePoint sincronizado via OneDrive**.

O objetivo é permitir que qualquer usuário instale um projeto RPA localmente de forma simples, segura e padronizada, com criação automática de **atalho no Desktop** e **ícone corporativo**.

---

## 🎯 Objetivo

- Padronizar a instalação de projetos RPA
- Eliminar problemas de autenticação (MFA / WebDAV)
- Centralizar execução local em `C:\RPA`
- Facilitar o uso por usuários finais (instalação guiada por índice)

---

## 🗂 Estrutura esperada no SharePoint

A biblioteca do SharePoint deve estar **sincronizada localmente via OneDrive** e seguir o padrão abaixo:

```
Projetos_python
 ├─ RPA.ico                  # Ícone padrão do RPA (obrigatório)
 ├─ projeto_exemplo_1
 │   ├─ Executar.bat
 │   └─ ...
 ├─ projeto_exemplo_2
 │   ├─ Executar.bat
 │   └─ ...
```

### Observações importantes
- Cada projeto **deve conter um arquivo `Executar.bat` na raiz**
- O arquivo `RPA.ico` fica **solto na raiz** e será reutilizado por todos os projetos

---

## ⚙️ O que o instalador faz

1. Localiza a pasta do SharePoint sincronizada no perfil do usuário
2. Lista todos os projetos disponíveis (ordem alfabética)
3. Solicita ao usuário o **índice do projeto**
4. Copia o projeto selecionado para:
   ```
   C:\RPA\<NomeDoProjeto>
   ```
5. Copia o ícone para:
   ```
   C:\RPA\_assets\RPA.ico
   ```
6. Cria um atalho em:
   ```
   Desktop\RPA\Executar <Projeto>.lnk
   ```
7. Associa o atalho ao ícone padrão de RPA

---

## 🖥 Estrutura criada localmente

Após a instalação, a máquina ficará assim:

```
C:\RPA
 ├─ _assets
 │   └─ RPA.ico
 ├─ projeto_exemplo_1
 │   ├─ Executar.bat
 │   └─ ...
```

E no Desktop:

```
Desktop
 └─ RPA
    └─ Executar projeto_exemplo_1.lnk
```

---

## 🎨 Ícone

- Formato: `.ico`
- Tamanhos incluídos: 64x64, 128x128, 256x256, 512x512
- Visual: robô intuitivo, foco em automação (RPA)
- Ícone único e padronizado para todos os projetos

---

## ▶️ Como utilizar

1. Sincronize o SharePoint via OneDrive
2. Verifique se a estrutura de pastas está correta
3. Execute o instalador `.bat`
4. Informe o índice do projeto desejado
5. Utilize o atalho criado em **Desktop → RPA**

---

## 🔐 Permissões

- Pode ser necessário executar o instalador como **Administrador** para criar `C:\RPA`
- Leitura ocorre apenas no perfil do usuário (`C:\Users\...`)

---

## 🛠 Tecnologias utilizadas

- Windows Batch (.bat)
- PowerShell (criação de atalhos e suporte a Unicode)
- Robocopy
- SharePoint + OneDrive (modo sincronizado)

---

## 📌 Boas práticas adotadas

- Não utiliza WebDAV (`net use`)
- Compatível com MFA / SSO
- Caminhos padronizados
- Centralização de atalhos
- Ícone corporativo único

---

## 🚀 Possíveis evoluções

- Menu interativo (Instalar / Atualizar / Remover)
- Instalação de múltiplos projetos
- Execução automática como administrador
- Versionamento de projetos
- Logs centralizados

---

**Responsável:** Equipe de Automação / RPA  
**Tipo:** Instalador corporativo
