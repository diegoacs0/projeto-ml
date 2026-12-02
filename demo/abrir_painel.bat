@echo off
chcp 65001 >nul
cd /d "%~dp0.."
if not exist demo\musicas mkdir demo\musicas
set "MODELO=resultados\jester\cnn_3d_mais_gestos\melhor.pt"
if exist "%MODELO%" (
    call "%~dp0python.bat" -W ignore demo\player.py --pagina painel_carro.html --porta 8770 --painel --modelo "%MODELO%" %*
) else (
    echo Sem checkpoint .pt: abrindo o painel em modo de demonstracao. Teclas e simulacao funcionam; reconhecimento por gestos fica desativado.
    echo Para gerar o modelo, rode demo\preparar_modelo_carro.bat.
    call "%~dp0python.bat" -W ignore demo\player.py --pagina painel_carro.html --porta 8770 --painel --modo-interface %*
)
pause
