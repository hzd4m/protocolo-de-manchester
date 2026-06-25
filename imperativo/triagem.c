/* =====================================================================
 * Classificador de Triagem Hospitalar - Paradigma Imperativo (C)
 * ---------------------------------------------------------------------
 * Protocolo de Manchester simplificado.
 *
 * Filosofia imperativa respeitada:
 *   - Dados em structs (Paciente, Resultado).
 *   - Estado mutável explícito: acumulamos justificativas num array e
 *     atualizamos a cor final por comparacao numerica de prioridade.
 *   - Fluxo de controle por cadeia de decisao (if) em ordem de gravidade.
 *
 * Compilar: gcc -o triagem triagem.c -std=c11 -Wall
 * Executar: ./triagem
 * ===================================================================== */

#include <stdio.h>
#include <string.h>

/* ---- Modelo de dados -------------------------------------------------
 * A prioridade das cores e representada por um inteiro: quanto MAIOR,
 * mais grave. Isso permite escolher o nivel final por comparacao
 * numerica (max), exatamente como pede a secao 2.4 do enunciado.        */
#define AZUL     0
#define VERDE    1
#define AMARELO  2
#define LARANJA  3
#define VERMELHO 4

#define MAX_SINTOMAS 16
#define MAX_JUSTIF   16
#define TAM_TEXTO    64

/* Struct Paciente: a entrada do problema (secao 2.1). */
typedef struct {
    double temperatura;
    int    pressao_sistolica;
    int    frequencia_cardiaca;
    char   sintomas[MAX_SINTOMAS][TAM_TEXTO];
    int    n_sintomas;
    int    idade;
} Paciente;

/* Struct Resultado: a saida (secao 2.2). Guarda o nivel mais grave
 * encontrado ate o momento e a lista de TODAS as justificativas. */
typedef struct {
    int  nivel;
    char justificativas[MAX_JUSTIF][TAM_TEXTO];
    int  n_justif;
} Resultado;

/* ---- Funcoes auxiliares ---------------------------------------------- */

/* Procura um sintoma na lista do paciente. Retorna 1 se achou. */
static int tem_sintoma(const Paciente *p, const char *alvo) {
    for (int i = 0; i < p->n_sintomas; i++) {
        if (strcmp(p->sintomas[i], alvo) == 0) return 1;
    }
    return 0;
}

/* Registra uma justificativa (efeito colateral sobre o Resultado) e,
 * se a cor desta regra for mais grave que a atual, promove o nivel.
 * Aqui esta o coracao da prioridade: max(nivel_atual, cor_da_regra). */
static void ativar(Resultado *r, int cor_da_regra, const char *texto) {
    if (r->n_justif < MAX_JUSTIF) {
        strncpy(r->justificativas[r->n_justif], texto, TAM_TEXTO - 1);
        r->justificativas[r->n_justif][TAM_TEXTO - 1] = '\0';
        r->n_justif++;
    }
    if (cor_da_regra > r->nivel) {   /* prevalece a maior gravidade */
        r->nivel = cor_da_regra;
    }
}

/* ---- Motor de classificacao ------------------------------------------ */
static Resultado classificar(const Paciente *p) {
    Resultado r;
    r.nivel = AZUL;
    r.n_justif = 0;

    if (tem_sintoma(p, "dor_peito"))
        ativar(&r, VERMELHO, "[VERMELHO] sintoma: dor_peito");
    if (tem_sintoma(p, "falta_ar"))
        ativar(&r, VERMELHO, "[VERMELHO] sintoma: falta_ar");
    if (p->frequencia_cardiaca > 150)
        ativar(&r, VERMELHO, "[VERMELHO] frequencia_cardiaca > 150");

    if (p->temperatura > 39.5)
        ativar(&r, LARANJA, "[LARANJA] temperatura > 39.5");
    if (p->pressao_sistolica > 180)
        ativar(&r, LARANJA, "[LARANJA] pressao_sistolica > 180");
    if (p->frequencia_cardiaca > 120)
        ativar(&r, LARANJA, "[LARANJA] frequencia_cardiaca > 120");

    if (p->temperatura > 38.0)
        ativar(&r, AMARELO, "[AMARELO] temperatura > 38");
    if (p->pressao_sistolica > 140)
        ativar(&r, AMARELO, "[AMARELO] pressao_sistolica > 140");
    if (p->idade > 70)
        ativar(&r, AMARELO, "[AMARELO] idade > 70");

    if (p->temperatura >= 37.5 && p->temperatura <= 38.0)
        ativar(&r, VERDE, "[VERDE] temperatura entre 37.5 e 38");
    if (p->pressao_sistolica >= 130 && p->pressao_sistolica <= 140)
        ativar(&r, VERDE, "[VERDE] pressao_sistolica entre 130 e 140");

    return r;
}

/* ---- Apresentacao (fora da logica central) --------------------------- */

static const char *nome_cor(int nivel) {
    switch (nivel) {
        case VERMELHO: return "VERMELHO";
        case LARANJA:  return "LARANJA";
        case AMARELO:  return "AMARELO";
        case VERDE:    return "VERDE";
        default:       return "AZUL";
    }
}

static void imprimir(const Paciente *p, const Resultado *r) {
    printf("Paciente: temp=%.1f pressao=%d fc=%d idade=%d\n",
           p->temperatura, p->pressao_sistolica,
           p->frequencia_cardiaca, p->idade);
    printf("Nivel de urgencia: %s\n", nome_cor(r->nivel));
    printf("Justificativas:\n");
    if (r->n_justif == 0) {
        printf("  (nenhuma regra ativada)\n");
    } else {
        for (int i = 0; i < r->n_justif; i++)
            printf("  - %s\n", r->justificativas[i]);
    }
    printf("\n");
}

int main(void) {
    Paciente caso1 = {
        .temperatura = 39.8, .pressao_sistolica = 175,
        .frequencia_cardiaca = 118, .idade = 45,
        .sintomas = {"febre", "tontura"}, .n_sintomas = 2
    };

    Paciente caso2 = {
        .temperatura = 39.8, .pressao_sistolica = 135,
        .frequencia_cardiaca = 110, .idade = 72,
        .sintomas = {"febre"}, .n_sintomas = 1
    };

    printf("=== CASO 1 (secao 3) ===\n");
    Resultado r1 = classificar(&caso1);
    imprimir(&caso1, &r1);

    printf("=== CASO 2 (secao 8) ===\n");
    Resultado r2 = classificar(&caso2);
    imprimir(&caso2, &r2);

    return 0;
}
