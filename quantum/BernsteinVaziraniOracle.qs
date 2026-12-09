namespace HiddenFunctionOracle.Quantum {
    open Microsoft.Quantum.Canon;
    open Microsoft.Quantum.Intrinsic;
    open Microsoft.Quantum.Measurement;
    open Microsoft.Quantum.Arrays;

    /// # Resumo
    /// Oráculo de fase coerente U_f: |x> -> (-1)^(s · x) |x>.
    /// Aplica uma porta Z no qubit i sempre que o bit i da máscara secreta `secretMask` for 1.
    operation ApplyPhaseOracle(secretMask : Bool[], register : Qubit[]) : Unit is Adj + Ctl {
        for i in IndexRange(register) {
            if secretMask[i] {
                Z(register[i]);
            }
        }
    }

    /// # Resumo
    /// Algoritmo de Bernstein-Vazirani (equivalente ao `run_coherent_quantum_oracle_demo` do notebook).
    /// Recupera uma máscara binária secreta `s` com apenas 1 consulta coerente ao oráculo U_f,
    /// enquanto um algoritmo clássico determinístico precisa de n consultas no pior caso.
    ///
    /// # Passos
    /// 1. Superposição uniforme: aplica H em todos os n qubits -> (1/sqrt(2^n)) sum_x |x>.
    /// 2. Consulta coerente: aplica U_f em paralelo sobre toda a superposição.
    /// 3. Interferência: aplica H novamente em todos os qubits, cancelando estados != |s>.
    /// 4. Medição: colapsa o registrador diretamente na string de bits `s`.
    operation RunBernsteinVazirani(secretMask : Bool[]) : Result[] {
        let nQubits = Length(secretMask);
        use register = Qubit[nQubits];

        // 1. Cria superposição uniforme
        ApplyToEach(H, register);

        // 2. Consulta única ao oráculo de fase coerente U_f
        ApplyPhaseOracle(secretMask, register);

        // 3. Transformada de Hadamard para interferência construtiva em |s>
        ApplyToEach(H, register);

        // 4. Medição e liberação dos qubits
        return MeasureEachZ(register);
    }

    /// # Resumo
    /// Ponto de entrada de demonstração com máscara secreta 0b1011 (em ordem little-endian: [true, true, false, true]).
    @EntryPoint()
    operation DemoBernsteinVazirani() : Result[] {
        let secretMask = [true, true, false, true];
        return RunBernsteinVazirani(secretMask);
    }
}
