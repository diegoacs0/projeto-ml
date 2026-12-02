@echo off
chcp 65001 >nul
setlocal
cd /d "%~dp0.."
set "MODELO=resultados\jester\cnn_3d_mais_gestos\melhor.pt"
if exist "%MODELO%" (
    echo O modelo do carro ja existe: %MODELO%
    exit /b 0
)

echo Este processo pode baixar cerca de 27 GB do Jester e 6,4 GB do HaGRID,
echo depois treina os modelos. Requer Python 3.12 configurado conforme o README,
echo GPU NVIDIA, pelo menos 35 GB livres e pode levar varias horas.
echo Os datasets continuam sujeitos as respectivas licencas.
choice /C SN /M "Continuar com downloads e treinamento"
if errorlevel 2 exit /b 0

call "%~dp0python.bat" -c "import torch, numpy"
if errorlevel 1 goto ambiente_ausente
call "%~dp0python.bat" -c "import torch, sys; sys.exit(0 if torch.cuda.is_available() else 1)"
if errorlevel 1 goto gpu_ausente

if exist data\Jester\jester_indice.bin (
    if not exist data\Jester\jester_frames.bin goto dados_incompletos
) else (
    call "%~dp0python.bat" src\baixar_jester.py --destino data\Jester
    if errorlevel 1 goto erro
)

set "BAIXAR_ROTULOS="
if not exist data\Jester\rotulos\jester_labels\labels.csv set "BAIXAR_ROTULOS=1"
if not exist data\Jester\rotulos\jester_labels\train.csv set "BAIXAR_ROTULOS=1"
if not exist data\Jester\rotulos\jester_labels\validation.csv set "BAIXAR_ROTULOS=1"
if not exist data\Jester\rotulos\jester_labels\test-answers.csv set "BAIXAR_ROTULOS=1"
if defined BAIXAR_ROTULOS (
    if not exist data\Jester\rotulos mkdir data\Jester\rotulos
    if not exist data\Jester\rotulos\jester-labels.bin (
        curl.exe -fL -o data\Jester\rotulos\jester-labels.bin https://apigwx-aws.qualcomm.com/qsc/public/v1/api/download/software/dataset/AIDataset/Jester/jester-labels
        if errorlevel 1 goto erro
    )
    tar -xf data\Jester\rotulos\jester-labels.bin -C data\Jester\rotulos
    if errorlevel 1 goto erro
)
if not exist data\Jester\rotulos\jester_labels\labels.csv goto rotulos_ausentes
if not exist data\Jester\rotulos\jester_labels\train.csv goto rotulos_ausentes
if not exist data\Jester\rotulos\jester_labels\validation.csv goto rotulos_ausentes
if not exist data\Jester\rotulos\jester_labels\test-answers.csv goto rotulos_ausentes

if not exist resultados\jester\cnn_3d\melhor.pt (
    if exist resultados\jester\cnn_3d\ultimo.pt (
        call "%~dp0python.bat" src\treinar_jester.py --modelo cnn_3d --epocas 20 --lr 1e-3 --peso-falso 1.0 --aug-tempo --aug-espaco --suavizacao 0.05 --frac-sinteticos 0.1 --nome cnn_3d --retomar
    ) else (
        call "%~dp0python.bat" src\treinar_jester.py --modelo cnn_3d --epocas 20 --lr 1e-3 --peso-falso 1.0 --aug-tempo --aug-espaco --suavizacao 0.05 --frac-sinteticos 0.1 --nome cnn_3d
    )
    if errorlevel 1 goto erro
)

call "%~dp0python.bat" src\baixar_hagrid.py --por-classe 4000 --fracao-val 0.1
if errorlevel 1 goto erro

set "RETOMAR="
if exist resultados\jester\cnn_3d_mais_gestos\ultimo.pt set "RETOMAR=--retomar"
call "%~dp0python.bat" src\treinar_gestos_novos.py --nome cnn_3d_mais_gestos --epocas 8 --jester-por-epoca 60000 --dividir-outros 1 %RETOMAR%
if errorlevel 1 goto erro
if not exist "%MODELO%" goto modelo_ausente
echo Modelo pronto: %MODELO%
pause
exit /b 0

:ambiente_ausente
echo ERRO: configure Python 3.12, PyTorch e requirements.txt conforme o README.
goto erro
:gpu_ausente
echo ERRO: o treinamento requer PyTorch com GPU NVIDIA/CUDA.
goto erro
:dados_incompletos
echo ERRO: existe jester_indice.bin, mas falta jester_frames.bin. Verifique data\Jester; nada foi apagado.
goto erro
:rotulos_ausentes
echo ERRO: nao encontrei train.csv em data\Jester\rotulos\jester_labels.
goto erro
:modelo_ausente
echo ERRO: treinamento terminou sem gerar %MODELO%.
:erro
echo Preparacao interrompida. Corrija a causa acima e rode este arquivo novamente.
pause
exit /b 1
