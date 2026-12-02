@echo off
chcp 65001 >nul
cd /d "%~dp0.."
rem Parte nova: o mesmo painel do carro, com os numeros pelos pontos da mao. Ver README.md.
if not exist demo\musicas mkdir demo\musicas
if exist resultados\jester\cnn_3d\melhor.pt goto modelo
echo Sem checkpoint .pt: abrindo o painel em modo de demonstracao, sem reconhecimento por gestos.
echo Para gerar o modelo, rode demo\preparar_modelo_carro.bat.
call "%~dp0python.bat" -W ignore demo\player.py --pagina painel_carro.html --porta 8770 --painel --modo-interface %*
set "RESULTADO=%errorlevel%"
pause
exit /b %RESULTADO%
:modelo
call "%~dp0python_pontos.bat" -W ignore demo\player_pontos.py --pagina painel_carro.html --porta 8770 --painel %*
pause
