# RadioSure — devlabio

Instalação do RadioSure com verificação automática da base de dados de estações cada vez que o programa abre.

## Como usar

1. Instala o RadioSure com `1 - ( Install ) RadioSure-2.2.1046.exe` (versão oficial 2.2.1046).
2. Copia `RadioSure-Start.ps1` e `RadioSure.bat` para a pasta do RadioSure (onde está `RadioSure.exe`).
3. Abre sempre pelo `RadioSure.bat` (ou cria um atalho no ambiente de trabalho).

## O que faz ao abrir

- Verifica a database RB2RS em `http://rb2rs.freemyip.com/latest.zip`
  (fallback por IP: `http://82.66.77.189/latest.zip`).
- Se houver versão nova (ETag/Last-Modified diferentes), descarrega,
  extrai o ficheiro `stations-AAAA-MM-DD.rsd` para a pasta `Stations`
  e apaga o `.rsd` antigo.
- Se já estiver atualizada ou não houver internet, abre o RadioSure na mesma.

## Opções

```powershell
.\RadioSure-Start.ps1 -RadioSurePath "C:\RadioSure"
.\RadioSure-Start.ps1 -DatabaseUrl "http://o-teu-servidor/latest.zip"
```

## Fontes

- RadioSure / RB2RS: https://www.radiosure.fr/
- Base de dados: Radio-Browser.info, convertida pelo projeto RB2RS.
