@echo off
chcp 65001 >nul
cd /d "%~dp0.."
if exist resultados\jester\cnn_3d\melhor.pt goto modelo
if exist resultados\jester\cnn_3d_medio\melhor.pt goto modelo
if exist resultados\jester\cnn_3d_pequeno\melhor.pt goto modelo
echo Sem checkpoint .pt: abrindo o player em modo de demonstracao. Teclas e simulacao funcionam; reconhecimento por gestos fica desativado.
echo Para gerar o modelo, rode demo\preparar_modelo_carro.bat.
call "%~dp0python.bat" -W ignore demo\player.py --modo-interface %*
goto fim
:modelo
call "%~dp0python.bat" -W ignore demo\player.py %*
:fim
pause
