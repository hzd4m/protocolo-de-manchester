{- =====================================================================
   Classificador de Triagem Hospitalar - Paradigma Funcional (Haskell)
   Protocolo de Manchester simplificado.

   Filosofia funcional respeitada:
     - Tipos algebricos: Nivel, Paciente, Regra.
     - Funcoes PURAS e dados IMUTAVEIS: nenhum IORef, nenhum estado.
     - As regras sao uma LISTA de valores (predicado + cor + texto).
     - Prioridade resolvida por composicao de funcoes puras:
         filtramos as regras verdadeiras (filter) e tomamos o maximo
         da gravidade (maximum) sobre as cores das regras ativadas.

   Compilar: ghc -o triagem Triagem.hs
   Executar: ./triagem
   (ou interpretar: runghc Triagem.hs)
   ===================================================================== -}

module Main where

import Data.List (find)   -- find usado na checagem de sintoma

-- ---- Tipos algebricos ------------------------------------------------
-- A ORDEM dos construtores define a prioridade: deriving Ord faz
-- Azul < Verde < Amarelo < Laranja < Vermelho automaticamente.
data Nivel = Azul | Verde | Amarelo | Laranja | Vermelho
    deriving (Show, Eq, Ord)

-- Paciente e um registro imutavel (a entrada do problema).
data Paciente = Paciente
    { temperatura :: Double
    , pressao     :: Int
    , freqCardiaca:: Int
    , sintomas    :: [String]
    , idade       :: Int
    }

-- Uma Regra associa uma cor, um predicado puro e um texto.
data Regra = Regra
    { corDaRegra   :: Nivel
    , condicao     :: Paciente -> Bool
    , textoRegra   :: String
    }

-- ---- Auxiliar puro ---------------------------------------------------
temSintoma :: Paciente -> String -> Bool
temSintoma p s = case find (== s) (sintomas p) of
                   Just _  -> True
                   Nothing -> False

-- ---- Tabela de regras (secao 2.3) como dados -------------------------
regras :: [Regra]
regras =
  [ Regra Vermelho (\p -> temSintoma p "dor_peito")              "sintoma: dor_peito"
  , Regra Vermelho (\p -> temSintoma p "falta_ar")               "sintoma: falta_ar"
  , Regra Vermelho (\p -> freqCardiaca p > 150)                  "frequencia_cardiaca > 150"
  , Regra Laranja  (\p -> temperatura p > 39.5)                  "temperatura > 39.5"
  , Regra Laranja  (\p -> pressao p > 180)                       "pressao_sistolica > 180"
  , Regra Laranja  (\p -> freqCardiaca p > 120)                  "frequencia_cardiaca > 120"
  , Regra Amarelo  (\p -> temperatura p > 38.0)                  "temperatura > 38"
  , Regra Amarelo  (\p -> pressao p > 140)                       "pressao_sistolica > 140"
  , Regra Amarelo  (\p -> idade p > 70)                          "idade > 70"
  , Regra Verde    (\p -> temperatura p >= 37.5 && temperatura p <= 38.0) "temperatura entre 37.5 e 38"
  , Regra Verde    (\p -> pressao p >= 130 && pressao p <= 140)  "pressao_sistolica entre 130 e 140"
  ]

-- ---- Nucleo da classificacao (puro) ----------------------------------
-- Passo 1: selecionar as regras verdadeiras para o paciente.
regrasAtivas :: Paciente -> [Regra]
regrasAtivas p = filter (\r -> condicao r p) regras

-- Passo 2: a cor final e o MAXIMO das cores ativadas; se nenhuma
-- regra disparou, e Azul. (maximum sobre Nivel usa o deriving Ord.)
classificar :: Paciente -> (Nivel, [String])
classificar p =
    let ativas = regrasAtivas p
        nivel  = if null ativas
                    then Azul
                    else maximum (map corDaRegra ativas)
        justs  = map rotular ativas
    in (nivel, justs)
  where
    rotular r = "[" ++ show (corDaRegra r) ++ "] " ++ textoRegra r

-- ---- Apresentacao (isolada na IO, fora da logica pura) ---------------
imprimir :: String -> Paciente -> IO ()
imprimir titulo p = do
    let (nivel, justs) = classificar p
    putStrLn ("=== " ++ titulo ++ " ===")
    putStrLn ("Nivel de urgencia: " ++ show nivel)
    putStrLn "Justificativas:"
    if null justs
        then putStrLn "  (nenhuma regra ativada)"
        else mapM_ (\j -> putStrLn ("  - " ++ j)) justs
    putStrLn ""

main :: IO ()
main = do
    let caso1 = Paciente 39.8 175 118 ["febre", "tontura"] 45  -- secao 3
    let caso2 = Paciente 39.8 135 110 ["febre"] 72             -- secao 8
    imprimir "CASO 1 (secao 3)" caso1
    imprimir "CASO 2 (secao 8)" caso2
