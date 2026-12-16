---
title: "LandWeb_preamble Manual"
subtitle: "v.1.0.24"
date: "Last updated: 2026-12-16"
output:
  bookdown::html_document2:
    toc: true
    toc_float: true
    theme: sandstone
    number_sections: false
    df_print: paged
    keep_md: yes
editor_options:
  chunk_output_type: console
  bibliography: citations/references_LandWeb_preamble.bib
citation-style: citations/ecology-letters.csl
link-citations: true
always_allow_html: true
---

# *LandWeb_preamble* Module

<!-- the following are text references used in captions for LaTeX compatibility -->
(ref:LandWeb-preamble) *LandWeb_preamble*



#### Authors:

Eliot J B McIntire <eliot.mcintire@nrcan-rncan.gc.ca> [aut], Alex M. Chubaty <achubaty@for-cast.ca> [aut, cre]
<!-- ideally separate authors with new lines, '\n' not working -->

## Module Overview

### Module summary

Set up study areas and parameters for LandWeb simulations.

### Events



<div class="figure">
<img src="figures/LandWeb_preamble_eventFlow.png" alt="(ref:LandWeb-preamble) events, as read from the module code with its default parameters." width="100%" />
<p class="caption">(\#fig:eventFlow-LandWeb-preamble)(ref:LandWeb-preamble) events, as read from the module code with its default parameters.</p>
</div>

Table \@ref(tab:eventObjects-LandWeb-preamble) lists, for each object, the code that writes it and the code that only reads it.

<table class="table" style="width: auto !important; border-bottom: 0;">
<caption>(\#tab:eventObjects-LandWeb-preamble)Where each object of (ref:LandWeb-preamble) is written and read, in run order.</caption>
 <thead>
  <tr>
   <th style="text-align:left;"> Object </th>
   <th style="text-align:left;"> Written by </th>
   <th style="text-align:left;"> Read by </th>
  </tr>
 </thead>
<tbody>
  <tr grouplength="1"><td colspan="3" style="border-bottom: 1px solid;"><strong>Inputs the module also updates</strong></td></tr>
<tr>
   <td style="text-align:left;padding-left: 2em;" indentlevel="1"> studyAreaReporting </td>
   <td style="text-align:left;"> init: InitMaps() </td>
   <td style="text-align:left;">  </td>
  </tr>
  <tr grouplength="19"><td colspan="3" style="border-bottom: 1px solid;"><strong>Outputs</strong></td></tr>
<tr>
   <td style="text-align:left;padding-left: 2em;" indentlevel="1"> fireReturnInterval </td>
   <td style="text-align:left;"> init: InitMaps() </td>
   <td style="text-align:left;">  </td>
  </tr>
  <tr>
   <td style="text-align:left;padding-left: 2em;" indentlevel="1"> flammableMap </td>
   <td style="text-align:left;"> init: InitMaps() </td>
   <td style="text-align:left;">  </td>
  </tr>
  <tr>
   <td style="text-align:left;padding-left: 2em;" indentlevel="1"> LandTypeCC </td>
   <td style="text-align:left;"> init: InitMaps() </td>
   <td style="text-align:left;">  </td>
  </tr>
  <tr>
   <td style="text-align:left;padding-left: 2em;" indentlevel="1"> LandTypeCC_reporting </td>
   <td style="text-align:left;"> init: InitMaps() </td>
   <td style="text-align:left;">  </td>
  </tr>
  <tr>
   <td style="text-align:left;padding-left: 2em;" indentlevel="1"> LCC </td>
   <td style="text-align:left;"> init: InitMaps() </td>
   <td style="text-align:left;">  </td>
  </tr>
  <tr>
   <td style="text-align:left;padding-left: 2em;" indentlevel="1"> nonTreePixels </td>
   <td style="text-align:left;"> init: InitMaps() </td>
   <td style="text-align:left;">  </td>
  </tr>
  <tr>
   <td style="text-align:left;padding-left: 2em;" indentlevel="1"> rasterToMatch </td>
   <td style="text-align:left;"> init: InitMaps() </td>
   <td style="text-align:left;">  </td>
  </tr>
  <tr>
   <td style="text-align:left;padding-left: 2em;" indentlevel="1"> rasterToMatch_biomassParam </td>
   <td style="text-align:left;"> init: InitMaps() </td>
   <td style="text-align:left;">  </td>
  </tr>
  <tr>
   <td style="text-align:left;padding-left: 2em;" indentlevel="1"> rasterToMatchReporting </td>
   <td style="text-align:left;"> init: InitMaps() </td>
   <td style="text-align:left;">  </td>
  </tr>
  <tr>
   <td style="text-align:left;padding-left: 2em;" indentlevel="1"> rstLCC </td>
   <td style="text-align:left;"> init: InitMaps() </td>
   <td style="text-align:left;">  </td>
  </tr>
  <tr>
   <td style="text-align:left;padding-left: 2em;" indentlevel="1"> standAgeMap </td>
   <td style="text-align:left;"> init: InitMaps() </td>
   <td style="text-align:left;">  </td>
  </tr>
  <tr>
   <td style="text-align:left;padding-left: 2em;" indentlevel="1"> studyArea </td>
   <td style="text-align:left;"> init: InitMaps() </td>
   <td style="text-align:left;">  </td>
  </tr>
  <tr>
   <td style="text-align:left;padding-left: 2em;" indentlevel="1"> studyArea_biomassParam </td>
   <td style="text-align:left;"> init: InitMaps() </td>
   <td style="text-align:left;">  </td>
  </tr>
  <tr>
   <td style="text-align:left;padding-left: 2em;" indentlevel="1"> studyAreaANPP </td>
   <td style="text-align:left;"> init: InitMaps() </td>
   <td style="text-align:left;">  </td>
  </tr>
  <tr>
   <td style="text-align:left;padding-left: 2em;" indentlevel="1"> studyAreaLandWeb </td>
   <td style="text-align:left;"> init: InitMaps() </td>
   <td style="text-align:left;">  </td>
  </tr>
  <tr>
   <td style="text-align:left;padding-left: 2em;" indentlevel="1"> speciesTable </td>
   <td style="text-align:left;"> init: InitSpecies() </td>
   <td style="text-align:left;">  </td>
  </tr>
  <tr>
   <td style="text-align:left;padding-left: 2em;" indentlevel="1"> sppColorVect </td>
   <td style="text-align:left;"> init: InitSpecies() </td>
   <td style="text-align:left;">  </td>
  </tr>
  <tr>
   <td style="text-align:left;padding-left: 2em;" indentlevel="1"> sppEquiv </td>
   <td style="text-align:left;"> init: InitSpecies() </td>
   <td style="text-align:left;">  </td>
  </tr>
  <tr>
   <td style="text-align:left;padding-left: 2em;" indentlevel="1"> ROSTable </td>
   <td style="text-align:left;"> init: InitLandMine() </td>
   <td style="text-align:left;">  </td>
  </tr>
</tbody>
<tfoot><tr><td style="padding: 0; " colspan="100%">
<sup></sup> Not traced to any code (e.g. reached indirectly): CC TSF.</td></tr></tfoot>
</table>


#### InitMaps() {-}

init event, step 1 of 3

![](figures/LandWeb_preamble_io_init_InitMaps.png){width=100%}



#### InitSpecies() {-}

init event, step 2 of 3

![](figures/LandWeb_preamble_io_init_InitSpecies.png){width=100%}



#### InitLandMine() {-}

init event, step 3 of 3

![](figures/LandWeb_preamble_io_init_InitLandMine.png){width=100%}

## Parameters

Provide a summary of user-visible parameters.

<table class="table" style="margin-left: auto; margin-right: auto;">
 <thead>
  <tr>
   <th style="text-align:left;"> paramName </th>
   <th style="text-align:left;"> paramClass </th>
   <th style="text-align:left;"> default </th>
   <th style="text-align:left;"> min </th>
   <th style="text-align:left;"> max </th>
   <th style="text-align:left;"> paramDesc </th>
   <th style="text-align:left;"> cacheKey </th>
  </tr>
 </thead>
<tbody>
  <tr>
   <td style="text-align:left;"> dataYear </td>
   <td style="text-align:left;"> numeric </td>
   <td style="text-align:left;"> 2020 </td>
   <td style="text-align:left;"> NA </td>
   <td style="text-align:left;"> NA </td>
   <td style="text-align:left;"> Year of the SCANFI v2 land cover that `rstLCC` and `rasterToMatch` are built from; forest land without trees in that year becomes 240. Set it to Biomass_borealDataPrep's `dataYear`, so the land cover is from the year of the SCANFI biomass and species cover that dataPrep reads. One of 1985, 1995, 2005, 2015, 2020 or 2025. </td>
   <td style="text-align:left;"> TRUE </td>
  </tr>
  <tr>
   <td style="text-align:left;"> ccAgeDriveId </td>
   <td style="text-align:left;"> character </td>
   <td style="text-align:left;"> 1ZqT0O84.... </td>
   <td style="text-align:left;"> NA </td>
   <td style="text-align:left;"> NA </td>
   <td style="text-align:left;"> Google Drive id of fRI Research's current-condition stand-age composite, a zip holding `forest_age_in2025.tif` (November 2026 delivery, `ForestAgein2025_November_v2Fixed.zip`): the youngest of the AB AVIE, AB Crown AVI and BC VRI R1 2025 inventory ages, NTEMS 2022 + 3 where no inventory has an age, and the CanLAD age (2025 minus the last fire, harvest or defoliation-then-harvest year, 1985-2025) wherever that is younger. Update if the file is re-delivered; each id is downloaded to its own directory. </td>
   <td style="text-align:left;"> TRUE </td>
  </tr>
  <tr>
   <td style="text-align:left;"> ntemsAgeFile </td>
   <td style="text-align:left;"> character </td>
   <td style="text-align:left;"> CA_fores.... </td>
   <td style="text-align:left;"> NA </td>
   <td style="text-align:left;"> NA </td>
   <td style="text-align:left;"> File name, resolved under `inputPath(sim)`, of the NTEMS per-pixel forest age used to fill the pixels fRI's composite leaves without an age. The composite already fills inventory gaps with NTEMS, but only inside the LandWeb area; `studyArea_biomassParam` reaches 50 km beyond it, and there this fill is the only age source. Values are 0-150 years, 151 meaning '&gt;150', and 255 non-treed. Deliberately NOT SCANFI, which would be circular and is 14-100x too low on old forest outside AB -- see the fill block in `.inputObjects`. `NA` disables the fill and is allowed only where the composite alone meets `ccAgeMaxMissing`. </td>
   <td style="text-align:left;"> TRUE </td>
  </tr>
  <tr>
   <td style="text-align:left;"> ntemsAgeYear </td>
   <td style="text-align:left;"> numeric </td>
   <td style="text-align:left;"> 2022 </td>
   <td style="text-align:left;"> 1985 </td>
   <td style="text-align:left;"> NA </td>
   <td style="text-align:left;"> Vintage of `ntemsAgeFile`. The fill is aged forward to 2025, the composite's epoch, by `2025 - ntemsAgeYear`, as fRI's own NTEMS step is; omitting that would put a step discontinuity where the fill meets the composite. Must match the file actually supplied -- NTEMS publishes several vintages of one product line (2019 and 2022 differ only in the disturbance window). </td>
   <td style="text-align:left;"> TRUE </td>
  </tr>
  <tr>
   <td style="text-align:left;"> ccAgeMaxMissing </td>
   <td style="text-align:left;"> numeric </td>
   <td style="text-align:left;"> 25 </td>
   <td style="text-align:left;"> 0 </td>
   <td style="text-align:left;"> 100 </td>
   <td style="text-align:left;"> Maximum percent of FOREST (LCC 2020 classes 1/2/5/6) inside the study area allowed to have no current-condition stand age before `LandWeb_preamble` stops. The default is 25. A study area whose gap is near or over the default, once the NTEMS fill has done what it can, gets its own limit from the project that runs the module. The pixels left without an age stay empty in `standAgeMap`, and Biomass_borealDataPrep gives them an age, so raising the limit does not remove the gap. </td>
   <td style="text-align:left;"> TRUE </td>
  </tr>
  <tr>
   <td style="text-align:left;"> anppEcoLevel </td>
   <td style="text-align:left;"> character </td>
   <td style="text-align:left;"> ecoprovince </td>
   <td style="text-align:left;"> NA </td>
   <td style="text-align:left;"> NA </td>
   <td style="text-align:left;"> Ecological level whose units touching `studyArea` make `studyAreaANPP`, the area Biomass_speciesParameters takes permanent sample plots from to fit growth curves: 'ecoprovince' or 'ecozone'. Ecozones hold more plots, so more species get growth curves of their own, fitted over a wider area. </td>
   <td style="text-align:left;"> TRUE </td>
  </tr>
  <tr>
   <td style="text-align:left;"> bufferDist </td>
   <td style="text-align:left;"> numeric </td>
   <td style="text-align:left;"> 25000 </td>
   <td style="text-align:left;"> 20000 </td>
   <td style="text-align:left;"> 1e+05 </td>
   <td style="text-align:left;"> Study area buffer distance (m) used to make `studyArea`. </td>
   <td style="text-align:left;"> TRUE </td>
  </tr>
  <tr>
   <td style="text-align:left;"> bufferDistLarge </td>
   <td style="text-align:left;"> numeric </td>
   <td style="text-align:left;"> 50000 </td>
   <td style="text-align:left;"> 20000 </td>
   <td style="text-align:left;"> 1e+05 </td>
   <td style="text-align:left;"> Study area buffer distance (m) used to make `studyArea_biomassParam`. </td>
   <td style="text-align:left;"> TRUE </td>
  </tr>
  <tr>
   <td style="text-align:left;"> friMultiple </td>
   <td style="text-align:left;"> numeric </td>
   <td style="text-align:left;"> 1 </td>
   <td style="text-align:left;"> 0.5 </td>
   <td style="text-align:left;"> 2 </td>
   <td style="text-align:left;"> Multiplication factor for adjusting fire return intervals. </td>
   <td style="text-align:left;"> TRUE </td>
  </tr>
  <tr>
   <td style="text-align:left;"> mergeSlivers </td>
   <td style="text-align:left;"> logical </td>
   <td style="text-align:left;"> FALSE </td>
   <td style="text-align:left;"> NA </td>
   <td style="text-align:left;"> NA </td>
   <td style="text-align:left;"> Should sliver polygons in LTHFC map be merged into nearest non-zero polygon? </td>
   <td style="text-align:left;"> TRUE </td>
  </tr>
  <tr>
   <td style="text-align:left;"> minFRI </td>
   <td style="text-align:left;"> numeric </td>
   <td style="text-align:left;"> 40 </td>
   <td style="text-align:left;"> 0 </td>
   <td style="text-align:left;"> 200 </td>
   <td style="text-align:left;"> The value of fire return interval below which, pixels will be changed to `NA`, i.e., ignored </td>
   <td style="text-align:left;"> TRUE </td>
  </tr>
  <tr>
   <td style="text-align:left;"> pixelSize </td>
   <td style="text-align:left;"> integer </td>
   <td style="text-align:left;"> 240 </td>
   <td style="text-align:left;"> NA </td>
   <td style="text-align:left;"> NA </td>
   <td style="text-align:left;"> Pixel size in metres. Should be one of 240, 120, 90, 30. </td>
   <td style="text-align:left;"> TRUE </td>
  </tr>
  <tr>
   <td style="text-align:left;"> ROStype </td>
   <td style="text-align:left;"> character </td>
   <td style="text-align:left;"> default </td>
   <td style="text-align:left;"> NA </td>
   <td style="text-align:left;"> NA </td>
   <td style="text-align:left;"> Rate of spread preset to use. One of 'default' or 'burny'. </td>
   <td style="text-align:left;"> TRUE </td>
  </tr>
  <tr>
   <td style="text-align:left;"> treeClassesLCC </td>
   <td style="text-align:left;"> integer </td>
   <td style="text-align:left;"> 81, 210,.... </td>
   <td style="text-align:left;"> 0 </td>
   <td style="text-align:left;"> 240 </td>
   <td style="text-align:left;"> AKA `forestedLCCClasses`. The classes in the `LCC` layer that are considered 'trees' from the perspective of LandR-Biomass. </td>
   <td style="text-align:left;"> TRUE </td>
  </tr>
  <tr>
   <td style="text-align:left;"> treeClassesToReplace </td>
   <td style="text-align:left;"> integer </td>
   <td style="text-align:left;"> 240 </td>
   <td style="text-align:left;"> NA </td>
   <td style="text-align:left;"> NA </td>
   <td style="text-align:left;"> The transient classes in the `LCC` layer that will become 'trees' from the perspective of LandR-Biomass (e.g., burned) </td>
   <td style="text-align:left;"> TRUE </td>
  </tr>
  <tr>
   <td style="text-align:left;"> .plotInitialTime </td>
   <td style="text-align:left;"> numeric </td>
   <td style="text-align:left;"> 0 </td>
   <td style="text-align:left;"> NA </td>
   <td style="text-align:left;"> NA </td>
   <td style="text-align:left;"> This describes the simulation time at which the first plot event should occur </td>
   <td style="text-align:left;"> TRUE </td>
  </tr>
  <tr>
   <td style="text-align:left;"> .plotInterval </td>
   <td style="text-align:left;"> numeric </td>
   <td style="text-align:left;"> 1 </td>
   <td style="text-align:left;"> NA </td>
   <td style="text-align:left;"> NA </td>
   <td style="text-align:left;"> This describes the simulation time interval between plot events </td>
   <td style="text-align:left;"> TRUE </td>
  </tr>
  <tr>
   <td style="text-align:left;"> .plots </td>
   <td style="text-align:left;"> character </td>
   <td style="text-align:left;"> object </td>
   <td style="text-align:left;"> NA </td>
   <td style="text-align:left;"> NA </td>
   <td style="text-align:left;"> Passed to `types` in `Plots` (see `?Plots`). There are a few plots that are made within this module, if set. Note that plots (or their data) saving will ONLY occur at `end(sim)`. If `NA`, plotting is turned off completely (this includes plot saving). </td>
   <td style="text-align:left;"> TRUE </td>
  </tr>
  <tr>
   <td style="text-align:left;"> .saveInitialTime </td>
   <td style="text-align:left;"> numeric </td>
   <td style="text-align:left;"> NA </td>
   <td style="text-align:left;"> NA </td>
   <td style="text-align:left;"> NA </td>
   <td style="text-align:left;"> This describes the simulation time at which the first save event should occur </td>
   <td style="text-align:left;"> TRUE </td>
  </tr>
  <tr>
   <td style="text-align:left;"> .saveInterval </td>
   <td style="text-align:left;"> numeric </td>
   <td style="text-align:left;"> NA </td>
   <td style="text-align:left;"> NA </td>
   <td style="text-align:left;"> NA </td>
   <td style="text-align:left;"> This describes the simulation time interval between save events </td>
   <td style="text-align:left;"> TRUE </td>
  </tr>
  <tr>
   <td style="text-align:left;"> .sslVerify </td>
   <td style="text-align:left;"> integer </td>
   <td style="text-align:left;"> 64 </td>
   <td style="text-align:left;"> NA </td>
   <td style="text-align:left;"> NA </td>
   <td style="text-align:left;"> Passed to `httr::config(ssl_verifypeer = P(sim)$sslVerify)` when downloading KNN (NFI) datasets. Set to 0L if necessary to bypass checking the SSL certificate (this may be necessary when NFI's website SSL certificate is not correctly configured). </td>
   <td style="text-align:left;"> TRUE </td>
  </tr>
  <tr>
   <td style="text-align:left;"> .studyAreaName </td>
   <td style="text-align:left;"> character </td>
   <td style="text-align:left;"> NA </td>
   <td style="text-align:left;"> NA </td>
   <td style="text-align:left;"> NA </td>
   <td style="text-align:left;"> Human-readable name for the study area used. If `NA`, a hash of `studyArea_biomassParam` will be used. </td>
   <td style="text-align:left;"> TRUE </td>
  </tr>
  <tr>
   <td style="text-align:left;"> .useCache </td>
   <td style="text-align:left;"> logical </td>
   <td style="text-align:left;"> FALSE </td>
   <td style="text-align:left;"> NA </td>
   <td style="text-align:left;"> NA </td>
   <td style="text-align:left;"> Should this entire module be run with caching activated? This is generally intended for data-type modules, where stochasticity and time are not relevant </td>
   <td style="text-align:left;"> TRUE </td>
  </tr>
</tbody>
</table>

## Data dependencies

### Input data

Description of the module inputs.

<table class="table" style="margin-left: auto; margin-right: auto;">
 <thead>
  <tr>
   <th style="text-align:left;"> objectName </th>
   <th style="text-align:left;"> objectClass </th>
   <th style="text-align:left;"> desc </th>
   <th style="text-align:left;"> sourceURL </th>
  </tr>
 </thead>
<tbody>
  <tr>
   <td style="text-align:left;"> studyAreaReporting </td>
   <td style="text-align:left;"> sf </td>
   <td style="text-align:left;"> The study-area group's tile, from `LandWebUtils::prepStudyArea(partition = )`. Required: the LandWeb pipeline supplies it from the target `studyAreaTile_&lt;group&gt;`, and without it the module stops. Supply it as an object (`objects =`), not through `inputs =`, so it exists when `init` runs. </td>
   <td style="text-align:left;"> NA </td>
  </tr>
</tbody>
</table>

### Output data

Description of the module outputs.

<table class="table" style="margin-left: auto; margin-right: auto;">
 <thead>
  <tr>
   <th style="text-align:left;"> objectName </th>
   <th style="text-align:left;"> objectClass </th>
   <th style="text-align:left;"> desc </th>
  </tr>
 </thead>
<tbody>
  <tr>
   <td style="text-align:left;"> CC TSF </td>
   <td style="text-align:left;"> RasterLayer </td>
   <td style="text-align:left;"> Time since fire (aka age) map derived from Current Conditions data. </td>
  </tr>
  <tr>
   <td style="text-align:left;"> fireReturnInterval </td>
   <td style="text-align:left;"> RasterLayer </td>
   <td style="text-align:left;"> fire return interval raster </td>
  </tr>
  <tr>
   <td style="text-align:left;"> LandTypeCC </td>
   <td style="text-align:left;"> RasterLayer </td>
   <td style="text-align:left;"> Current-conditions land cover (Canada LCC 2020, NALCMS level-II codes), aligned to `rasterToMatch_biomassParam`. SIMULATION-side copy: urban is sent to 99 by `remapDT` and reclassified to the nearest type, approximating the pre-industrial state. </td>
  </tr>
  <tr>
   <td style="text-align:left;"> LandTypeCC_reporting </td>
   <td style="text-align:left;"> RasterLayer </td>
   <td style="text-align:left;"> Current-conditions land cover (Canada LCC 2020) with urban RETAINED -- the reporting reference, so current condition reflects the actual landscape rather than the pre-industrial approximation the simulation runs on. Do NOT feed this to the overlay. </td>
  </tr>
  <tr>
   <td style="text-align:left;"> LCC </td>
   <td style="text-align:left;"> RasterLayer </td>
   <td style="text-align:left;"> The result of `LandR::overlayLCCs()` on `LCC` and `LandTypeCC`. </td>
  </tr>
  <tr>
   <td style="text-align:left;"> rstLCC </td>
   <td style="text-align:left;"> SpatRaster </td>
   <td style="text-align:left;"> Land cover raster (identical to `LCC`); standard LandR name used downstream. </td>
  </tr>
  <tr>
   <td style="text-align:left;"> standAgeMap </td>
   <td style="text-align:left;"> SpatRaster </td>
   <td style="text-align:left;"> Current-condition stand age, aligned to the RTM: fRI Research's composite (AB/BC inventories, NTEMS 2022 + 3 where they have no age, and CanLAD). NOT SCANFI-derived -- `Biomass_borealDataPrep` already defaults its stand age to a SCANFI product, so a SCANFI basis here would make the current condition a restatement of the model's own assumption rather than an observation against it. A 240 m cell takes the age of one 30 m pixel (nearest neighbour), and stays `NA` where that pixel has no age. </td>
  </tr>
  <tr>
   <td style="text-align:left;"> nonTreePixels </td>
   <td style="text-align:left;"> integer </td>
   <td style="text-align:left;"> NA </td>
  </tr>
  <tr>
   <td style="text-align:left;"> rasterToMatch </td>
   <td style="text-align:left;"> RasterLayer </td>
   <td style="text-align:left;"> NA </td>
  </tr>
  <tr>
   <td style="text-align:left;"> rasterToMatch_biomassParam </td>
   <td style="text-align:left;"> RasterLayer </td>
   <td style="text-align:left;"> NA </td>
  </tr>
  <tr>
   <td style="text-align:left;"> rasterToMatchReporting </td>
   <td style="text-align:left;"> RasterLayer </td>
   <td style="text-align:left;"> NA </td>
  </tr>
  <tr>
   <td style="text-align:left;"> ROSTable </td>
   <td style="text-align:left;"> data.table </td>
   <td style="text-align:left;"> A `data.table` with 3 columns: `age`, `leading`, and `ros`. The values under the `age` column can be `mature`, `immature`, `young` and compound versions of these, e.g., `immature_young` which can be used when 2 or more age classes share same `ros`. `leading` should be vegetation type. `ros` gives the rate of spread values for each age and type. </td>
  </tr>
  <tr>
   <td style="text-align:left;"> flammableMap </td>
   <td style="text-align:left;"> RasterLayer </td>
   <td style="text-align:left;"> NA </td>
  </tr>
  <tr>
   <td style="text-align:left;"> speciesTable </td>
   <td style="text-align:left;"> data.table </td>
   <td style="text-align:left;"> a table of invariant species traits with the following trait colums: 'species', 'Area', 'longevity', 'sexualmature', 'shadetolerance', 'firetolerance', 'seeddistance_eff', 'seeddistance_max', 'resproutprob', 'resproutage_min', 'resproutage_max', 'postfireregen', 'leaflongevity', 'wooddecayrate', 'mortalityshape', 'growthcurve', 'leafLignin', 'hardsoft'. Names can differ, but not the column order. Default is from Dominic Cyr and Yan Boulanger's project. </td>
  </tr>
  <tr>
   <td style="text-align:left;"> sppColorVect </td>
   <td style="text-align:left;"> character </td>
   <td style="text-align:left;"> A named vector of colors to use for plotting: one per species in `sim$sppEquiv[['LandWeb']]`, and one for 'Mixed'. </td>
  </tr>
  <tr>
   <td style="text-align:left;"> sppEquiv </td>
   <td style="text-align:left;"> data.table </td>
   <td style="text-align:left;"> table of species equivalencies. See `LandR::sppEquivalencies_CA`. </td>
  </tr>
  <tr>
   <td style="text-align:left;"> studyArea </td>
   <td style="text-align:left;"> sf </td>
   <td style="text-align:left;"> Polygon to use as the simulation study area. </td>
  </tr>
  <tr>
   <td style="text-align:left;"> studyAreaANPP </td>
   <td style="text-align:left;"> sf </td>
   <td style="text-align:left;"> study area to use for parameterization with PSP data in `Biomass_speciesParameters`. </td>
  </tr>
  <tr>
   <td style="text-align:left;"> studyAreaLandWeb </td>
   <td style="text-align:left;"> sf </td>
   <td style="text-align:left;"> Polygon boundary of the full LandWeb study area </td>
  </tr>
  <tr>
   <td style="text-align:left;"> studyArea_biomassParam </td>
   <td style="text-align:left;"> sf </td>
   <td style="text-align:left;"> Polygon to use as the parametrisation study area. Note that `studyArea_biomassParam` is used for species parameter estimation, and should be larger than the actual study area used for LandR simulations (e.g, larger than `studyArea` in LandR `Biomass_core`). </td>
  </tr>
  <tr>
   <td style="text-align:left;"> studyAreaReporting </td>
   <td style="text-align:left;"> sf </td>
   <td style="text-align:left;"> multipolygon (typically smaller than `studyArea_biomassParam` and `studyArea` in LandR `Biomass_core`) to use for plotting/reporting. </td>
  </tr>
</tbody>
</table>

## Links to other modules

Initially developed for use with the [LandWeb](https://github.com/PredictiveEcology/LandWeb) model.

## Getting help

-   <https://github.com/PredictiveEcology/LandWeb_preamble/issues>

## References {#lwpre-refs}
