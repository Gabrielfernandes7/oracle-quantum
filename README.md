# Oracle Identification

Experimento de descoberta de funções ocultas (*black-box / hidden oracle*) sem conhecimento prévio de domínio, família ou escala da função, comparando abordagens clássicas e quânticas sob orçamento limitado de consultas.

## Estrutura do Repositório

- **`hidden_oracle_without_domain.ipynb`**: notebook principal com:
  - Oráculo isolado (`IsolatedEvaluator` / `OracleClient`) que impede vazamento da função secreta, do domínio `[X_MIN, X_MAX]` e dos dados de avaliação.
  - Agentes de descoberta **Clássico** (`ClassicalDiscoveryAgent`) e **Quântico** (`QuantumDiscoveryAgent`).
  - Demonstração de oráculo quântico coerente (`run_coherent_quantum_oracle_demo`) usando o algoritmo de Bernstein-Vazirani.
  - Auditoria de vazamento e justiça experimental (`run_leakage_audit`), validando ausência de variáveis globais proibidas, isolamento de bytecode, respeito ao orçamento de consultas e log de auditoria.
- **`quantum/`**: implementações explicadas em **Q#** dos algoritmos quânticos utilizados no notebook:
  - [`quantum/BernsteinVaziraniOracle.qs`](quantum/BernsteinVaziraniOracle.qs): algoritmo de Bernstein-Vazirani com oráculo de fase coerente $U_f: |x\rangle \mapsto (-1)^{s \cdot x}|x\rangle$, recuperando a máscara secreta em 1 consulta.
  - [`quantum/VariationalDataReuploading.qs`](quantum/VariationalDataReuploading.qs): circuitos variacionais com *data re-uploading* (`Q1_Z`, `Q2_ZZ_Entangled` e `Q2_Deep_Ring`) usando rotações `Ry(a*u + b)`, `Rz(c)` e emaranhamento via `CNOT`.
