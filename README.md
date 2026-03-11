# Cyclic Cellular Automata

An R experiment to create images based on Cyclic Cellular Automata. Examples:

<img src="https://fronkonstin.com/wp-content/uploads/2020/12/cyclic000001_5_29_5_M_563.png" width=40%></img>
<img src="https://fronkonstin.com/wp-content/uploads/2020/12/cyclic000095_4_4_6_Nr_1222.png" width=40%></img>
<img src="https://fronkonstin.com/wp-content/uploads/2020/12/cyclic000066_2_4_7_TM_1226.png" width=40%></img>
<img src="https://fronkonstin.com/wp-content/uploads/2020/12/cyclic000037_3_3_5_S2_785.png" width=40%></img>

## Getting Started

### Prerequisites

You will need to install the following packages (if you don't have them already):

```
install.packages("tidyverse")
install.packages("Rcpp")
install.packages("reshape2")
install.packages("colourlovers")
install.packages("cowplot")
```

---

## Generative Dot Art Tool (`app.R`)

An interactive Shiny app for creating radial dot artwork — inspired by
halftone tunnel and Fibonacci spiral aesthetics.

### Patterns

| Pattern | Description |
|---|---|
| **Fibonacci Spiral** | Dots placed at `r = √n`, `θ = n × golden_angle` — the sunflower seed arrangement. Produces organic, quasi-random concentric rings. |
| **Radial Halftone** | Dots on concentric circles with dot size growing toward the edge, creating a tunnel / vortex perspective effect. |

### Parameters

**Common**
- **Dot colour** — preset palette or custom hex
- **Background brightness** — 0 (black) → 1 (white)
- **Dot opacity** — overall transparency
- **Random seed** — fix for reproducible output; change for variation

**Fibonacci Spiral**
- `Number of points` — more points = denser fill
- `Base dot size` — minimum dot radius
- `Size growth toward edge` — how much dots enlarge away from center
- `Angle factor` — multiply the golden angle (values ≠ 1 break the spiral)
- `Center void radius` — clear circle at origin
- `Jitter` — adds random displacement to each dot

**Radial Halftone**
- `Number of rings` — concentric ring count
- `Base dots per ring` — ring *i* gets `base × i` dots
- `Min / Max dot size` — dot size range across rings
- `Size power` — exponent controlling size growth rate (higher = more perspective)
- `Ring angle offset` — rotates each ring relative to its neighbours
- `Jitter` — random radial/angular displacement

### Running

```r
install.packages(c("shiny", "ggplot2"))
shiny::runApp("app.R")
```

### Saving output

Click **Save PNG (3000 px)** to export a high-resolution 10 × 10 in @ 300 dpi PNG.

---

## More info

+ A complete explanation of the experiment can be found [at fronkonstin](https://fronkonstin.com/)

## Author

* **Antonio Sánchez Chinchón** - [@aschinchon](https://twitter.com/aschinchon)

