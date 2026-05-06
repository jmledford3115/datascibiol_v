# Suggestions for `7_4_spatial.Rmd`

This note reviews the current tutorial at [7_4_spatial.Rmd](/Users/switters/Desktop/datascibiol_v/week7/7_4_spatial.Rmd) and suggests improvements for a lesson whose goal is to teach the basics of spatial data.

## Main findings

1. The tutorial currently depends on external tile downloads and does not knit in an offline or restricted environment. When I tested it, rendering stopped at `get_stadiamap()` because the host `tiles.stadiamaps.com` could not be resolved.

2. The tutorial introduces spatial plotting, but it does not yet teach one of the most important modern spatial concepts in R: converting tabular coordinates into a spatial object class such as `sf`.

3. The lesson is mostly about plotting points on a basemap, but “working with spatial data” usually benefits from at least a brief introduction to:
   - vector classes: points, lines, polygons
   - coordinate reference systems (CRS)
   - spatial objects rather than plain `latitude`/`longitude` columns

## Accuracy and improvement notes

- [Lines 22-28](/Users/switters/Desktop/datascibiol_v/week7/7_4_spatial.Rmd:22): the document includes a live API key directly in the file. That is risky for teaching materials and makes the lesson harder to share or publish.

- [Lines 23-25](/Users/switters/Desktop/datascibiol_v/week7/7_4_spatial.Rmd:23): the wording says “Stamen maps” are being used and calls them proprietary. More precisely, `ggmap::get_stadiamap()` is retrieving tiles through Stadia Maps, which is an external tile service. Even if students can register for free, this still creates an external dependency.

- [Lines 33-37](/Users/switters/Desktop/datascibiol_v/week7/7_4_spatial.Rmd:33): `filter(latitude <= 42)` fixes a bad coordinate, but the tutorial does not explain which record is incorrect or why this threshold was chosen. That can make the cleaning step feel arbitrary.

- [Lines 48-83](/Users/switters/Desktop/datascibiol_v/week7/7_4_spatial.Rmd:48): this section teaches basemap retrieval and point overlay, but it skips spatial object creation. For a spatial basics lesson, I would strongly suggest adding:
  - `st_as_sf(..., coords = c("longitude", "latitude"), crs = 4326)`
  - `st_bbox()` for bounding boxes
  - `st_crs()` to show the CRS

- [Lines 98-104](/Users/switters/Desktop/datascibiol_v/week7/7_4_spatial.Rmd:98): the leaflet bounds are hard-coded even though the tutorial already computed the min/max values above. It would be cleaner to calculate these programmatically once and reuse them.

- [Lines 138-170](/Users/switters/Desktop/datascibiol_v/week7/7_4_spatial.Rmd:138): there are a few small issues in the practice section:
  - the Dartmouth link is malformed
  - `Ursos arctos` should be `Ursus arctos`
  - `stamen_terrain` is a map style, not a projection

## Recommended improvements

If you want to keep the current structure, I would recommend:

1. Add a short `sf` section before `ggmap`:
   - convert the spider table to an `sf` point object
   - show `class(spiders_sf)` and `st_crs(spiders_sf)`
   - explain that the coordinates are now spatial data, not just numeric columns

2. Replace hard-coded bounds with computed values:
   - `st_bbox(spiders_sf)` for `sf`
   - or `summarize()` once, then assign the results programmatically

3. Explain the cleaning step:
   - either identify the problematic record explicitly
   - or add a note saying this is a quick filtering step for one outlier coordinate

4. Decide whether the lesson’s main goal is:
   - plotting coordinates on a basemap, or
   - introducing modern spatial workflows in R

If the goal is spatial basics, I would lean more heavily toward `sf`.

## Non-proprietary alternatives

If you want to avoid proprietary or externally gated map services, `sf` is the better long-term direction.

### Option 1: `sf` + `ggplot2` only

This is the cleanest option for teaching spatial basics without an API key.

```r
library(sf)
library(maps)
library(ggplot2)

spiders_sf <- spiders %>%
  st_as_sf(coords = c("longitude", "latitude"), crs = 4326, remove = FALSE)

us_states <- st_as_sf(map("state", plot = FALSE, fill = TRUE))
california <- dplyr::filter(us_states, ID == "california")

ggplot() +
  geom_sf(data = california, fill = "grey95", color = "grey40") +
  geom_sf(data = spiders_sf, size = 1, alpha = 0.7) +
  labs(title = "California Usofila Records")
```

Why this is good:
- no key required
- no tile download required
- introduces students to `sf` directly

### Option 2: `sf` + `leaflet`

This is a strong replacement for the interactive section and can still use open tiles.

```r
leaflet(spiders_sf) %>%
  addTiles() %>%
  addCircleMarkers(radius = 2, stroke = FALSE, fillOpacity = 0.7)
```

Why this is good:
- interactive
- simple syntax
- avoids proprietary registration

### Option 3: `sf` + `ggmap`

This can work if you still want a tile background, but I would treat it as an optional extension rather than the core lesson.

```r
spiders_sf <- spiders %>%
  st_as_sf(coords = c("longitude", "latitude"), crs = 4326, remove = FALSE)

ggmap(map1) +
  geom_sf(data = spiders_sf, inherit.aes = FALSE, color = "black", size = 0.75)
```

This keeps the modern `sf` workflow while still using `ggmap` for the basemap. If you go this route, I would still teach `sf` first and `ggmap` second.

## Recommendation

If your goal is to teach the basics of working with spatial data, my recommendation is:

- teach `sf` as the main spatial data structure
- use `leaflet` with `addTiles()` for interactive examples
- use `ggplot2` + `geom_sf()` for static examples
- treat `ggmap` as optional, because it adds an external dependency and is more about basemap tiles than about spatial data itself

## Related file

I also created a modern replacement lesson for the old `rgdal`-style file:

- [7_4_spatial_vector_raster_lesson.Rmd](/Users/switters/Desktop/datascibiol_v/week7/7_4_spatial_vector_raster_lesson.Rmd)

That lesson uses `sf` and `terra`, includes both vector and raster examples, and avoids `rgdal`.
