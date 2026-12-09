namespace HiddenFunctionOracle.Quantum {
    open Microsoft.Quantum.Intrinsic;
    open Microsoft.Quantum.Measurement;
    open Microsoft.Quantum.Math;

    /// # Resumo
    /// Circuito variacional de 1 qubit com data re-uploading (`Q1_Z` no QuantumDiscoveryAgent).
    /// # Funcionamento
    /// Em cada camada l (de 3), codifica a entrada escalar `u` junto com os parâmetros treináveis
    /// (a, b, c) via rotações Ry(a * u + b) e Rz(c). Ao final, mede na base Z para estimar <Z>.
    operation ApplyQ1ZCircuit(u : Double, params : Double[], qubit : Qubit) : Unit {
        let nLayers = 3;
        for l in 0 .. nLayers - 1 {
            let a = params[3 * l];
            let b = params[3 * l + 1];
            let c = params[3 * l + 2];
            Ry(a * u + b, qubit);
            Rz(c, qubit);
        }
    }

    /// # Resumo
    /// Circuito variacional de 2 qubits com emaranhamento (`Q2_ZZ_Entangled` e `Q2_Deep_Ring`).
    ///
    /// # Funcionamento
    /// - `Q2_ZZ_Entangled`: 3 camadas com rotações locais Ry/Rz em ambos os qubits seguidas de CNOT(0, 1).
    /// - `Q2_Deep_Ring`: 4 camadas com anel bidirecional de emaranhamento: CNOT(0, 1) e CNOT(1, 0).
    operation ApplyQ2EntangledCircuit(
        u : Double,
        params : Double[],
        nLayers : Int,
        deepRing : Bool,
        q0 : Qubit,
        q1 : Qubit
    ) : Unit {
        for l in 0 .. nLayers - 1 {
            let base = 6 * l;
            Ry(params[base] * u + params[base + 1], q0);
            Rz(params[base + 2], q0);

            Ry(params[base + 3] * u + params[base + 4], q1);
            Rz(params[base + 5], q1);

            // Emaranhamento entre os dois qubits
            CNOT(q0, q1);
            if deepRing {
                CNOT(q1, q0);
            }
        }
    }

    /// # Resumo
    /// Executa uma amostra do circuito `Q1_Z` e retorna a medição na base Z.
    operation SampleQ1Z(u : Double, params : Double[]) : Result {
        use q = Qubit();
        ApplyQ1ZCircuit(u, params, q);
        return MResetZ(q);
    }

    /// # Resumo
    /// Executa uma amostra do circuito `Q2_ZZ_Entangled` (3 camadas) ou `Q2_Deep_Ring` (4 camadas)
    /// e retorna as medições na base Z dos dois qubits.
    operation SampleQ2(u : Double, params : Double[], deepRing : Bool) : (Result, Result) {
        let nLayers = deepRing ? 4 | 3;
        use (q0, q1) = (Qubit(), Qubit());
        ApplyQ2EntangledCircuit(u, params, nLayers, deepRing, q0, q1);
        return (MResetZ(q0), MResetZ(q1));
    }
}
