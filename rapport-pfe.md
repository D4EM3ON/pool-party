# Introduction

*L’introduction présente d’abord clairement le thème du projet et fait une mise en contexte. En particulier, elle énonce la pertinence du sujet en rapport avec votre formation et situe ce projet par rapport à ce qui existe (si pertinent).*

*Puis, les objectifs généraux et spécifiques du projet fixés au début du projet sont exprimés clairement. Parler de l’atteinte ou non des objectifs. En plus des objectifs, parler des livrables qui avaient été fixés au début du projet. S’il y a des écarts entre vos livrables et ceux attendus, expliquez les écarts.*

Dans un graphique statistique où plusieurs courbes sont tracées, la façon la plus lisible d’identifier chacune est d’écrire son nom au bout de la courbe. Sans traitement, ces étiquettes se retrouvent souvent les unes sur les autres. Il faut donc les déplacer pour qu’elles ne se chevauchent plus et restent dans la zone du graphique, tout en les gardant le plus près possible de leur courbe. Les paquets R *directlabels* (Hocking 2026) et *animint2* (Hocking, Wickham, et al. 2026), maintenus par le professeur Toby Dylan Hocking, calculent ces positions par programmation quadratique, cubique en temps et quadratique en espace selon le nombre d’étiquettes. Cependant, ce problème se ramène à une régression isotone : trouver la suite non décroissante qui s’ajuste le mieux à une suite de valeurs. Elle se résout en temps linéaire avec l’algorithme PAVA (*Pool Adjacent Violators Algorithm*), qui parcourt les données et fusionne à leur moyenne les blocs voisins qui sont dans le mauvais ordre.

Cet algorithme est assez simple pour que des dizaines de paquets en aient leur propre implémentation, et elles ne se valent pas toutes : leur complexité spatiale et temporelle va de linéaire à cubique, et une même fonction peut être linéaire sur des données et quadratiques sur d’autres. Deux travaux servent de point de départ. de Leeuw, Hornik et Mair (2009) dressent la liste des implémentations de PAVA alors disponibles en R, mais sans les comparer : leur article ne mesure ni leur complexité spatiale ni temporelle. Busing (2022) propose une implémentation linéaire et la compare en détail à d’autres, mais sa comparaison laisse de côté plusieurs fonctions de la liste de 2009 et, forcément, celles parues depuis. Notre projet se dédie donc à répondre à la question : quelle fonction en R, disponible sur CRAN (R Core Team 2026), est la plus rapide et prend le moins de mémoire?

Le sujet est directement lié à ma formation en informatique. Il mobilise l’analyse d’algorithmes (complexité en temps et en espace, meilleur et pire cas), la lecture de code dans plusieurs langages (R, C, C++, Python) et la mesure empirique reproductible de performances.

L’objectif général était d’identifier l’implémentation de la régression isotone la plus efficace pour le positionnement d’étiquettes. Trois objectifs spécifiques, qui correspondent aux trois livrables du plan de projet, en découlaient :

1.  Remplir un tableau des implémentations existantes

    Documenter le langage, les années de maintenance, s’ils supportent les poids et les bornes, la complexité en temps et en espace, ainsi que la documentation de cette complexité.

2.  Évaluer l’algorithme linéaire de Busing (2022)

    Montrer qu’il est linéaire et pourquoi, puis l’étendre pour supporter les poids et les bornes.

3.  Rédiger un rapport

    Présenter les résultats du tableau et les graphiques de l’analyse empirique.

Le premier objectif est dépassé. Le tableau couvre 31 fonctions (29 en R, 2 en Python), versus le 16 estimé initialement, qui a ainsi pris beaucoup plus de temps que prévu. Toutes les fonctions ont été mesurées en temps et en espace sur six jeux de données choisis pour révéler leur meilleur et leur pire cas. Leurs résultats ont aussi été validés contre ceux de la programmation quadratique (qui était l’algorithme de base qui était utilisé dans notre problème de placement d’étiquettes), ce qui a validé la plupart des fonctions et aussi montré quelques-unes qui renvoyaient un mauvais résultat.

Le deuxième objectif est atteint en partie, et c’est là que se trouve le principal écart. La linéarité de `monotone::monotone()`, la fonction de Busing (2022), est établie empiriquement plutôt que par une preuve formelle. L’extension aux poids et aux bornes s’est avérée inutile : la fonction accepte déjà les poids, et les bornes s’obtiennent en tronquant la solution, sans modifier l’algorithme (voir [l’implémentation des bornes dans la régression isotone de scikit-learn](https://github.com/scikit-learn/scikit-learn/blob/052964d31/sklearn/isotonic.py#L171) (Pedregosa et al. 2011)). Par contre, le tableau a montré que `monotone::monotone()` n’est pas la seule fonction linéaire : parmi les fonctions publiées dans des paquets sur R, 11 sont linéaires en temps et en espace sur toutes les données. L’effort prévu pour l’extension a donc été réorienté vers la comparaison de toutes ces fonctions entre elles. Cette analyse supplémentaire porte sur la plus grande taille de vecteur de points traitée en 0,01 seconde, sur le temps pour de petits nombres d’étiquettes (pour simuler un cas d’usage plus réel) et sur une analyse théorique de la mémoire auxiliaire. Pour cette dernière, trois fonctions ont été ajoutées à monotone.iterations (Hocking, Busing, et al. 2026), un fork du paquet de Busing (2022), ce qui n’était pas prévu au départ.

Le troisième objectif est atteint. Le rapport des résultats est un article rédigé avec le professeur Hocking, qui résume les graphiques en tableaux et se concentre sur l’analyse des fonctions linéaires. Les autres résultats et l’ensemble des graphiques restent disponibles dans le dépôt du projet.

# Revue de littérature

*Cette section fait une revue des documents que vous avez consulté qui traitent du même sujet ou qui ont servi de base à votre sujet. Tous ces documents doivent être cités dans le texte et se retrouver dans la bibliographie.*

*Si pertinent, elle fait aussi une revue des systèmes existants similaires à celui que vous avez conçu. Vous devez justifier l’utilisation ou la non-utilisation de ces systèmes pour concevoir le vôtre.*

Notre projet s’appuie sur deux articles du Journal of Statistical Software, le premier pour sa liste des implémentations de PAVA en R, le second pour sa comparaison détaillée de plusieurs d’entre elles.

## de Leeuw, Hornik et Mair (2009)

de Leeuw, Hornik et Mair (2009) présentent le paquet isotone et sa fonction `gpava()`, une version généralisée de PAVA. Nous avons principalement étudié le tableau 1 de cet article, qui recense les implémentations de PAVA alors disponibles en R : 11 paquets, avec pour chacun le paquet dans lequel elle est disponible, le nom de la fonction, si la fonction est exportée ou interne au paquet, une description rapide et le langage du calcul (R, C ou Fortran).

Ce tableau est le point un des points de départ du nôtre : il nous a donné la première liste de fonctions à évaluer. Par contre, il ne fait que les recenser : aucune fonction n’est mesurée, et la seule remarque sur leur performance qui l’accompagne est que celles écrites en C ou en Fortran devraient être plus rapides sur de grands vecteurs. Leur complexité en temps et en espace restait donc à établir.

## Busing (2022)

Busing (2022) part du constat qu’un algorithme linéaire ne garantit pas une implémentation linéaire, ni une implémentation rapide. Il identifie deux décisions d’implémentation qui déterminent la complexité. La première est la façon de gérer les blocs fusionnés (TODO JUSTIN : expliquer PAVA?) : soit le vecteur résultat est mis à jour à chaque fusion (mises à jour directes), soit les valeurs des blocs sont gardées dans un vecteur séparé et étendues à la fin. La deuxième est la direction et la portée de la vérification des violations : vers l’avant ou vers l’arrière, sur un seul voisin ou sur autant de voisins que nécessaires. Sa fonction `monotone()` fait les vérifications sur plusieurs voisins dans les deux directions, en commençant par l’avant, ce qui évite de refaire des opérations.

L’article caractérise ensuite 15 implémentations selon, entre autres, ces critères (son tableau 2), incluant la mémoire auxiliaire en nombres réels et en entiers que chaque fonction alloue de plus, puis les compare en deux étapes. La première étape sépare les implémentations linéaires des quadratiques à l’aide d’un seul vecteur, croissant puis décroissant, pour quatre tailles allant de 100 à 100 000 : sept implémentations sont quadratiques (dont toutes celles qui font des mises à jour directes) et huit sont linéaires. La deuxième compare les huit linéaires sur cinq types de vecteurs aléatoires, et `monotone()` arrive au premier rang du classement. Pour que la comparaison ne dépende pas du langage, toutes les implémentations ont été traduites en C et sont distribuées dans la fonction `legacy()` du paquet monotone.

Cet article est la base de notre méthodologie : nous reprenons son vecteur croissant puis décroissant comme un de nos six jeux de données, sa séparation entre fonctions linéaires et quadratiques, et les colonnes de son tableau 2 pour décrire les fonctions linéaires que nous ajoutons. Il laisse cependant quatre questions ouvertes, auxquelles notre projet répond :

1.  Les fonctions couvertes. Seulement trois des fonctions recensées en 2009 sont reprises (`stats::isoreg()`, `fdrtool::monoreg()` et `Iso::pava()`). Les autres ne sont pas mesurées, `gpava()` et `SAGx::pava()` sont explicitement écartées car elles se traduisaient mal en C, et les fonctions disponibles depuis 2022 sont nécessairement absentes.

2.  Le code mesurée. Ce sont les traductions en C qui sont chronométrées, pas les fonctions telles qu’un utilisateur les appelle à partir de leur paquet d’origine.

3.  La mémoire. Elle est décrite théoriquement dans le tableau 2, mais seul le temps est mesuré.

4.  Le meilleur et le pire cas. Le classement linéaire ou quadratique repose sur un seul vecteur. L’article mentionne que certaines implémentations sont rapides sur des données déjà en ordre et lentes sur des données en désordre, ou l’Inverse, sans le mesurer.

À notre connaissance, il n’existe pas d’autre comparaison de ces fonctions que celles de ces deux articles. Le seul point de comparaison supplémentaire est la solution que le projet cherche à remplacer : *directlabels* (Hocking 2026) formule le placement d’étiquettes comme un programme quadratique, résolu par la fonction `solve.QP()` du paquet *quadprog* (Turlach et al. 2019), qui implémente la méthode duale de Goldfarb et Idnani (1983). C’est un solveur général, qui n’exploite pas la structure en chaîne des contraintes, d’où son temps et son espace plus élevé que la moyenne. Nous ne l’avons pas retenu comme solution, mais l’avons gardé comme référence : le résultat de chaque fonction évaluée est validé contre le sien.

# Chapitres suivants

*Les sections suivantes contiennent le corps du projet. Celui-ci est divisé en sections qui elles-mêmes sont divisées en sous-sections.*

*Ces sections présentent :*

- *une introduction au sujet traité si cela est nécessaire;*

- *les technologies utilisées avec justification;*

- *la documentation technique (spécifications, architecture, conception);*

- *la documentation pour l’utilisation (compilation, installation, interface, API, utilisation);*

- *les tests effectuées et les résultats obtenus;*

- *Une analyse des résultats si cela est pertinent.*

Important :

- Dire R vs C vs Fortran aura forcément des différences de temps

- Dire mémoire en C pas forcément mesurée en dehors des fonctions analysées dans notre extension du tableau 2 de Busing

### Introduction au sujet

La régression isotone consiste à trouver la suite non décroissante qui s’ajuste le mieux à une suite de valeurs. L’algorithme PAVA (Pool Adjacent Violators Algorithm) la calcule en ajoutant les points un à un, chacun comme un bloc : tant que le dernier bloc a une moyenne plus petite que celle du bloc précédent, les deux sont fusionnés à leur moyenne pondérée. Le placement d’étiquettes s’y ramène par des opérations linéaires triviales. On soustrait des positions cibles l’espace minimal cumulé entre les étiquettes, on applique la régression isotone, on tronque le résultat aux bornes du graphique, puis on rajoute l’espace soustrait. Le choix de la fonction de régression isotone détermine donc l’efficacité du placement au complet.

## Méthodologie

### Technologies utilisées

Le projet est écrit en R (R Core Team 2026), puisque les fonctions à évaluer sont des fonctions de paquets R et que le résultat doit servir à *directlabels* (Hocking 2026) (TODO JUSTIN : ecq on mentionne quelque part que ça va servir pour directlabels quelque part?). Les graphiques sont faits avec *ggplot2* (Wickham 2016) et les données manipulées avec *data.table* (Barrett et al. 2026). Pour les mesures, Busing (2022) utilise le paquet *microbenchmark* (Mersmann 2024), qui chronomètre une expression pour une taille fixée d’avance. Nous avons plutôt utilisé le paquet *atime* (Amoakohene et al. 2026), qui mesure à la fois le temps et la mémoire pour des tailles croissantes jusqu’à une limite de temps, ce qui nous permet de comparer les courbes obtenues à des complexités de référence (dans ce cas ci, $O(N)$, $O(N^2)$ et $O(N^3)$). C’est ce qui rend possible la mesure de l’espace et l’estimation empirique des complexités, deux éléments absents des deux articles. Chaque fonction est mesurée pour des tailles allant de $1$ à $10^7$, par pas de $10^{0,2}$, et n’est plus mesurée aux tailles suivantes lorsqu’elle dépasse 1 seconde.

Trois choix techniques sont à noter:

- Les implémentations décrites par Busing (2022) qui n’existent dans aucun paquet R sont appelées par `monotone::legacy()`, plutôt que de télécharger et compiler leur code d’origine.

- Les deux fonctions Python sont appelées à partir de R avec *reticulate* (Kalinowski et al. 2026), pour passer par le même code de mesure. Leur mémoire est mesurée séparément avec le module *tracemalloc* (Python Software Foundation 2026) de Python.

- Les fonctions sont mesurées telles qu’un utilisateur les appelle, à travers l’interface de leur paquet, et non après traduction dans un langage commun.

### Jeux de données

Chaque fonction est mesurée sur six jeux de données, choisis pour révéler les meilleurs et pires cas.

| Nom | Code R | Rôle |
|:---|:---|:---|
| Montantes-descendantes | `c(1:(n/2), (n/2):1)` | Vecteur de Busing (2022) : force à revenir dans des blocs déjà acceptés |
| Montantes | `1:n` | Déjà en ordre, aucune fusion |
| Descendantes | `n:1` | Tout est une violation, un seul bloc final |
| Falaises | `c(seq_len(n - 1), -n^2)` | Une seule valeur finale force la fusion de tous les blocs d’un coup |
| Étiquettes | `sort(runif(n, 0, 2 * n)) - L` | Données du problème de placement d’étiquettes |
| Normales | `rnorm(n)` | Données aléatoires, pour le cas moyen |

### Architecture du dépôt

Chaque fonction évaluée a son dossier `src/<fonction>/`, qui contient deux scripts: `data.r` qui fait les mesures et les sauvegarde, et `plots.r` qui produit les graphiques. Ces scripts ne font que déclarer la fonction: tout le code de mesure et de graphiques est partagé dans `src/_common/`. Les dossiers qui commencent par un tiret bas regroupent plusieurs fonctions:

- `src/_best` compare entre elles les fonctions linéaires

- `src/_report` prduit les figures et les tableaux nécessaires pour l’article

- `src/_template/` sert de modèle de départ pour ajouter une fonction

- `src/_validation/` vérifie que toutes les fonctions donnent le même résultat

Les résultats sont résumés dans `results/` (complexités, versions des paquets, comparaison avec les deux articles). Nos entrées de temps sont dans `entries/`. Un peu de documentation est disponible dans `docs/`. Nous avons un script de disponible pour la compilation des heures sous `scripts/`.

Tout ce qui a trait à la présentation du projet de fin d’études est disponible sous `presentation`, et nous avons ce rapport disponible sous `latex/pfe/`. Nous avons aussi l’article que nous sommes en train d’écrire qui est disponible sous `latex/article/`.

Les archives du travail fait précédemment (nous avons changé de direction quelques fois) sont regroupées dans le dossier `archive/`.

## Utilisation

Les dépendances sont listées dans le fichier `DESCRIPTION`. La plupart s’installent avec `install.packages()`. Les paquets archivés ou absents de CRAN (*SAGx* (Broberg 2020), *intcox* (Henschel et Mansmann 2013), *UniIsoRegression* (Xu et al. 2017), *TabICL2* (Regouby 2026), *toxstats* (Fisher 2026)) demandent des étapes supplémentaires, décrites dans `docs/INSTALLATION.md`.

À partir de la racine du dépôt:

    make data                         # refait toutes les mesures
    make plots                        # refait tous les graphiques
    Rscript src/monotone/data.r       # refait les mesures d'une seule fonction
    Rscript src/_validation/data.r    # valide les résultats de toutes les fonctions

Pour ajouter une fonction, il suffit de copier `src/_template/`, d’y déclarer une fonction qui prend un vecteur et retourne l’ajustement croissant, puis de l’ajouter à la validation. Les étapes complètes sont dans le `README.md`.

## Résultats et analyse

### Validation

Le résultat de chaque fonction est comparé à celui de `quadprog::solve.QP()` (Turlach et al. 2019) sur le jeu de données de placement d’étiquettes, avec la tolérance par défaut de `all.equal()` (environ $1,5 \times 10^{-8}$). Comme `solve.QP()` est cubique, la comparaison s’arrête cependant vers $N=600$. Toutes les fonctions donnent les mêmes résultats, sauf trois, qui ont des erreurs:

- `sandwich::pava.blocks()` (Zeileis et al. 2020) fait déborder la pile sur le jeu Falaises à partir d’environ $N=2500$. (TODO JUSTIN: définir N?)

- `UniIsoRegression::reg_1d()` compte le premier élément deux fois quand un bloc fusionné atteint le début du vecteur: pour (3, 1) elle retourne (2,33, 2,33) au lieu de (2, 2) (TODO JUSTIN: only call citet once when we first mention something, not every time)

- `monotone::legacy(13)`, la traduction de cette même fonction par Busing, fusionne des valeurs déjà en ordre: pour (1, 3), elle retourne (2, 2) au lieu de (1, 3). (TODO JUSTIN: dire à quoi correspond monotone::legacy(13))

### Complexités empiriques

Le tableau suivant classe les 29 fonctions appelées à partir de R selon leur pire cas.

| Fonction | Pire temps | Pire espace |
|:---|:--:|:--:|
| `quadprog::solve.QP()` | $N^3$ | $N^2$ |
| `cir::oldPAVA()` | $N^2$ | $N^2$ |
| `clue:::pava()` | $N^2$ | $N^2$ |
| `isotone::gpava()` | $N^2$ | $N^2$ |
| `SAGx::pava()` | $N^2$ | $N^2$ |
| `sandwich::pava.blocks()` | $N^2$ | $N^2$ |
| `smacof:::pavasmacof()` | $N^2$ | $N^2$ |
| `spsurvey::isotonic()` (`monotone::legacy(7)`) | $N^2$ | $N^2$ |
| `amalgm()` (`monotone::legacy(3)`) | $N^2$ | $N$ |
| `Iso::pava()` (`monotone::legacy(6)`) | $N^2$ | $N$ |
| `linear_pava()` (`monotone::legacy(10)`) | $N^2$ | $N$ |
| `pav()` (`monotone::legacy(4)`) | $N^2$ | $N$ |
| `smacof:::wmonreg()` (`monotone::legacy(2)`) | $N^2$ | $N$ |
| `stats::isoreg()` (`monotone::legacy(5)`) | $N^2$ | $N$ |
| `density_friendly_pava()` | $N$ | $N$ |
| `directlabels::isoreg_dp()` | $N$ | $N$ |
| `fdrtool::monoreg()` (`monotone::legacy(8)`) | $N$ | $N$ |
| `fitm()` (`monotone::legacy(1)`) | $N$ | $N$ |
| `inplace_pava()` (`monotone::legacy(11)`) | $N$ | $N$ |
| `intcox:::intcox.pavaC()` | $N$ | $N$ |
| `jbkpava()` | $N$ | $N$ |
| `logcondens::isoMean()` | $N$ | $N$ |
| `monotone::monotone()` | $N$ | $N$ |
| `orthoMTL::nnmaxheap_C()` | $N$ | $N$ |
| `pooled_pava()` (`monotone::legacy(9)`) | $N$ | $N$ |
| `sffdr::monoSmooth_pava()` | $N$ | $N$ |
| `TabICL2:::.pava_single()` | $N$ | $N$ |
| `toxstats:::pava()` | $N$ | $N$ |
| `UniIsoRegression::reg_1d()` (`monotone::legacy(13)`) | $N$ | $N$ |

Trois constats ressortent de notre analyse.

Premièrement, le meilleur cas de toutes les fonctions est linéaire en temps et en espace (sauf pour `solve.QP()`, dont le meilleur cas est identique au pire). Mesurer sur un seul jeu de données peut donc faire paraître linéaire une fonction quadratique. De plus, le pire cas n’est pas le même d’une fonction à l’autre: `Iso::pava()` est linéaire sur données montantes et quadratique sur données descendantes, alors que `stats::isoreg()` est l’inverse. Ceci est illustré dans la figure 1.

![Comparaison des performances sur données montantes et descendantes](src/_report/figures/figure-up-down-ref-fr.png)

Figure 1 : Comparaison des performances sur données montantes et descendantes

Deuxièmement, nos résultats concordent avec ceux de Busing (2022): chaque fonction qu’il classe quadratique l’est aussi dans nos mesures, et chaque fonction qu’il classe linéaire l’est également.

Troisièmement, `monotone::monotone()` est loin d’être la seule fonction linéaire. Parmi les quinze, onze sont publiées dans un paquet R, dont deux de la liste de 2009 que Busing n’avait pas mesurées (`intcox` et `logcondens`). L’écart avec la solution actuelle est illustré à la figure 2

![Complexités spatiales et temporelles de trois fonctions sur le jeu de données montantes](src/_report/figures/figure-complexity-worst-ref-fr.png)

Figure 2 : Complexités spatiales et temporelles de trois fonctions sur le jeu de données montantes

Pour le placement d’étiquettes, ces différences comptent peu en temps absolu: toutes les fontions linéaires prennent moins de 50 microsecondes pour 101 étiquettes, contre près d’une milliseconde pour `solve.QP()`.

### Mémoire auxiliaire

Pour les fonctions linéaires, nous avons étendu le tableau 2 de Busing (2022), qui décrit la mémoire auxiliaire et la stratégie de vérification des violations de chaque implémentation, en lisant le code source de `intcoix:::intcox.pavaC()`, `sffdr::monoSmooth_pava()` et `directlabels::isoreg_dp()` et en les implémentant dans notre fork du paquet `monotone`, `monotone.iterations` pour qu’ils aient tous la même interface et soient comparables.

Il en ressort que `monotone::monotone()`, `inplace_pava()` et `isoreg_dp()` sont les plus économes en mémoire auxiliaire: elles n’utilisent qu’un vecteur auxiliaire de $n$ entrées, alors que les autres allouent en allouent plus. Le tableau 1 montre effectivement ces informations:

| Fonction | Année | Langage | Poids | Réels auxiliaires | Entiers auxiliaires | Mises à jour directes | Vérifications avant | Vérifications arrière |
|:---|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|
| `UniIsoRegression::reg_1d()` | 2017 | C++ | Oui | $3n$ | $2n$ | Non | 0 | $k$ |
| `fdrtool::monoreg()` | 2010 | C | Oui | $2n$ | $n$ | Non | 0 | $k$ |
| `pooled_pava()` | 2013 | Python | Oui | $2n$ | $n$ | Non | 0 | $k$ |
| `fitm()` | 1964 | Fortran | Oui | $n$ | $n$ | Non | 1 | $k$ |
| `inplace_pava()` | 2016 | Python | Oui | – | $n$ | Non | 1 | $k$ |
| `monotone::monotone()` | 2019 | C | Oui | – | $n$ | Non | $k$ | $k$ |
| `intcox:::intcox.pavaC()` | 2007 | C | Oui | $2n$ | $n$ | Non | 0 | $k$ |
| `sffdr::monoSmooth_pava()` | 2026 | C++ | Non | $4n$ | $2n$ | Non | 0 | $k$ |
| `directlabels::isoreg_dp()` | 2026 | C++ | Oui | – | $n$ | Non | 0 | $k$ |

Tableau 1 : Détails d’implémentation des fonctions linéaires, selon les colonnes du tableau 2 de Busing (2022). Les fonctions au-dessus du trait central viennent de ce tableau, celles en dessous sont nos ajouts. Pour les vérifications, 0 signifie aucune, 1 le voisin seulement et $k$ autant de voisins que nécessaire. La ligne de `isoreg_dp()` décrit notre version avec poids dans `monotone.iterations`.

Une limite est à noter pour les autres fonctions: la mémoire allouée directement en C n’est pas forcément mesurée par *atime*. En dehors des fonctions du tableau 1, les complexités en espace que nous rapportons pourraient donc contenir des erreurs.

### Résultats détaillés

Le tableau 2 donne la plus grande taille $N$ que chaque fonction linéaire traite en 0,01 seconde, sur chaque jeu de données. Une valeur plus grande est donc meilleure.

| Fonction | Mont.-desc. | Mont. | Desc. | Falaises | Étiq. | Norm. | Global |
|:---|---:|---:|---:|---:|---:|---:|---:|
| `monotone::monotone()` | 1 929 945 | 1 534 842 | 1 952 577 | 1 542 706 | 996 947 | 1 024 057 | 1 392 069 |
| `directlabels::isoreg_dp()` | 1 686 815 | 2 253 015 | 1 259 505 | 2 193 766 | 879 336 | 868 857 | 1 307 752 |
| `inplace_pava()` | 1 474 811 | 1 410 348 | 1 829 000 | 922 221 | 862 008 | 837 268 | 1 106 941 |
| `pooled_pava()` | 1 103 497 | 1 395 036 | 1 002 321 | 906 779 | 844 420 | 742 022 | 967 278 |
| `fitm()` | 1 125 739 | 1 044 331 | 1 288 748 | 942 603 | 636 529 | 668 539 | 889 109 |
| `sffdr::monoSmooth_pava()` | 980 471 | 1 202 880 | 931 630 | 804 683 | 685 888 | 633 504 | 836 717 |
| `UniIsoRegression::reg_1d()` | 777 454 | 782 021 | 752 684 | 733 254 | 630 078 | 632 224 | 713 749 |
| `intcox:::intcox.pavaC()` | 732 237 | 758 318 | 703 510 | 647 388 | 553 534 | 525 241 | 647 289 |
| `fdrtool::monoreg()` | 511 954 | 546 349 | 506 419 | 452 107 | 421 946 | 404 969 | 468 687 |
| `orthoMTL::nnmaxheap_C()` | 57 365 | 60 022 | 68 140 | 52 625 | 50 808 | 54 270 | 56 700 |
| `logcondens::isoMean()` | 21 674 | 29 501 | 27 649 | 20 109 | 23 066 | 19 356 | 23 014 |

Tableau 2 : Plus grand $N$ traité en 0,01 seconde par chaque fonction linéaire, sur chaque jeu de données. Les fonctions sont triées selon le résultat global, calculé sur la moyenne des six jeux de données à chaque $N$. Les temps sont moyennés sur 10 exécutions.

Le tableau 3 donne le temps de chaque fonction sur le jeu de données des étiquettes pour de petites tailles, plus proches du nombre d’étiquettes d’un vrai graphique.

| Fonction                     | $N = 2$ | $N = 11$ | $N = 101$ |
|:-----------------------------|----------:|-----------:|------------:|
| `monotone::monotone()`       |      1,39 |       1,49 |        1,91 |
| `UniIsoRegression::reg_1d()` |      1,77 |       1,78 |        2,33 |
| `pooled_pava()`              |      1,88 |       1,95 |        2,42 |
| `inplace_pava()`             |      1,96 |       1,96 |        2,50 |
| `fitm()`                     |      1,92 |       1,86 |        2,71 |
| `sffdr::monoSmooth_pava()`   |      1,84 |       1,92 |        2,72 |
| `directlabels::isoreg_dp()`  |      2,95 |       3,00 |        3,65 |
| `intcox:::intcox.pavaC()`    |      2,36 |       2,57 |        3,89 |
| `fdrtool::monoreg()`         |     17,99 |      18,27 |       21,44 |
| `orthoMTL::nnmaxheap_C()`    |      4,54 |       6,51 |       23,61 |
| `logcondens::isoMean()`      |      2,56 |       6,84 |       46,73 |
| `quadprog::solve.QP()`       |      9,50 |      11,68 |      884,25 |

Tableau 3 : Temps médian, en microsecondes, de chaque fonction linéaire et de `quadprog::solve.QP()` sur le jeu de données des étiquettes, moyenné sur 10 exécutions. Les fonctions sont triées selon le temps à $N = 101$.

Il faut noter que ces fonctions ne sont pas toutes écrites dans le même langage (R, C, C++ ou Fortran). Comme nous les mesurons telles que publiées, sans les traduire dans un langage commun, une partie des différences de temps entre elles vient forcément du langage et non de l’algorithme.

### Recommandation

Face à toutes ces considérations, nous avons recommandé d’utiliser `monotone::monotone()` pour le placement d’étiquettes: elle est linéaire sur tous les jeux de données, la plus rapide autant pour les grandes que pour les petites tailles de vecteurs, et parmi celles qui utilisent le moins de mémoire auxiliaire.

# Conclusion

*La conclusion effectue un retour sur ce travail. Expliquez les problèmes rencontrés lors de la réalisation de votre projet. Il est souhaitable de mentionner les perspectives de développements futurs.*

Ce projet cherchait la fonction de régression isotone la plus efficace pour le placement d’étiquettes. Nous avons mesuré 31 fonctions en temps et en espace sur six jeux de données, validé leurs résultats contre ceux de la programmation quadratique, puis comparé en détail les fonctions linéaires entre elles. Il en ressort que `monotone::monotone()` est le meilleur choix : elle est linéaire sur toutes les données, la plus rapide pour les grandes comme pour les petites tailles, et parmi les plus économes en mémoire auxiliaire. Le projet a aussi montré qu’elle n’est pas la seule fonction linéaire, et que trois des fonctions évaluées retournent de mauvais résultats sur certaines données.

Quelques problèmes ont été rencontrés en cours de route :

- Le nombre de fonctions à évaluer a presque doublé par rapport à l’estimation initiale (31 au lieu de 16), ce qui a pris beaucoup plus de temps que prévu et a forcé à réorienter le deuxième objectif.

- Plusieurs paquets sont archivés ou absents de CRAN, et leur installation a demandé des étapes manuelles qu’il a fallu documenter.

- Une des implémentations décrites par Busing (2022), celle de Van Waning (1976), est restée introuvable, même après avoir écrit à l’auteur.

- Le projet a changé de direction quelques fois avant d’arriver à la comparaison présentée ici.

- Quelques fonctions retournent des erreurs sur certains types de données : `sandwich::pava.blocks()` fait déborder la pile sur le jeu Falaises, et `UniIsoRegression::reg_1d()` ainsi que sa traduction `monotone::legacy(13)` donnent un mauvais résultat dans certains cas. Il a fallu les repérer, en trouver la cause et les documenter.

Trois limites restent à lever dans de futurs travaux. La linéarité de `monotone::monotone()` est établie empiriquement, et une preuve formelle reste à faire. La mémoire allouée directement en C n’est pas forcément mesurée, donc les complexités en espace gagneraient à être vérifiées par une lecture du code source de toutes les fonctions, comme nous l’avons fait pour celles du tableau 1. Enfin, les fonctions sont mesurées dans leur langage d’origine : les traduire dans un langage commun, comme nous avons commencé à le faire dans `monotone.iterations`, permettrait de séparer l’effet de l’algorithme de celui du langage. Du travail reste aussi à faire dans `monotone.iterations` : le paquet compte le nombre d’itérations que fait chaque implémentation, et il resterait à établir le nombre minimal théorique d’itérations sur un jeu de données précis, pour voir à quel point chaque fonction s’en approche. La suite la plus directe du projet est de terminer l’article rédigé avec le professeur Hocking et d’utiliser `monotone::monotone()` pour le placement d’étiquettes dans *directlabels* et *animint2*.

# Annexes

*Ces sections sont optionnelles. On met ici tout ce qui est trop lourd pour être intégré dans le texte. On peut y mettre par exemple, des bouts de code ou d’algorithme qui sont trop long pour le texte. On peut y mettre le mandat original ainsi que les documents produits en cours de projets.*

# Références

*Incluez la bibliographie ici et toutes les références que vous utilisez dans votre rapport.*

Amoakohene, Doris, Anirban Chetia, Igor Steinmacher, et Toby Dylan Hocking. 2026. « Asymptotic benchmarking using the atime package ». *R Journal* 18 (1): 169‑87. <https://doi.org/10.32614/RJ-2026-013>.

Barrett, Tyson, Matt Dowle, Arun Srinivasan, et al. 2026. *data.table: Extension of ‘data.frame‘*. <https://doi.org/10.32614/CRAN.package.data.table>.

Broberg, Per. 2020. *SAGx: Statistical Analysis of the GeneChip*. <https://doi.org/10.18129/B9.bioc.SAGx>.

Busing, Frank M. T. A. 2022. « Monotone Regression: A Simple and Fast O(n) PAVA Implementation ». *Journal of Statistical Software, Code Snippets* 102 (1): 1‑25. <https://doi.org/10.18637/jss.v102.c01>.

de Leeuw, Jan, Kurt Hornik, et Patrick Mair. 2009. « Isotone Optimization in R: Pool-Adjacent-Violators Algorithm (PAVA) and Active Set Methods ». *Journal of Statistical Software* 32 (5): 1‑24. <https://doi.org/10.18637/jss.v032.i05>.

Fisher, Rebecca. 2026. *toxstats: Standard Endpoint Statistics for Toxicity Test Data*. <https://github.com/open-AIMS/toxstats>.

Goldfarb, Donald, et Ashok Idnani. 1983. « A numerically stable dual method for solving strictly convex quadratic programs ». *Mathematical Programming* 27 (1): 1‑33. <https://doi.org/10.1007/BF02591962>.

Henschel, Volkmar, et Ulrich Mansmann. 2013. *intcox: Iterated Convex Minorant Algorithm for interval censored event data*. <https://doi.org/10.32614/CRAN.package.intcox>.

Hocking, Toby Dylan. 2026. *directlabels: Direct Labels for Multicolor Plots*. <https://doi.org/10.32614/CRAN.package.directlabels>.

Hocking, Toby, Frank Busing, et Juan Claramunt Gonzalez. 2026. *monotone.iterations: Iterations Analysis for Monotone Regression*. <https://github.com/tdhock/monotone.iterations>.

Hocking, Toby, Hadley Wickham, Winston Chang, et al. 2026. *animint2: Animated Interactive Grammar of Graphics*. <https://animint.github.io/animint2>.

Kalinowski, Tomasz, Kevin Ushey, JJ Allaire, et Yuan Tang. 2026. *reticulate: Interface to ’Python’*. <https://doi.org/10.32614/CRAN.package.reticulate>.

Mersmann, Olaf. 2024. *microbenchmark: Accurate Timing Functions*. <https://doi.org/10.32614/CRAN.package.microbenchmark>.

Pedregosa, Fabian, Gaël Varoquaux, Alexandre Gramfort, et al. 2011. « Scikit-learn: Machine Learning in Python ». *Journal of Machine Learning Research* 12: 2825‑30.

Python Software Foundation. 2026. *tracemalloc: Trace memory allocations*. <https://docs.python.org/3/library/tracemalloc.html>.

R Core Team. 2026. *R: A Language and Environment for Statistical Computing*. R Foundation for Statistical Computing. <https://doi.org/10.32614/R.manuals>.

Regouby, Christophe. 2026. *TabICL2: A TabICL2 tabular foundation model*. <https://github.com/cregouby/TabICL2>.

Turlach, Berwin A., Andreas Weingessel, et Cleve Moler. 2019. *quadprog: Functions to Solve Quadratic Programming Problems*. <https://doi.org/10.32614/CRAN.package.quadprog>.

Wickham, Hadley. 2016. *ggplot2: Elegant Graphics for Data Analysis*. Springer-Verlag New York. <https://ggplot2.tidyverse.org>.

Xu, Zhipeng, Chenkai Sun, Aman Karunakaran, et Quentin Stout. 2017. *UniIsoRegression: Unimodal and Isotonic L1, L2 and Linf Regression*. <https://doi.org/10.32614/CRAN.package.UniIsoRegression>.

Zeileis, Achim, Susanne Köll, et Nathaniel Graham. 2020. « Various Versatile Variances: An Object-Oriented Implementation of Clustered Covariances in R ». *Journal of Statistical Software* 95 (1): 1‑36. <https://doi.org/10.18637/jss.v095.i01>.
