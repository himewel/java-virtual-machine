# Java Virtual Machine (FPGA)

Implementação em VHDL de uma máquina virtual simplificada inspirada na JVM, desenvolvida como trabalho para o componente curricular de Sistemas Digitais no curso de Engenharia de Computação da Universidade Federal do Pampa.

O projeto foi sintetizado para um FPGA **Altera Cyclone III (EP3C25F324C6)** usando **Quartus II 13.0 SP1**.

## Estrutura do repositório

```
.
├── Java.qpf / Java.qsf   # Projeto Quartus (síntese e simulação integrada)
├── *.vhd                 # Código-fonte VHDL para síntese no FPGA
├── waveforms/            # Formas de onda (.vwf) para simulação no Quartus
└── modelsim/             # Simulação RTL standalone com ModelSim
    ├── *.vhd             # Fontes adaptadas para simulação (com sinais de depuração)
    ├── TESTBENCH.vhd     # Bancada de testes
    ├── wave.do           # Script de formas de onda do ModelSim
    ├── Java.mpf          # Projeto ModelSim
    └── *.data            # Programas de exemplo para carregar na ROM (opcional)
```

Os arquivos em `db/`, `incremental_db/`, `output_files/` e `simulation/` são gerados automaticamente pelo Quartus e não fazem parte do repositório. Eles são recriados ao compilar o projeto.

### Diferença entre as duas pastas de fontes

Os arquivos `.vhd` na raiz são usados pelo Quartus para síntese no FPGA. Os arquivos em `modelsim/` são variantes para simulação RTL: expõem sinais adicionais de depuração (por exemplo, `state_out` e `stack_out2` em `Main.vhd`) e usam interfaces ligeiramente diferentes em alguns módulos (como `RAM.vhd`, que aceita endereço em `std_logic_vector`).

## Requisitos

- [Quartus II 13.0 SP1](https://www.intel.com/content/www/us/en/collections/products/fpga/software/downloads.html) (ou versão compatível)
- ModelSim-Altera (incluído na instalação do Quartus) ou ModelSim/Questa standalone

## Compilação (síntese no FPGA)

1. Abra o projeto `Java.qpf` no Quartus II.
2. Verifique as configurações do dispositivo em **Assignments → Device** (Cyclone III, EP3C25F324C6).
3. Execute **Processing → Start Compilation** (ou `Ctrl+L`).
4. Os artefatos gerados aparecerão em `output_files/` (por exemplo, `Java.sof` para programar o FPGA).

## Simulação

### Opção 1: Quartus + ModelSim-Altera (NativeLink)

1. Abra `Java.qpf` no Quartus.
2. Configure a ferramenta de simulação em **Assignments → Settings → EDA Tool Settings → Simulation** (ModelSim-Altera, VHDL, netlist funcional).
3. Selecione a forma de onda desejada em `waveforms/` (o projeto referencia `Waveform.vwf` até `Waveform4.vwf`).
4. Execute **Processing → Start Simulation** (ou **Tools → Run Simulation Tool → RTL Simulation**).

### Opção 2: ModelSim standalone

1. Entre na pasta `modelsim/`.
2. Abra o projeto `Java.mpf` no ModelSim (ou pela linha de comando):

   ```bash
   cd modelsim
   vlib work
   vcom -2002 BRANCH.vhd CONTROLE.vhd PC.vhd RAM.vhd Stack.vhd ULA.vhd VAR.vhd Main.vhd TESTBENCH.vhd
   vsim -t ps work.TESTBENCH
   do wave.do
   run -all
   ```

3. O programa inicial da ROM está definido na função `init_rom` de `modelsim/RAM.vhd`. Para testar outros programas, descomente uma das linhas `InitRomFromFile` e use os arquivos `.data` correspondentes:

   | Arquivo       | Descrição (programa de teste)      |
   |---------------|------------------------------------|
   | `soma2e4.data`   | Soma de 2 + 4                      |
   | `compara2e3.data`| Comparação condicional (2 e 3)     |
   | `somaAte5.data`  | Soma iterativa até 5               |

## Conjunto de instruções

Os dados são armazenados na RAM com 8 bits. A maioria das instruções é identificada pelos 4 bits de maior magnitude; algumas usam 5 bits.

| Opcode   | Instrução    | Descrição |
|----------|--------------|-----------|
| `0000`   | `iconst_<n>` | Insere um inteiro na pilha. Se o 4º bit de menor magnitude for `1`, os 3 bits seguintes definem N positivo; caso contrário, N é negativo. |
| `00010`  | `bipush`     | Insere na pilha o inteiro da posição de memória seguinte. |
| `00011`  | `iload`      | Carrega da memória de dados para a pilha; o endereço está na posição seguinte. |
| `0010x`  | `iload_<n>`  | Carrega da memória de dados para a pilha; o endereço está nos 3 bits de menor magnitude. |
| `0011`   | `istore`     | Armazena da pilha na memória de dados; o endereço está na posição seguinte. |
| `0101`   | `istore_<n>` | Armazena da pilha na memória de dados; o endereço está nos 3 bits de menor magnitude. |
| `0110`   | `iadd`/`isub`/`imul` | Dois inteiros da pilha vão para a ULA. Os 2 bits de menor magnitude definem a operação: `00` soma, `10` subtração, `01` multiplicação. |
| `1010`   | `if_icmp`    | Compara dois inteiros da pilha. Se verdadeiro, pula as duas posições seguintes (endereços de salto); se falso, carrega os endereços e salta no PC. Comparações nos 4 bits de menor magnitude: `1111` EQ, `0000` NE, `0001` LT, `0010` GE, `0011` GT, `0100` LE. |
| `1011`   | `goto`       | Salto incondicional usando os inteiros das duas posições seguintes. |
| `1100`   | `goto_w`     | Salto incondicional usando os inteiros das quatro posições seguintes. |

## Módulos

| Módulo     | Função |
|------------|--------|
| `Main`     | Entidade de topo; integra todos os componentes |
| `CONTROLE` | Unidade de controle; decodifica instruções e coordena o fluxo |
| `PC`       | Contador de programa |
| `RAM`      | Memória de instruções e dados |
| `Stack`    | Pilha de operandos |
| `ULA`      | Unidade lógica e aritmética |
| `VAR`      | Variáveis locais (memória indexada) |
| `BRANCH`   | Lógica de comparação e desvios condicionais |
