---
marp: true
theme: default
paginate: true
class: gaia
style: |
  section img:only-child {
    display: block;
    margin: 0 auto;
  }
  section[data-marpit-advanced-background-split] figure {
    background-size: contain;
    margin-right: 40px;
  }
---

# Dynamic Crossword Difficulty via Reactive Puzzle Construction

Colan F. Biemer, Seth Cooper

Khoury College of Computer Sciences, Northeastern University

PCG Workshop '26

---

## Crossword Puzzles

![w:520](images/2026-crossword/static-crossword.png)

---

## Crossword Benefits

- Static: they don't change
- They are fun to solve (for some people)
- They are an interesting test bed for research
- Crosswords can be used to promote learning (Gaikwad and Tankhiwale 2012, Orawiwatnakul 2013)

---

## The Problem

- If clues are too confusing (i.e. the solver cannot figure out the answer), then the player may enter a state of unresolved confusion, which is linked with worse learning outcomes (D’Mello and Graesser 2014)

---

## What if a puzzle adapted while a player solved it?

---

## A Caveat

Part of a crossword's appeal is the challenge, where players get a feeling of reward after spending ten minutes to an hour on a puzzle.

---

## What We Did

- A playable, open-source implementation of a Crossword Game
- A real-time adaptive puzzle generator for crosswords, using **word surprisal** as a heuristic for difficulty
- Evaluated agents across three puzzle construction methods:
  - Static puzzle Construction
  - Reactive Puzzle Construction
  - Reactive + Hints Puzzle Construction

---

## Similar Work

- Sudoku: Bayesian optimization builds a _whole_ puzzle targeting a solve time _t_ (González-Duque et al. 2021)
- Q-learning tunes difficulty across a _sequence_ of puzzles (Spatharioti et al. 2021)

---

## Similar Work: _Absurdle_

![w:300](images/2026-crossword/absurdle.png)

Rather than pick a word at the start of the game, it keeps a list of possible words, and chooses responses that prolong the game for as long as possible.

---

## Building Crossword During Play

![w:400](images/2026-crossword/crossword1.png) ![w:400](images/2026-crossword/crossword2.png)

---

## Dataset

- Clue-Instruct (Zugarini et al. 2024)
- 43,475 word/clue pairs

---

## How can we assess the difficulty of word/clue pairs?

---

## Difficulty → Surprisal

- Surprisal is the negative log likelihood of an event
- "[Surprisal] reliably predicts human cognitive effort, correlating strongly with eye-tracking and self-paced reading measures" (Iaquinta et al. 2025)

---

## Surprisal for Words

- For the probability of a word, we used unigram probabilities from `ngrams.dev` (Trenkmann 2024), a REST API over Google Books N-Grams (Michel et al. 2011)
  - `surprisal(word) ⬅ -log(unigram_probability(word))`
- _Clue-Instruct_ surprisal range: 1.32-26.74 (mean 16.36)

---

## Problem: Clue not Included in Calculation

Clue: "First season premiered on February 20, 2022"
Answer: ? (should be easy)

---

# How can can we construct a crossword puzzle?

---

## Word/Clue Selection

- Track an index into the dataset, $D_i$
- Dataset was sorted from lowest to highest surprisal
  - low index, $D_i$, means low difficulty
  - high index, $D_i$, means high difficulty
- Select the word at $D_i$ with a 20% chance to skip for placement

---

## Placement into Puzzle

- Place word/clue pair on the grid at the position with the most valid intersections (no attempt at symmetry)
- On success or failure, increment $D_i$

---

## Puzzle Construction

20 Word/Clue Pairs per Puzzle

---

## Puzzle Construction: _Static_

- **Static**: Place 20 word/clue pairs incrementally before the player played

---

## Puzzle Construction: _Reactive_

- **Static**: Place 20 word/clue pairs incrementally
- **Reactive**: start with two words, and add one each time the player solves one
  - Like the example from before

---

## Reacting to a Stuck Player

**Reactive** watches for inactivity:

- No word correctly filled in for 60 seconds, reduce $D_i$ by 10% (easier next word)
- Triggers at most once per inactive period, resets when the player solves a word

---

## Puzzle Construction: _Reactive+Hints_

- **Static**: Place 20 word/clue pairs incrementally
- **Reactive**: start with two words, and add one each time the player solves one
- **Reactive+Hints**: Reactive plus hints when the player is stuck

---

## How do Hints Work?

- Hints place easy word/clue pairs in unsolved locations
- Player can use them with a button that appears after 30 seconds of not solving a word
- Player must solve a non-hint word before the next hint unlocks

---

## Theory Behind Hints

$$s_{\text{eff}} = s\left(1 - \frac{f}{l}\right)$$

- $s$ original surprisal, $f$ filled cross-letters, and $l$ word length,
- They make words they touch easier by partially filling them in

---

# Evaluation

---

## Player Personas

| Persona      | Solve Threshold | Struggle Threshold |
| ------------ | --------------- | ------------------ |
| Beginner     | 5.0             | 8.0                |
| Intermediate | 8.0             | 12.0               |
| Expert       | 12.0            | 20.0               |

Below solve threshold: word **solved** fast (1–10s). Between thresholds: persona **struggles**, still succeeds (30–60s). Above struggle threshold: word too **hard**, persona fails, in theory turns to web for answer (120–300s).

<!-----

## Example

![w:520](images/2026-crossword/dynamic-crossword.png)-->

---

## Puzzle Difficulty: Starting Surprisal

| Very Easy | Easy | Medium | Hard  | Very Hard |
| --------- | ---- | ------ | ----- | --------- |
| 1.32      | 6.40 | 11.49  | 16.57 | 21.66     |

Each persona played puzzles at these difficulty levels 1000 times each.

---

- Lower surprisal for Reactive than Static
- Lower surprisal for Reactive+Hints than Reactive

![bg right:40% fit](images/2026-crossword/table.png)

<!--![bg right:30% fit](images/2026-crossword/from.jpg)-->

---

# Average Puzzle Time (seconds)

![w:550](images/2026-crossword/time.png)

---

## Result: Hints Used

![w:550](images/2026-crossword/hints.png)

---

## Limitations & Future Work

- A stall drops $D_i$ by 10%, but nothing ever raises it besides incrementing $D_i$
  - Reactive construction increase $D_i$ similarly to $D_i$ is reduced.
- Surprisal is word-level, but it should be connected to the clue (Hale 2001, Iaquinta et al. 2025)

---

## Limitations & Future Work (Continued)

- Test with real players
  - Before, though, we need to use a higher quality dataset
- Could be applied to logic grid puzzles that reveal or confuse clues (Shyne et al. 2024), Sokoban with fog of war, etc.

---

## Conclusion

- A crossword can be built _as_ it is solved, and can react to the solver
- Reactive construction cut solve time against static; embedded hints cut it further
- Personas spent the most time on static puzzles, the least on Reactive with Hints
- Source Code: [github.com/bi3mer/crossword](https://github.com/bi3mer/crossword)
- Demo: [bi3mer.github.io/crossword/](https://bi3mer.github.io/crossword/)

---

## Most Importantly

---

Clue: "First season premiered on February 20, 2022"
Answer: ???

---

Clue: "First season premiered on February 20, 2022"
Answer: From

![bg right:30% fit](images/2026-crossword/from.jpg)

---

## Questions?

Thank you!

- Colan F. Biemer - bi3mer93@gmail.com
- Seth Cooper - se.cooper@northeastern.edu

![bg right:30% fit](images/2026-crossword/qrcode.svg)

---

<style scoped>
section { font-size: 19px; }
section ul { list-style: none; padding-left: 0; }
section li { text-indent: -1.6em; padding-left: 1.6em; margin-bottom: 0.35em; }
</style>

## References (1 of 3)

- [1] Adi Botea. 2007. Crossword grid composition with a hierarchical csp encoding. In Proceeding of the 6th CP Workshop on Constraint Modelling and Reformulation, ModRef-07.
- [2] Adi Botea and Vadim Bulitko. 2025. Generating High-Score Crosswords Puzzles With Bi-Objective, Stochastic and Systematic Search. ICGA Journal 47, 1 (2025), 2–25.
- [3] Mihaly Csikszentmihalyi. 1991. Flow: The Psychology of Optimal Experience. Harper Perennial, New York, NY.
- [4] Sidney D’Mello and Art Graesser. 2014. Confusion and its dynamics during device comprehension with breakdown scenarios. Acta psychologica 151 (2014), 106–116.
- [5] Nitin Gaikwad and Suresh Tankhiwale. 2012. Crossword puzzles: self-learning tool in pharmacology. Perspectives on medical education 1, 5 (2012), 237–248.
- [6] Matthew L Ginsberg, Michael Frank, Michael P Halpin, and Mark C Torrance. 1990. Search Lessons Learned from Crossword Puzzles. In AAAI, Vol. 90. 210–215.
- [7] Miguel González-Duque, Rasmus Berg Palm, and Sebastian Risi. 2021. Fast game content adaptation through Bayesian-based player modelling. In 2021 IEEE Conference on Games (CoG). IEEE, 01–08.
- [8] John Hale. 2001. A probabilistic Earley parser as a psycholinguistic model. In Second meeting of the North American chapter of the Association for Computational Linguistics.

---

<style scoped>
section { font-size: 19px; }
section ul { list-style: none; padding-left: 0; }
section li { text-indent: -1.6em; padding-left: 1.6em; margin-bottom: 0.35em; }
</style>

## References (2 of 3)

- [9] Sam Hughes. 2022. Absurdle. https://qntm.org/absurdle. Online game.
- [10] Robin Hunicke. 2005. The case for dynamic difficulty adjustment in games. In Proceedings of the 2005 ACM SIGCHI International Conference on Advances in Computer Entertainment Technology. 429–433.
- [11] Tommaso Iaquinta, Asya Zanollo, Achille Fusco, Kamyar Zeinalipour, and Cristiano Chesi. 2025. Surprisal and Crossword Clues difficulty: Evaluating Linguistic Processing between LLMs and Humans. In Proceedings of the Eleventh Italian Conference on Computational Linguistics (CLiC-it 2025). 512–525.
- [12] Philip Edward Jaeger. 2000. Cedar Grove. Arcadia Publishing, Charleston, SC.
- [13] Jean-Baptiste Michel, Yuan Kui Shen, Aviva Presser Aiden, Adrian Veres, Matthew K. Gray, Joseph P. Pickett, Dale Hoiberg, Dan Clancy, Peter Norvig, Jon Orwant, Steven Pinker, Martin A. Nowak, and Erez Lieberman Aiden. 2011. Quantitative Analysis of Culture Using Millions of Digitized Books. Science 331, 6014 (2011), 176–182.
- [14] Wiwat Orawiwatnakul. 2013. Crossword puzzles as a learning tool for vocabulary development. Electronic Journal of Research in Education Psychology 11, 30 (2013), 413–428.
- [15] Leonardo Rigutini, Michelangelo Diligenti, Marco Maggini, and Marco Gori. 2012. Automatic generation of crossword puzzles. International Journal on Artificial Intelligence Tools 21, 03 (2012), 1250014.
- [16] Fiona Shyne, Kaylah Facey, and Seth Cooper. 2024. Procedurally puzzling: on algorithmic difficulty and player experience in QD-generated logic grid puzzles. In Proceedings of the AAAI Conference on Artificial Intelligence and Interactive Digital Entertainment, Vol. 20. 127–137.

---

<style scoped>
section { font-size: 19px; }
section ul { list-style: none; padding-left: 0; }
section li { text-indent: -1.6em; padding-left: 1.6em; margin-bottom: 0.35em; }
</style>

## References (3 of 3)

- [17] Sofia Eleni Spatharioti, Sara Wylie, and Seth Cooper. 2021. Exploring Q-Learning for Adaptive Difficulty in a Tile-based Image Labeling Game. In 2021 IEEE Conference on Games (CoG). 1–8. doi:10.1109/CoG52621.2021.9619125
- [18] Martin Trenkmann. 2024. ngrams.dev: REST API for Google Books Ngram Data. https://ngrams.dev Accessed: 2026-04-12.
- [19] Eric Wallace, Nicholas Tomlin, Albert Xu, Kevin Yang, Eshaan Pathak, Matthew Ginsberg, and Dan Klein. 2022. Automated crossword solving. In Proceedings of the 60th Annual Meeting of the Association for Computational Linguistics (Volume 1: Long Papers). 3073–3085.
- [20] Josh Wardle. 2021. Wordle. https://www.nytimes.com/games/wordle/index.html. Online game.
- [21] Arthur Wynne. 1913. Word-Cross Puzzle. New York World (21 Dec. 1913). First known published crossword puzzle.
- [22] Wayne Xin Zhao, Kun Zhou, Junyi Li, Tianyi Tang, Xiaolei Wang, Yupeng Hou, Yingqian Min, Beichen Zhang, Junjie Zhang, Zican Dong, et al. 2023. A survey of large language models. arXiv preprint arXiv:2303.18223 1, 2 (2023), 1–124.
- [23] Andrea Zugarini, Kamyar Zeinalipour, Surya Sai Kadali, Marco Maggini, Marco Gori, and Leonardo Rigutini. 2024. Clue-Instruct: Text-Based Clue Generation for Educational Crossword Puzzles. In Proceedings of the 2024 Joint International Conference on Computational Linguistics, Language Resources and Evaluation (LREC-COLING 2024). 3347–3356.
