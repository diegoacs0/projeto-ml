@echo off
chcp 65001 >nul
cd /d "%~dp0.."
rem Carro em 3D (demo/carro3d.html): visao do motorista, com as duas maos em 3D dentro do carro.
rem A CNN inclui classes de dedos para habilitar a contagem geométrica; --pontos só valida os nomes das classes.
rem A GRU não é usada. O mesmo checkpoint é passado nos dois argumentos.
rem O Hand Landmarker é baixado automaticamente para modelos_externos\ na primeira execução.
set "MODELO=resultados\jester\cnn_3d_mais_gestos\melhor.pt"
if exist "%MODELO%" goto modelo
echo Sem checkpoint .pt: abrindo o carro 3D em modo de demonstracao, sem reconhecimento por gestos.
echo Para gerar o modelo, rode demo\preparar_modelo_carro.bat.
call "%~dp0python.bat" -W ignore demo\player.py --pagina carro3d.html --porta 8772 --painel --carro3d --tela-cheia --modo-interface %*
set "RESULTADO=%errorlevel%"
pause
exit /b %RESULTADO%
:modelo
call "%~dp0python_pontos.bat" -W ignore demo\player.py --pagina carro3d.html --porta 8772 --painel --carro3d --tela-cheia --modelo "%MODELO%" --pontos "%MODELO%" %*
pause
