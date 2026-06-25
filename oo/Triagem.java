/* =====================================================================
 * Classificador de Triagem Hospitalar - Paradigma Orientado a Objetos
 * Java - protocolo de Manchester simplificado.
 *
 * Filosofia OO respeitada:
 *   - Cada regra de triagem e um OBJETO (padrao Strategy) que implementa
 *     a interface CriterioTriagem.
 *   - O MotorTriagem nao conhece as regras concretas: recebe uma lista
 *     de criterios e as orquestra. Adicionar regra = adicionar objeto.
 *   - Encapsulamento: Paciente e ResultadoTriagem guardam seus dados.
 *   - Prioridade modelada no enum NivelUrgencia.
 *
 * Compilar: javac Triagem.java
 * Executar: java Triagem
 * ===================================================================== */

import java.util.ArrayList;
import java.util.Arrays;
import java.util.List;

/* ---- Enum com prioridade embutida ------------------------------------
 * A ordem de declaracao ja define a gravidade (ordinal crescente).
 * compareTo() compara ordinais, entao "mais grave" = ordinal maior.    */
enum NivelUrgencia {
    AZUL, VERDE, AMARELO, LARANJA, VERMELHO;
}

/* ---- Entidade Paciente (encapsula a entrada) ------------------------- */
class Paciente {
    final double temperatura;
    final int pressaoSistolica;
    final int frequenciaCardiaca;
    final List<String> sintomas;
    final int idade;

    Paciente(double temperatura, int pressaoSistolica, int frequenciaCardiaca,
             List<String> sintomas, int idade) {
        this.temperatura = temperatura;
        this.pressaoSistolica = pressaoSistolica;
        this.frequenciaCardiaca = frequenciaCardiaca;
        this.sintomas = sintomas;
        this.idade = idade;
    }

    boolean temSintoma(String s) { return sintomas.contains(s); }
}

/* ---- Strategy: a abstracao de uma regra ------------------------------
 * Cada criterio sabe (a) qual cor representa, (b) se dispara para um
 * paciente e (c) qual texto de justificativa produzir.                  */
interface CriterioTriagem {
    NivelUrgencia nivel();
    boolean avalia(Paciente p);
    String justificativa();
}

/* Implementacao generica reutilizavel: recebe a cor, um predicado
 * (via lambda) e o texto. Evita criar uma classe por regra mantendo
 * cada regra como um objeto independente. */
class Regra implements CriterioTriagem {
    private final NivelUrgencia nivel;
    private final java.util.function.Predicate<Paciente> condicao;
    private final String texto;

    Regra(NivelUrgencia nivel, java.util.function.Predicate<Paciente> condicao, String texto) {
        this.nivel = nivel;
        this.condicao = condicao;
        this.texto = texto;
    }

    public NivelUrgencia nivel() { return nivel; }
    public boolean avalia(Paciente p) { return condicao.test(p); }
    public String justificativa() { return texto; }
}

/* ---- Resultado (encapsula a saida) ----------------------------------- */
class ResultadoTriagem {
    private NivelUrgencia nivel = NivelUrgencia.AZUL;
    private final List<String> justificativas = new ArrayList<>();

    void registrar(CriterioTriagem c) {
        justificativas.add("[" + c.nivel() + "] " + c.justificativa());
        if (c.nivel().compareTo(nivel) > 0) {   // prevalece a maior gravidade
            nivel = c.nivel();
        }
    }

    NivelUrgencia getNivel() { return nivel; }
    List<String> getJustificativas() { return justificativas; }
}

/* ---- Motor de classificacao -----------------------------------------
 * Nao contem nenhuma regra de negocio: apenas percorre a lista de
 * criterios injetada e delega ao ResultadoTriagem a logica de prioridade.*/
class MotorTriagem {
    private final List<CriterioTriagem> criterios;

    MotorTriagem(List<CriterioTriagem> criterios) { this.criterios = criterios; }

    ResultadoTriagem classificar(Paciente p) {
        ResultadoTriagem r = new ResultadoTriagem();
        for (CriterioTriagem c : criterios) {
            if (c.avalia(p)) r.registrar(c);
        }
        return r;
    }
}

/* ---- Composicao das regras + execucao -------------------------------- */
public class Triagem {

    /* A "tabela de regras" do enunciado vira uma lista de objetos. */
    static List<CriterioTriagem> regrasManchester() {
        return Arrays.asList(
            new Regra(NivelUrgencia.VERMELHO, p -> p.temSintoma("dor_peito"),            "sintoma: dor_peito"),
            new Regra(NivelUrgencia.VERMELHO, p -> p.temSintoma("falta_ar"),             "sintoma: falta_ar"),
            new Regra(NivelUrgencia.VERMELHO, p -> p.frequenciaCardiaca > 150,           "frequencia_cardiaca > 150"),
            new Regra(NivelUrgencia.LARANJA,  p -> p.temperatura > 39.5,                 "temperatura > 39.5"),
            new Regra(NivelUrgencia.LARANJA,  p -> p.pressaoSistolica > 180,             "pressao_sistolica > 180"),
            new Regra(NivelUrgencia.LARANJA,  p -> p.frequenciaCardiaca > 120,           "frequencia_cardiaca > 120"),
            new Regra(NivelUrgencia.AMARELO,  p -> p.temperatura > 38.0,                 "temperatura > 38"),
            new Regra(NivelUrgencia.AMARELO,  p -> p.pressaoSistolica > 140,             "pressao_sistolica > 140"),
            new Regra(NivelUrgencia.AMARELO,  p -> p.idade > 70,                         "idade > 70"),
            new Regra(NivelUrgencia.VERDE,    p -> p.temperatura >= 37.5 && p.temperatura <= 38.0, "temperatura entre 37.5 e 38"),
            new Regra(NivelUrgencia.VERDE,    p -> p.pressaoSistolica >= 130 && p.pressaoSistolica <= 140, "pressao_sistolica entre 130 e 140")
        );
    }

    static void imprimir(String titulo, Paciente p, ResultadoTriagem r) {
        System.out.println("=== " + titulo + " ===");
        System.out.println("Nivel de urgencia: " + r.getNivel());
        System.out.println("Justificativas:");
        if (r.getJustificativas().isEmpty()) {
            System.out.println("  (nenhuma regra ativada)");
        } else {
            for (String j : r.getJustificativas()) System.out.println("  - " + j);
        }
        System.out.println();
    }

    public static void main(String[] args) {
        MotorTriagem motor = new MotorTriagem(regrasManchester());

        Paciente caso1 = new Paciente(39.8, 175, 118,
                Arrays.asList("febre", "tontura"), 45);
        Paciente caso2 = new Paciente(39.8, 135, 110,
                Arrays.asList("febre"), 72);

        imprimir("CASO 1 (secao 3)", caso1, motor.classificar(caso1));
        imprimir("CASO 2 (secao 8)", caso2, motor.classificar(caso2));
    }
}
