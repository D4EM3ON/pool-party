# Introduction
*L'introduction présente d’abord clairement le thème du projet et fait une mise en contexte. En particulier, elle énonce la pertinence du sujet en rapport avec votre formation et situe ce projet par rapport à ce qui existe (si pertinent).
Puis, les objectifs généraux et spécifiques du projet fixés au début du projet sont exprimés clairement. Parler de l'atteinte ou non des objectifs. En plus des objectifs, parler des livrables qui avaient été fixés au début du projet. S’il y a des écarts entre vos livrables et ceux attendus, expliquez les écarts.*

Dans un graphique statistique où plusieurs courbes sont tracées, la façon la plus lisible d’identifier chacune est d’écrire son nom au bout de la courbe. Sans traitement, ces étiquettes se retrouvent souvent les unes sur les autres. Il faut donc les déplacer pour qu’elles ne se chevauchent plus et restent dans la zone du graphique, tout en les gardant le plus près possible de leur courbe. Les paquets R directlabels et animint2, maintenus par le professeur Toby Dylan Hocking, calculent ces positions par programmation quadratique, cubique en temps et quadratique en espace selon le nombre d’étiquettes. Cependant, ce problème se ramène à une régression isotone : trouver la suite non décroissante qui s’ajuste le mieux à une suite de valeurs. Elle se résout en temps linéaire avec l’algorithme PAVA (Pool Adjacent Violators Algorithm), qui parcourt les données et fusionne à leur moyenne les blocs voisins qui sont dans le mauvais ordre.

Cet algorithme est assez simple pour que des dizaines de paquets en aient leur propre implémentation, et elles ne se valent pas toutes : leur complexité spatiale et temporelle va de linéaire à cubique, et une même fonction peut être linéaire sur des données et quadratiques sur d’autres. Deux travaux servent de point de départ. de Leeuw, Hornik et Mair (2009) [1] dressent la liste des implémentations de PAVA alors disponibles en R, mais sans les comparer : leur article ne mesure ni leur complexité spatiale ni temporelle. Busing (2022) [2] propose une implémentation linéaire et la compare en détail à d’autres, mais sa comparaison laisse de côté plusieurs fonctions de la liste de 2009 et, forcément, celles parues depuis. Notre projet se dédie donc à répondre à la question : quelle fonction en R, disponible sur CRAN [3], est la plus rapide et prend le moins de mémoire?

Le sujet est directement lié à ma formation en informatique. Il mobilise l’analyse d’algorithmes (complexité en temps et en espace, meilleur et pire cas), la lecture de code dans plusieurs langages (R, C, C++, Python) et la mesure empirique reproductible de performances.

L’objectif général était d’identifier l’implémentation de la régression isotone la plus efficace pour le positionnement d’étiquettes. Trois objectifs spécifiques, qui correspondent aux trois livrables du plan de projet, en découlaient :

1.	Remplir un tableau des implémentations existantes

Documenter le langage, les années de maintenance, s’ils supportent les poids et les bornes, la complexité en temps et en espace, ainsi que la documentation de cette complexité.

2.	Évaluer l’algorithme linéaire de Busing (2022) [2]

Montrer qu’il est linéaire et pourquoi, puis l’étendre pour supporter les poids et les bornes.

3.	Rédiger un rapport

Présenter les résultats du tableau et les graphiques de l’analyse empirique.

Le premier objectif est dépassé. Le tableau couvre 31 fonctions (29 en R, 2 en Python), versus le 16 estimé initialement, qui a ainsi pris beaucoup plus de temps que prévu. Toutes les fonctions ont été mesurées en temps et en espace sur six jeux de données choisis pour révéler leur meilleur et leur pire cas. Leurs résultats ont aussi été validés contre ceux de la programmation quadratique (qui était l’algorithme de base qui était utilisé dans notre problème de placement d’étiquettes), ce qui a validé la plupart des fonctions et aussi montré quelques-unes qui renvoyaient un mauvais résultat.

Le deuxième objectif est atteint en partie. La linéarité de monotone::monotone, la fonction de Busing (2022) [2], est établie empiriquement plutôt que par une preuve formelle. L’extension aux poids et aux bornes s’est avérée inutile : la fonction accepte déjà les poids, et les bornes s’obtiennent en tronquant la solution, sans modifier l’algorithme (voir l’implémentation des bornes dans la régression isotone de scikit-learn). Par contre, le tableau a montré que monotone::monotone n’est pas la seule fonction linéaire : parmi les fonctions publiées dans des paquets sur R, 11 sont linéaires en temps et en espace sur toutes les données. L’effort prévu pour l’extension a donc été réorienté vers la comparaison de toutes ces fonctions entre elles. Cette analyse supplémentaire porte sur la plus grande taille de vecteur de points traitée en 0,01 seconde, sur le temps pour de petits nombres d’étiquettes (pour simuler un cas d’usage plus réel) et sur une analyse théorique de la mémoire auxiliaire. Pour cette dernière, trois fonctions ont été ajoutées à monotone.iterations, un fork du paquet de Busing (2022) [2], ce qui n’était pas prévu au départ.

Le troisième objectif est atteint. Le rapport des résultats est un article rédigé avec le professeur Hocking, qui résume les graphiques en tableaux et se concentre sur l’analyse des fonctions linéaires. Les autres résultats et l’ensemble des graphiques restent disponibles dans le dépôt du projet.
