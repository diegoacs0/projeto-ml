
@echo off
chcp 65001 >nul
cd /d "%~dp0.."
if exist resultados\jester\cnn_3d\melhor.pt goto modelo
if exist resultados\jester\cnn_3d_medio\melhor.pt goto modelo
if exist resultados\jester\cnn_3d_pequeno\melhor.pt goto modelo
echo A webcam com reconhecimento requer um checkpoint .pt.
echo Gere os modelos com demo\preparar_modelo_carro.bat ou siga os comandos em README.md.
pause
exit /b 1
:modelo
call "%~dp0python.bat" -W ignore demo\ao_vivo.py %*
pause
