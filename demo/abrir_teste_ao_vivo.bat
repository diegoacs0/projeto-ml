@echo off
chcp 65001 >nul
cd /d "%~dp0.."
rem Teste ao vivo na webcam (demo/teste_gestos.html) com o mesmo modelo do carro 3D.
rem Pede um gesto de cada vez, fala o que reconheceu e com que confiança e grava a sessão em resultados\webcam_ao_vivo\.
rem Feche outros programas que usem a webcam antes.
set "MODELO=resultados\jester\cnn_3d_mais_gestos\melhor.pt"
if not exist "%MODELO%" (
    echo ERRO: nao encontrei %MODELO%.
    echo Treine a CNN-base e o modelo ampliado conforme a secao de reproducao do README.md.
    pause
    exit /b 1
)
call "%~dp0python_pontos.bat" -W ignore demo\player.py --pagina teste_gestos.html --porta 8776 --painel --carro3d --modelo "%MODELO%" --pontos "%MODELO%" %*
pause
