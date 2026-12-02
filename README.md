# Controle do carro por gestos

Trabalho final de Deep Learning da disciplina de Machine Learning;

**Autores:** Diego Santana, Isabela Giusti

## Material da entrega

| O que é | Arquivo | Como abrir |
|---|---|---|
| **Notebook final** | [notebook.ipynb](notebook.ipynb) | GitHub ou Jupyter; contém resultados, limites e reprodução |

**Pergunta do trabalho:** um comando por gesto só é viável se quase nunca disparar sozinho, por isso a métrica principal é **falsos disparos por minuto**, e não a acurácia. Também queremos saber quanto um pré-treino próprio ajuda quando há poucos dados do contexto do carro.

## Ambiente e demonstrações

As páginas podem ser abertas depois de clonar: os atalhos do painel, player e carro 3D abrem uma demonstração controlável por teclado e pela rota de teste. Esse modo não reconhece gestos. O reconhecimento pela webcam exige modelos treinados localmente, que não são distribuídos. Para rodar as demos, use Python 3.12; o modelo Hand Landmarker é descrito em [modelos_externos/README.md](modelos_externos/README.md).

```bash
git clone https://github.com/diegoacs0/projeto-ml.git
cd projeto-ml
python -m venv .venv
.venv\Scripts\activate

# Com GPU NVIDIA (a versão que usamos, CUDA 13.0)
pip install torch --index-url https://download.pytorch.org/whl/cu130
pip install -r requirements.txt
```

Depois, dê dois cliques em um arquivo de `demo/` (no Windows, com a pasta `.venv` criada como acima):

| Arquivo | O que abre | Endereço |
|---|---|---|
| `abrir_painel.bat` | Painel do carro; sem modelo, abre em modo de demonstração sem reconhecimento | http://127.0.0.1:8770/ |
| `abrir_player.bat` | Player de música simples; sem modelo, abre em modo de demonstração | http://127.0.0.1:8765/ |
| `abrir_camera.bat` | Reconhecimento de gestos pela webcam; exige checkpoint `.pt` | |

**Sem GPU NVIDIA**, com os pesos locais instalados, os mesmos atalhos funcionam sem nenhuma opção a mais: o modelo roda no processador. Cada análise leva cerca de 0,4 s em vez de uma fração disso, então a demo responde cerca de 1 s mais devagar. Para compensar, ela passa sozinha a exigir 2 janelas seguidas em vez de 3 e a analisar 2 trechos (1 e 1,5 s) em vez de 3. Os gestos rápidos, principalmente puxar a mão, são reconhecidos com mais dificuldade que com GPU. Os falsos disparos por minuto de "Onde estamos" foram medidos com a configuração da GPU e não valem para esse modo.

Sem checkpoint, os atalhos abrem o modo de demonstração automaticamente. Para iniciar manualmente sem webcam nem modelo:

```bash
python demo/player.py --pagina painel_carro.html --porta 8770 --painel --modo-interface
```

Com `--modo-interface`, a rota `/testar?c=proxima` envia um comando sem precisar da câmera ou dos pesos. As páginas continuam controláveis pelo teclado; nenhum gesto é reconhecido nesse modo. `--simular` mantém o teste com ruído e, se existir, carrega o checkpoint para inferência. A webcam com reconhecimento só fica disponível depois de treinar o modelo.

### Painel do carro

Clique em **LIGAR** para liberar o som.

A voz diz o nome da página a cada troca, e **empurrar a mão** faz ela ler os comandos da tela. A voz em português usa o Chrome e precisa de internet; sem ela, o painel mostra um aviso e continua funcionando sem voz.

| Gesto | Na tela de música |
|---|---|
| Deslizar para a direita | Próxima |
| Deslizar para a esquerda | Última tocada |
| Sinal de pare | Toca ou pausa |
| Polegar para cima ou baixo | Volume |
| Tamborilar os dedos ou dois dedos (com a música pausada) | Abre o menu |
| Um dedo | Próxima função |
| Puxar a mão | Função anterior |
| Empurrar a mão | Explica os comandos |

Os gestos mudam em cada tela, e a legenda à direita mostra os da tela atual. Pelo teclado: setas, espaço, `M` (tamborilar), `R` (próxima função), `Shift+R` (função anterior), `E` (explicação) e `F` (tela cheia).

### Contagem de dedos e carro 3D

Os gestos dinâmicos são classificados pela CNN 3D. Para números estáticos, o MediaPipe Hand Landmarker fornece 21 pontos da mão; regras geométricas contam de um a quatro dedos. Um número só é aceito quando a pose permanece estável por 0,5 s e a mão está parada. A CNN continua responsável pelos movimentos. O veto da CNN sobre os números foi desligado após cancelar 116 de 116 leituras num teste exploratório da webcam.

As regras usam os pontos 3D da mão e contam dedos esticados por proporções e ângulos. Os limiares em uso são `reta=0,85`, `angulo=65°`, `polegar_reta=0,95` e `polegar_fora=1,20`; foram ajustados em uma metade da amostra HaGRID e avaliados na outra, separada por pessoa. O código e o procedimento estão em `src/pontos_mao.py` e `src/avaliar_pontos_hagrid.py`.

Resultado em fotos HaGRIDv2: mão detectada em 93,7% das 410 fotos e acerto médio de 88,3% nas poses numéricas (95,0% quando a mão foi detectada). Isso não se transfere diretamente para vídeo: em 31,5 minutos sem gesto do IPN houve 84 falsos disparos (2,67/min), sendo 51 poses confundidas com punho. O protótipo ainda não é seguro para uso em veículo.

`demo/abrir_carro3d.bat` também abre uma versão de demonstração sem pesos; o reconhecimento de gestos e a contagem pela mão só ficam disponíveis com o checkpoint em `resultados/jester/cnn_3d_mais_gestos/melhor.pt`. Com esse arquivo, o atalho passa o mesmo checkpoint a `--modelo` e `--pontos`: o segundo argumento só valida a lista de classes; os pesos da GRU não são usados. O arquivo Hand Landmarker é mantido em `modelos_externos/` e pode ser baixado automaticamente da fonte oficial na primeira execução.

## Novos treinos

Os datasets não estão no repositório, e cada pessoa precisa baixá-los. O Jester ocupa cerca de 27 GB. Na GPU que usamos (RTX 5060 Laptop, 8 GB), cada época do treino completo levou cerca de 12 minutos. O treino exige GPU NVIDIA.

Para baixar os dados e gerar os checkpoints usados pela webcam e pelo carro 3D em uma única etapa, execute `demo\preparar_modelo_carro.bat`. O script pergunta antes de iniciar, pode baixar cerca de 27 GB do Jester e 6,4 GB do HaGRID, exige ao menos 35 GB livres, ambiente Python configurado e GPU NVIDIA, e o treino pode levar várias horas. Ele reutiliza datasets e checkpoints existentes e retoma treinos interrompidos quando há um checkpoint de retomada. Downloads e treinamento nunca começam automaticamente ao abrir uma demo.

Baixe os vídeos e os rótulos. O script só baixa os vídeos, e sem os rótulos nenhum treino roda:

```bash
python src/baixar_jester.py --destino data/Jester
mkdir data\Jester\rotulos
curl -L -o data/Jester/rotulos/jester-labels.bin https://apigwx-aws.qualcomm.com/qsc/public/v1/api/download/software/dataset/AIDataset/Jester/jester-labels
tar -xf data/Jester/rotulos/jester-labels.bin -C data/Jester/rotulos
```

Os rótulos devem ficar em `data/Jester/rotulos/jester_labels/`, com `train.csv`, `validation.csv` e os demais.

Para repetir o melhor treino, em uma pasta nova (`--nome`):

```bash
python src/treinar_jester.py --modelo cnn_3d --epocas 20 --lr 1e-3 --peso-falso 1.0 --aug-tempo --aug-espaco --suavizacao 0.05 --frac-sinteticos 0.1 --nome meu_treino
```

O comando de exemplo cria `meu_treino`; para disponibilizar pesos à demo padrão, treine com `--nome cnn_3d` (ou omita `--nome` com `--modelo cnn_3d`), que grava em `resultados/jester/cnn_3d/`. Em treinos experimentais, use sempre um `--nome` novo. Para continuar um treino, use `--retomar` com o `--nome` da pasta: ele parte do `ultimo.pt` que está nela e grava por cima dessa pasta. As arquiteturas disponíveis estão em `ARQUITETURAS`, em `src/modelos.py`: `cnn_3d`, `cnn_3d_leve`, `cnn_3d_larga`, `res_3d`, `r2plus1d`, `cnn_gru` e `cnn_transformer`. Depois de treinar as pastas `arq_*`, `python src/comparar_arquiteturas.py` junta os resultados e mede a latência. Para um teste rápido, use `--limite-treino 2000` e poucas épocas.

Para treinar a CNN ampliada usada pelo atalho do carro 3D, primeiro treine a CNN-base no caminho `resultados/jester/cnn_3d/melhor.pt`. Depois baixe a amostra HaGRID e treine o modelo ampliado:

```bash
python src/baixar_hagrid.py --por-classe 4000 --fracao-val 0.1
python src/treinar_gestos_novos.py --nome cnn_3d_mais_gestos --epocas 8 --jester-por-epoca 60000 --dividir-outros 1
```

O MediaPipe usa um ambiente isolado, criado no primeiro uso do atalho:

```bat
demo\python_pontos.bat --version
```

Para medir o modelo salvo, troque o caminho pelo do seu treino:

```bash
python src/calibrar_fluxo.py --modelo resultados/jester/meu_treino/melhor.pt   # falsos disparos por minuto
python src/avaliar_roc.py --modelo resultados/jester/meu_treino/melhor.pt      # ROC e AUC
```

O ranking de gestos do modelo atual roda sem o dataset, com `python src/ranking_gestos.py`, porque usa as confianças salvas em `data/interno/janelas_validacao_cnn_3d.npz`. Para outro modelo, gere esse arquivo antes com `src/calibrar_por_gesto.py`.

Para o DriverMHG, a preparação usa o `tar.exe` do Windows:

```bash
python src/baixar_drivermhg.py --destino data/DriverMHG
mkdir data\DriverMHG\anotacao
tar -xf data/DriverMHG/geral.rar -C data/DriverMHG/anotacao
python src/preparar_drivermhg.py --base data/DriverMHG
python src/treinar_drivermhg.py --modelo cnn_3d --mao direita --modalidade ir --inicio resultados/jester/cnn_3d/melhor.pt
```

Troque `--inicio` por `zero` para treinar sem o pré-treino, que é a comparação principal do trabalho.

## Resultados principais

O notebook final detalha os protocolos, resultados e limitações. Os checkpoints não fazem parte da entrega.

| Medida | Resultado |
|---|---|
| CNN 3D no teste Jester (14.743 vídeos) | 92,6% top-1; 99,4% top-5 |
| Modelo-base no fluxo simulado (100,2 min) | 3 falsos (0,03/min) |
| CNN ampliada com gestos estáticos no mesmo fluxo | 6 falsos (0,06/min) |
| CNN do Jester aplicada ao DriverMHG, sem ajuste | 31,3% em 576 rótulos equivalentes (RGB); 32,6% em IR |
| Regras de dedos em fotos HaGRIDv2 | 88,3% de acerto médio em 410 fotos |
| Regras de dedos em vídeo contínuo IPN | 84 falsos em 31,5 min (2,67/min) |
| Modelo híbrido nos clipes selecionados do carro | 87,7% em 1.300 clipes; 88,2% de comando correto |
| Teste exploratório de webcam | 123 s, um usuário, 37 comandos; sem anotação gesto a gesto |

O fluxo do Jester concatena vídeos sem gesto e é uma aproximação; não representa uma viagem real. A contagem geométrica ainda gera falsos em vídeo contínuo, e a transferência direta para DriverMHG é baixa. O protótipo não é seguro para uso em veículo.

| Experimento | Situação |
|---|---|
| Transferência Jester → DriverMHG sem ajuste | Baixo acerto; ajuste fino completo não concluído |
| Falsos disparos por minuto e curva acerto × falso disparo | Medidos em fluxo simulado do Jester e em bases externas |
| Contagem geométrica de dedos | Boa em fotos; falsos ainda altos em fluxo de vídeo |
| Comparação de arquiteturas | Treino curto controlado; detalhes em `resultados/jester/comparacao_arquiteturas.json` |

## O que não está no repositório

| O que falta | Por quê | Como obter |
|---|---|---|
| Vídeos e rótulos do Jester (cerca de 27 GB) | Tamanho e licença | Comandos em "Novos treinos" |
| Amostra HaGRID (cerca de 6,4 GB) | Tamanho e licença | `demo\preparar_modelo_carro.bat` ou comandos em "Novos treinos" |
| DriverMHG | A licença proíbe redistribuir | Comandos em "Novos treinos" |
| Amostras de frames do DriverMHG (`data/interno/*.png`, `data/DriverMHG/amostra/`) | Limite de frames publicáveis | Geradas a partir do dataset com `scripts_auxiliares/ver_gestos.py` |
| Checkpoints de treino (`.pt`) | Reproduzidos localmente; não versionados | Treine conforme "Novos treinos" |

Versões que usamos: Python 3.12.14, PyTorch 2.14.1 (CUDA 13.0), NumPy 2.5.4, OpenCV 5.0.0 e scikit-learn 1.9.1.

## Organização

```
demo/          demos, páginas HTML e atalhos .bat
  preparar_modelo_carro.bat  baixa os datasets e treina os checkpoints (opt-in)
  vendor/      bibliotecas usadas pelas páginas
src/           download, preparação, treino e avaliação
resultados/    métricas e logs de cada treino; pesos não são versionados
scripts_auxiliares/  análises avulsas que podem ser úteis
figuras/       gráficos
notebook.ipynb notebook final: métodos, experimentos, resultados e limitações
data/          datasets (fora do git, exceto as confianças em data/interno/)
```


Citação do DriverMHG: Köpüklü, O., Ledwon, T., Rong, Y., Kose, N., Rigoll, G. *DriverMHG: A Multi-Modal Dataset for Dynamic Recognition of Driver Micro Hand Gestures and a Real-Time Recognition Framework*. arXiv:2003.00951, 2020.
