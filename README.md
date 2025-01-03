# Projet interprétation et compilation

## Pré-requis

**1. OCaml**

```
sudo apt update
sudo apt install ocaml opam
```
Opam est le gestionnaire de paquets pour OCaml. Configurez-le après installation :

```
opam init
eval $(opam env)
```

**2. Dune**

Une fois Opam configuré, utilisez-le pour installer Dune :

```
opam install dune
```

**3. Menhir**

Menhir sera utilisé pour traiter le module Parser :

```
opam install menhir
```

**4. Spim**

Pour executer plus tard les fichiers contenant du code assembleur MIPS, installer spim :

```
sudo apt install spim
```

## Installation

**1. Cloner le repo**

```
git clone https://code.up8.edu/fgodin/p8-mini-compilateur.git
cd p8-mini-compilateur
```

**2. Construire le projet avec Dune**

```
cd files
dune build
```

**3. Interpréter et compiler un des fichiers de test**

```
./main.exe tests/<filename>.test
```

**4. Produire un fichier de code assembleur puis l'exécuter avec Spim**

```
./main.exe tests/<filename>.test > <filename>.s
spim -file <filename>.s
```