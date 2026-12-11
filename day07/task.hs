-- SPDX-FileCopyrightText: © 2026, Serhii “GooRoo” Olendarenko
-- SPDX-License-Identifier: BlueOak-1.0.0

import Control.Monad (join)
import Data.Map.Lazy qualified as M
import Data.Maybe (mapMaybe)
import System.Environment (getArgs)

type Name = String

type Point = (Int, Int)

data Instruction
  = At Point
  | From Point Name
  | Between Name Name
  deriving (Show, Eq)

parsePoint :: String -> Point
parsePoint s =
  let (x, ',' : y) = break (== ',') s
      number = read . dropWhile (== '+')
   in (number x, number y)

parseLine :: String -> (Name, Instruction)
parseLine line = case words line of
  [name, "is", "at", p] ->
    (name, At (parsePoint p))
  [name, "is", p, "from", ref] ->
    (name, From (parsePoint p) ref)
  [name, "is", "between", a, "and", b] ->
    (name, Between a b)
  _ -> error $ "Invalid instruction: " ++ line

loadInstructions :: FilePath -> IO (M.Map Name Instruction)
loadInstructions path =
  M.fromList . map parseLine . lines <$> readFile path

-- Task 1

resolve :: M.Map Name Instruction -> M.Map Name Point
resolve instructions = M.mapMaybe id coordinates
  where
    coordinates = M.map evaluate instructions

    lookupPoint ref = join (M.lookup ref coordinates)

    evaluate (At p) = Just p
    evaluate (From (dx, dy) ref) = do
      (x, y) <- lookupPoint ref
      pure (x + dx, y + dy)
    evaluate (Between a b) = do
      (x1, y1) <- lookupPoint a
      (x2, y2) <- lookupPoint b
      pure ((x1 + x2) `div` 2, (y1 + y2) `div` 2)

-- Task 2

type Equation = (M.Map Name Int, Point)

type RPoint = (Rational, Rational)

type REquation = (M.Map Name Rational, RPoint)

toEquation :: (Name, Instruction) -> Equation
toEquation (n, At p) =
  (M.singleton n 1, p)
toEquation (n, From p ref) =
  (M.fromListWith (+) [(n, 1), (ref, -1)], p)
toEquation (n, Between a b) =
  (M.fromListWith (+) [(n, 2), (a, -1), (b, -1)], (0, 0))

substitute :: M.Map Name RPoint -> REquation -> REquation
substitute known (coeffs, rhs) =
  M.foldlWithKey' step (M.empty, rhs) coeffs
  where
    step (unknown, (x, y)) name k
      | k == 0 = (unknown, (x, y))
      | Just (px, py) <- M.lookup name known =
          (unknown, (x - k * px, y - k * py))
      | otherwise =
          (M.insert name k unknown, (x, y))

solveSingle :: REquation -> Maybe (Name, RPoint)
solveSingle (coeffs, (x, y)) =
  case M.toList coeffs of
    [(name, k)]
      | k /= 0 ->
          Just (name, (x / k, y / k))
    _ -> Nothing

toRationalEquation :: Equation -> REquation
toRationalEquation (coeffs, (x, y)) =
  (M.map fromIntegral coeffs, (fromIntegral x, fromIntegral y))

solve :: [REquation] -> M.Map Name RPoint
solve equations = go M.empty
  where
    go known =
      let reduced = map (substitute known) equations
          discovered = M.fromList (mapMaybe solveSingle reduced)
          known' = M.union known discovered
       in if M.size known' == M.size known
            then known
            else go known'

eliminate :: Name -> REquation -> REquation -> REquation
eliminate name (pivot, (px, py)) eq@(coeffs, (x, y)) =
  case M.lookup name coeffs of
    Nothing -> eq
    Just k ->
      let factor = k / (pivot M.! name)
          coeffs' =
            M.unionWith
              (+)
              coeffs
              (M.map (* (-factor)) pivot)
       in ( M.filter (/= 0) coeffs',
            (x - factor * px, y - factor * py)
          )

rref :: [REquation] -> [REquation]
rref = go [] . filter (not . M.null . fst)
  where
    go done [] = done
    go done (pivot : rest) =
      let name = fst $ M.findMin (fst pivot)
          reduce = eliminate name pivot
          done' = map reduce done
          rest' =
            filter (not . M.null . fst) $
              map reduce rest
       in go (pivot : done') rest'

-- Main

main :: IO ()
main = do
  [path] <- getArgs
  raw <- map parseLine . lines <$> readFile path

  let instructions = M.fromList raw
      coordinates = resolve instructions
      (x1, y1) = coordinates M.! "SHOVEL"

  putStrLn $ "Part One: " ++ show x1 ++ "," ++ show y1

  let equations = map (toRationalEquation . toEquation) raw
      solved = solve equations
      remaining = map (substitute solved) equations
      reduced = rref remaining
      recovered = M.fromList $ mapMaybe solveSingle reduced
      allSolved = M.union solved recovered

  case M.lookup "X" allSolved of
    Nothing -> putStrLn "Part Two: N/A"
    Just (x2, y2) ->
      putStrLn $
        "Part Two: "
          ++ show (round x2 :: Int)
          ++ ","
          ++ show (round y2 :: Int)
