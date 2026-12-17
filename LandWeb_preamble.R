defineModule(
  sim,
  list(
    name = "LandWeb_preamble",
    description = "define FMA-specific study areas etc. for LandWeb",
    keywords = c("LandWeb"),
    authors = c(
      person(
        c("Eliot", "J", "B"),
        "McIntire",
        email = "eliot.mcintire@nrcan-rncan.gc.ca",
        role = "aut"
      ),
      person(
        c("Alex", "M."),
        "Chubaty",
        email = "achubaty@for-cast.ca",
        role = c("aut", "cre")
      )
    ),
    childModules = character(0),
    version = list(LandWeb_preamble = "1.0.25"),
    timeframe = as.POSIXlt(c(NA, NA)),
    timeunit = "year",
    citation = list("citation.bib"),
    documentation = list("README.md", "LandWeb_preamble.Rmd"),
    reqdPkgs = list(
      "curl",
      "dplyr",
      "fasterize",
      "geodata",
      "ggplot2",
      "googledrive",
      "httr",
      "nngeo",
      "ragg",
      "RColorBrewer",
      "RCurl",
      "scales",
      "sf",
      "SpaDES.tools",
      "terra",
      "tidyterra",
      "XML",
      "FOR-CAST/workflowtools@development",
      "FOR-CAST/LandR@development (>= 1.2.0.9061)",
      "FOR-CAST/LandWebUtils@main (>= 1.1.1.9007)", ## landweb_buffer(), the lattice; lcc2020_remap_table() rule order
      "PredictiveEcology/pemisc@development (>= 0.0.3.9007)",
      "PredictiveEcology/reproducible@development (>= 1.2.16.9024)"
    ),
    parameters = rbind(
      defineParameter(
        "dataYear",
        "numeric",
        2020,
        NA,
        NA,
        paste(
          "Year of the SCANFI v2 land cover that `rstLCC` and `rasterToMatch` are built from;",
          "forest land without trees in that year becomes 240. Set it to",
          "Biomass_borealDataPrep's `dataYear`, so the land cover is from the year of the SCANFI",
          "biomass and species cover that dataPrep reads. One of 1985, 1995, 2005, 2015, 2020 or",
          "2025."
        )
      ),
      defineParameter(
        "ccAgeDriveId",
        "character",
        "1ZqT0O84TAxoyGNPmfQe_rG_7zRonhRhL",
        NA,
        NA,
        paste(
          "Google Drive id of fRI Research's current-condition stand-age composite, a zip holding",
          "`forest_age_in2025.tif` (November 2026 delivery,",
          "`ForestAgein2025_November_v2Fixed.zip`): the youngest of the AB AVIE, AB Crown AVI",
          "and BC VRI R1 2025 inventory ages, NTEMS",
          "2022 + 3 where no inventory has an age, and the CanLAD age (2025 minus the last fire,",
          "harvest or defoliation-then-harvest year, 1985-2025) wherever that is younger. Update",
          "if the file is re-delivered; each id is downloaded to its own directory."
        )
      ),
      defineParameter(
        "ntemsAgeFile",
        "character",
        "CA_forest_age_2022/CA_forest_age_2022.tif",
        NA,
        NA,
        paste(
          "File name, resolved under `inputPath(sim)`, of the NTEMS per-pixel forest age used to",
          "fill the pixels fRI's composite leaves without an age. The composite already fills",
          "inventory gaps with NTEMS, but only inside the LandWeb area; `studyArea_biomassParam`",
          "reaches 50 km beyond it, and there this fill is the only age source. Values are 0-150",
          "years, 151 meaning '>150', and 255 non-treed. Deliberately NOT SCANFI, which would be",
          "circular and is 14-100x too low on old forest outside AB -- see the fill block in",
          "`.inputObjects`. `NA` disables the fill and is allowed only where the composite alone",
          "meets `ccAgeMaxMissing`."
        )
      ),
      defineParameter(
        "ntemsAgeYear",
        "numeric",
        2022,
        1985,
        NA,
        paste(
          "Vintage of `ntemsAgeFile`. The fill is aged forward to 2025, the composite's epoch, by",
          "`2025 - ntemsAgeYear`, as fRI's own NTEMS step is; omitting that would put a step",
          "discontinuity where the fill meets the composite. Must match the file actually",
          "supplied -- NTEMS publishes several vintages",
          "of one product line (2019 and 2022 differ only in the disturbance window)."
        )
      ),
      defineParameter(
        "ccAgeMaxMissing",
        "numeric",
        25,
        0,
        100,
        paste(
          "Maximum percent of FOREST (LCC 2020 classes 1/2/5/6) inside the study area allowed to",
          "have no current-condition stand age before `LandWeb_preamble` stops. The default is 25.",
          "A study area whose gap is near or over the default, once the NTEMS fill has done what",
          "it can, gets its own limit from the project that runs the module. The pixels left",
          "without an age stay empty in `standAgeMap`, and Biomass_borealDataPrep gives them an",
          "age, so raising the limit does not remove the gap."
        )
      ),
      defineParameter(
        "anppEcoLevel",
        "character",
        "ecoprovince",
        NA,
        NA,
        paste(
          "Ecological level whose units touching `studyArea` make `studyAreaANPP`, the area",
          "Biomass_speciesParameters takes permanent sample plots from to fit growth curves:",
          "'ecoprovince' or 'ecozone'. Ecozones hold more plots, so more species get growth",
          "curves of their own, fitted over a wider area."
        )
      ),
      defineParameter(
        "bufferDist",
        "numeric",
        25000,
        20000,
        100000,
        "Study area buffer distance (m) used to make `studyArea`."
      ),
      defineParameter(
        "bufferDistLarge",
        "numeric",
        50000,
        20000,
        100000,
        "Study area buffer distance (m) used to make `studyArea_biomassParam`."
      ),
      defineParameter(
        "friMultiple",
        "numeric",
        1.0,
        0.5,
        2.0,
        "Multiplication factor for adjusting fire return intervals."
      ),
      defineParameter(
        "mergeSlivers",
        "logical",
        FALSE,
        NA,
        NA,
        "Should sliver polygons in LTHFC map be merged into nearest non-zero polygon?"
      ),
      defineParameter(
        "minFRI",
        "numeric",
        40,
        0,
        200,
        "The value of fire return interval below which, pixels will be changed to `NA`, i.e., ignored"
      ),
      defineParameter(
        "pixelSize",
        "integer",
        240L,
        NA,
        NA,
        paste("Pixel size in metres. Should be one of 240, 120, 90, 30.")
      ),
      defineParameter(
        "ROStype",
        "character",
        "default",
        NA,
        NA,
        "Rate of spread preset to use. One of 'default' or 'burny'."
      ),
      defineParameter(
        "treeClassesLCC",
        "integer",
        c(81L, 210L, 220L, 230L, 240L),
        0L,
        240L,
        paste(
          "AKA `forestedLCCClasses`. The classes in the `LCC` layer that are",
          "considered 'trees' from the perspective of LandR-Biomass."
        )
      ),
      defineParameter(
        "treeClassesToReplace",
        "integer",
        c(240L),
        NA,
        NA,
        paste(
          "The transient classes in the `LCC` layer that will become 'trees'",
          "from the perspective of LandR-Biomass (e.g., burned)"
        )
      ),
      defineParameter(
        ".plotInitialTime",
        "numeric",
        start(sim),
        NA,
        NA,
        "This describes the simulation time at which the first plot event should occur"
      ),
      defineParameter(
        ".plotInterval",
        "numeric",
        1,
        NA,
        NA,
        "This describes the simulation time interval between plot events"
      ),
      defineParameter(
        ".plots",
        "character",
        "object",
        NA,
        NA,
        paste(
          "Passed to `types` in `Plots` (see `?Plots`).",
          "There are a few plots that are made within this module, if set.",
          "Note that plots (or their data) saving will ONLY occur at `end(sim)`.",
          "If `NA`, plotting is turned off completely (this includes plot saving)."
        )
      ),
      defineParameter(
        ".saveInitialTime",
        "numeric",
        NA,
        NA,
        NA,
        "This describes the simulation time at which the first save event should occur"
      ),
      defineParameter(
        ".saveInterval",
        "numeric",
        NA,
        NA,
        NA,
        "This describes the simulation time interval between save events"
      ),
      defineParameter(
        ".sslVerify",
        "integer",
        as.integer(unname(curl::curl_options("^ssl_verifypeer$"))),
        NA,
        NA,
        paste(
          "Passed to `httr::config(ssl_verifypeer = P(sim)$sslVerify)` when downloading KNN",
          "(NFI) datasets. Set to 0L if necessary to bypass checking the SSL certificate (this",
          "may be necessary when NFI's website SSL certificate is not correctly configured)."
        )
      ),
      defineParameter(
        ".studyAreaName",
        "character",
        NA,
        NA,
        NA,
        "Human-readable name for the study area used. If `NA`, a hash of `studyArea_biomassParam` will be used."
      ),
      defineParameter(
        ".useCache",
        "logical",
        FALSE,
        NA,
        NA,
        paste(
          "Should this entire module be run with caching activated?",
          "This is generally intended for data-type modules, where stochasticity and time are not relevant"
        )
      )
    ),
    inputObjects = bindrows(
      ## TODO: uses CC and fire return interval maps from URL in init
      expectsInput(
        "studyAreaReporting",
        "sf",
        desc = paste(
          "The study-area group's tile, from `LandWebUtils::prepStudyArea(partition = )`.",
          "Required: the LandWeb pipeline supplies it from the target `studyAreaTile_<group>`,",
          "and without it the module stops.",
          "Supply it as an object (`objects =`), not through `inputs =`, so it exists when `init` runs."
        )
      )
    ),
    outputObjects = bindrows(
      createsOutput(
        "CC TSF",
        "RasterLayer",
        desc = "Time since fire (aka age) map derived from Current Conditions data."
      ),
      createsOutput(
        "fireReturnInterval",
        "RasterLayer",
        desc = "fire return interval raster"
      ),
      createsOutput(
        "LandTypeCC",
        "RasterLayer",
        desc = paste(
          "Current-conditions land cover (Canada LCC 2020, NALCMS level-II codes), aligned to",
          "`rasterToMatch_biomassParam`. SIMULATION-side copy: urban is sent to 99 by `remapDT`",
          "and reclassified to the nearest type, approximating the pre-industrial state."
        )
      ),
      createsOutput(
        "LandTypeCC_reporting",
        "RasterLayer",
        desc = paste(
          "Current-conditions land cover (Canada LCC 2020) with urban RETAINED -- the reporting",
          "reference, so current condition reflects the actual landscape rather than the",
          "pre-industrial approximation the simulation runs on. Do NOT feed this to the overlay."
        )
      ),
      createsOutput(
        "LCC",
        "RasterLayer",
        desc = "The result of `LandR::overlayLCCs()` on `LCC` and `LandTypeCC`."
      ),
      createsOutput(
        "rstLCC",
        "SpatRaster",
        desc = "Land cover raster (identical to `LCC`); standard LandR name used downstream."
      ),
      createsOutput(
        "standAgeMap",
        "SpatRaster",
        desc = paste(
          "Current-condition stand age, aligned to the RTM: fRI Research's composite",
          "(AB/BC inventories, NTEMS 2022 + 3 where they have no age, and CanLAD). NOT",
          "SCANFI-derived -- `Biomass_borealDataPrep` already defaults its stand age to a",
          "SCANFI product, so a SCANFI basis here would make the current condition a",
          "restatement of the model's own assumption rather than an observation against it. A",
          "240 m cell takes the age of one 30 m pixel (nearest neighbour), and stays `NA` where",
          "that pixel has no age."
        )
      ),
      createsOutput("nonTreePixels", "integer", desc = NA),
      createsOutput("rasterToMatch", "RasterLayer", desc = NA),
      createsOutput("rasterToMatch_biomassParam", "RasterLayer", desc = NA),
      createsOutput("rasterToMatchReporting", "RasterLayer", desc = NA),
      createsOutput(
        "ROSTable",
        "data.table",
        desc = paste(
          "A `data.table` with 3 columns: `age`, `leading`, and `ros`.",
          "The values under the `age` column can be `mature`, `immature`,",
          "`young` and compound versions of these, e.g., `immature_young`",
          "which can be used when 2 or more age classes share same `ros`.",
          "`leading` should be vegetation type.",
          "`ros` gives the rate of spread values for each age and type."
        )
      ),
      createsOutput("flammableMap", "RasterLayer", desc = NA),
      createsOutput(
        "speciesTable",
        "data.table",
        desc = paste(
          "a table of invariant species traits with the following trait colums:",
          "'species', 'Area', 'longevity', 'sexualmature', 'shadetolerance',",
          "'firetolerance', 'seeddistance_eff', 'seeddistance_max', 'resproutprob',",
          "'resproutage_min', 'resproutage_max', 'postfireregen', 'leaflongevity',",
          "'wooddecayrate', 'mortalityshape', 'growthcurve', 'leafLignin',",
          "'hardsoft'. Names can differ, but not the column order.",
          "Default is from Dominic Cyr and Yan Boulanger's project."
        )
      ),
      createsOutput(
        "sppColorVect",
        "character",
        desc = paste(
          "A named vector of colors to use for plotting: one per species in",
          "`sim$sppEquiv[['LandWeb']]`, and one for 'Mixed'."
        )
      ),
      createsOutput(
        "sppEquiv",
        "data.table",
        desc = "table of species equivalencies. See `LandR::sppEquivalencies_CA`."
      ),
      createsOutput(
        "studyArea",
        "sf",
        desc = "Polygon to use as the simulation study area."
      ),
      createsOutput(
        "studyAreaANPP",
        "sf",
        desc = paste(
          "study area to use for parameterization with PSP data in",
          "`Biomass_speciesParameters`."
        )
      ),
      createsOutput(
        "studyAreaLandWeb",
        "sf",
        desc = "Polygon boundary of the full LandWeb study area"
      ),
      createsOutput(
        "studyArea_biomassParam",
        "sf",
        desc = paste(
          "Polygon to use as the parametrisation study area.",
          "Note that `studyArea_biomassParam` is used for species parameter estimation,",
          "and should be larger than the actual study area used for LandR simulations",
          "(e.g, larger than `studyArea` in LandR `Biomass_core`)."
        )
      ),
      createsOutput(
        "studyAreaReporting",
        "sf",
        desc = paste(
          "multipolygon (typically smaller than `studyArea_biomassParam` and `studyArea`",
          "in LandR `Biomass_core`) to use for plotting/reporting."
        )
      )
    )
  )
)

doEvent.LandWeb_preamble <- function(sim, eventTime, eventType) {
  switch(
    eventType,
    init = {
      mod$dPath <- asPath(inputPath(sim), 1)

      sim <- InitMaps(sim)
      sim <- InitSpecies(sim)
      sim <- InitLandMine(sim)
    },
    warning(paste(
      "Undefined event type: '",
      current(sim)[1, "eventType", with = FALSE],
      "' in module '",
      current(sim)[1, "moduleName", with = FALSE],
      "'",
      sep = ""
    ))
  )
  return(invisible(sim))
}

InitMaps <- function(sim) {
  ## Memory. The 30 m layers below cover the 50 km buffer: 358 million cells for WesternAlbertaUpland,
  ## 2.7 GB each in memory. Three settings keep them on disk, and are restored on exit:
  ## - `todisk`, while the 30 m layers are made: every terra result goes to a temporary file. terra
  ##   otherwise keeps a result in memory whenever it fits under half of `memmax`, and R frees it
  ##   only when its garbage collector runs, which terra's memory does not trigger. For a group
  ##   whose layers fit, the dozens of intermediate layers of the forest-land step stayed in memory.
  ## - `memmax` 4 GB (terra's default is 16): terra works on a layer in blocks of at most half of
  ##   this, so `lapp()` no longer reads all three of its 30 m layers into R at once.
  ## - GDAL's block cache, 512 MB. GDAL keeps the blocks it reads in a cache of up to 5% of the
  ##   machine's RAM (26 GB on a 503 GB node, 50 GB on a 1 TB one). A SCANFI land-cover file stores
  ##   each row of Canada as one block (178,400 Float32 cells), so cropping it to a study area reads
  ##   every full row the area spans, 16 GB for WesternAlbertaUpland, and GDAL kept them while
  ##   the crop ran. Each row is read once per pass, so the small cache costs no time.
  ## The 240 m layers stay in memory, as before. Every value is the same either way: the 30 m layers
  ## hold whole numbers, which the temporary files store exactly.
  terraOpts <- terra::terraOptions(print = FALSE)[c("memmax", "todisk")]
  gdalCacheMB <- terra::gdalCache()
  on.exit(
    {
      terra::terraOptions(memmax = terraOpts$memmax, todisk = terraOpts$todisk)
      terra::gdalCache(gdalCacheMB)
    },
    add = TRUE
  )
  terra::terraOptions(memmax = if (terraOpts$memmax > 0) min(terraOpts$memmax, 4) else 4)
  terra::gdalCache(min(gdalCacheMB, 512))

  ## NOTE needs to be character, not `CRS` class, for downstream use with `data.table`
  targetCRS <- LandWebUtils::LandWebCRS

  ## v10 LTHFC map, downloaded with workflowtools (googledrive direct), bypassing reproducible's Drive
  ## path, which lost service-account auth (reproducible #447): its LTHFC column and each polygon's area.
  ## The shared growth-curve fitting area is built from the same map, by the same LandWebUtils code.
  ## TODO (lakes): v10 is the wLakes layer -- LAKE_TYPE == 1 are lakes (LAKE_NAME).
  ## Decide whether to drop lakes here or carry them as a water mask downstream.
  lthfc <- LandWebUtils::landweb_lthfc(inputPath(sim), targetCRS, addBack = TRUE)

  ## 2023-09: added additional geoprocessing to LTHFC map to remove polygon fragments
  ## TODO (mergeSlivers + terra migration): replace the nearest-feature merge below
  ## with a function that merges a sliver into the polygon with the LONGEST SHARED
  ## BORDER (arcpy "Eliminate" equivalent), not the nearest feature. This whole block is still
  ## sf-based (units, st_nearest_feature, st_union, st_drop_geometry) -- migrate to
  ## terra/tidyterra; and `area` is now plain numeric m^2 from terra::expanse(), so fix the units
  ## comparison on the next line.
  ## (mergeSlivers defaults FALSE, so this is not exercised by the current spike.)
  if (isTRUE(P(sim)$mergeSlivers)) {
    smallerThanOnePixel <- (lthfc$area <=
      units::as_units((P(sim)$pixelSize)^2, "m^2"))
    # smallerThanOnePixel <- (lthfc$area <= units::as_units(1500, "ha")) ## MB LTHFC 85 fragment size

    slivers <- lthfc[smallerThanOnePixel, ]
    nonSlivers <- lthfc[!smallerThanOnePixel, ] |> subset(LTHFC > 0)

    nearest <- sf::st_nearest_feature(slivers, nonSlivers)
    lthfc_merged <- lapply(unique(nearest), function(i) {
      slivers[nearest == i, ] |>
        sf::st_union() |> ## merge multiple slivers if more than one
        sf::st_union(nonSlivers[i, ]) |> ## merge with non-slivers (i.e., update geometries)
        cbind(sf::st_drop_geometry(nonSlivers[i, ]))
    }) |>
      do.call(rbind, args = _) |>
      sf::st_as_sf() |>
      sf::st_make_valid() |>
      rbind(nonSlivers[!(seq_len(nrow(nonSlivers)) %in% nearest), ]) |> ## merge remaining nonSlivers
      rbind(subset(lthfc, LTHFC == 0)) ## add back the zero LTHFC polygons
    lthfc_merged$area <- sf::st_area(lthfc_merged) ## recalculate areas

    lthfc_clean <- LandWebUtils::polygonClean(
      lthfc_merged,
      type = "LandWeb",
      minFRI = P(sim)$minFRI
    )
  } else {
    lthfc_clean <- LandWebUtils::polygonClean(
      lthfc,
      type = "LandWeb",
      minFRI = P(sim)$minFRI
    )
  }

  ## LandWeb study area provides LTHFC (aka "fire return interval") map:
  ## 1. we want the actual LTHFC map (lthfc_clean);
  ## 2. we want the outer boundary of the entire study area (landweb_area).

  writeGpkg(sf::st_as_sf(lthfc_clean), file.path(outputPath(sim), "landweb_lthfc_clean.gpkg"))

  sim$studyAreaLandWeb <- LandWebUtils::landweb_area(lthfc_clean)

  ## study areas ---------------------------------------------------------------------------------
  ## studyAreaReporting is the study-area group's tile of the partition, supplied by the pipeline;
  ## studyArea is buffered version of studyAreaReporting to reduce edge effects in simulation;
  ## studyArea_biomassParam is used for parameter estimation in Biomass_borealDataPrep;
  ## studyAreaANPP uses ecological boundaries for getting PSP data in Biomass_speciesParameters.
  sim$studyAreaReporting <- requireTile(sim$studyAreaReporting, P(sim)$.studyAreaName)
  sim$studyAreaReporting <- sf::st_transform(sf::st_as_sf(sim$studyAreaReporting), targetCRS)

  ## The tile plus a buffer, with no convex hull.
  sim$studyArea <- LandWebUtils::landweb_buffer(sim$studyAreaReporting, P(sim)$bufferDist)
  sim$studyArea_biomassParam <- LandWebUtils::landweb_buffer(
    sim$studyAreaReporting,
    P(sim)$bufferDistLarge
  )
  ## studyAreaANPP: the ecological units (anppEcoLevel) touching the study area. Ecoregions hold too
  ## few NFI plots; ecozones give more species a growth curve of their own than ecoprovinces do.
  sim$studyAreaANPP <- LandWebUtils::landweb_anpp_area(
    sim$studyArea,
    ecoLevel = P(sim)$anppEcoLevel,
    destinationPath = mod$dPath
  )

  ## save study area maps to file
  studyAreaDir <- file.path(inputPath(sim), "studyAreas") |> fs::dir_create()
  writeGpkg(sim$studyAreaReporting, file.path(studyAreaDir, paste0(P(sim)$.studyAreaName, ".gpkg")))

  f_gg_studyAreas <- file.path(figurePath(sim), "studyAreas.png")
  gg_studyAreas <- ggplot() +
    geom_sf(data = sim$studyAreaANPP, fill = "gray") +
    geom_sf(
      data = sim$studyArea_biomassParam,
      fill = "lightblue",
      alpha = 0.3
    ) +
    geom_sf(data = sim$studyArea, fill = "violet", alpha = 0.3) +
    geom_sf(data = sim$studyAreaReporting, fill = "darkblue", alpha = 0.3)

  ggsave(f_gg_studyAreas, gg_studyAreas, device = ragg::agg_png)
  sim <- registerOutputs(f_gg_studyAreas)

  ## LCC / rasterToMatch -------------------------------------------------------------------------
  ## SCANFI is a restricted Drive dataset the landweb service account CAN read
  ## (reproducible uses the SA when GOOGLEDRIVE_AUTH -> SA JSON, set in LandWeb.Renviron).
  ##
  ## BYPASS LandR::prepInputs_SCANFI_LCC_FAO: its FAO step -- prepInputs(fao, to = lcc) --
  ## makes reproducible reproject the WHOLE 840 MB Canada-wide FAO (>50 min) instead of
  ## cropping first. Keep its (fast) SCANFI LCC load, align the FAO windowed (~2 s), then
  ## relabel the forest land that is not treed in `dataYear` as 240, with LandR's rules as of
  ## LandR#228 and #251 (see below).
  ## TODO: move into a LandWebUtils helper (e.g. prepInputs_SCANFI_LCC_FAO_fast).
  ## download only (SCANFI via SA/GOOGLEDRIVE_AUTH, FAO via http), then crop both layers
  ## windowed ourselves. The FAO MUST be windowed before reprojecting or reproducible warps
  ## the whole ~840 MB Canada-wide raster (>50 min); see LandR::prepInputs_SCANFI_LCC_FAO.
  ## SCANFI LCC cropped the same way for consistency/speed.
  ## Drive ids of SCANFI v2 land cover in Canada LCC codes, by year (the same ids as LandR's
  ## SCANFI mirror manifest). `dataYear` picks the year the land cover is from; the forest-land
  ## years are below. Every year is on one 30 m grid, so a crop aligns them.
  scanfiLCCIds <- c(
    "1985" = "1iAEEpkVofQBggIJaxwXKcKADU3zka7Wh",
    "1995" = "15pvm2h9X6dreC9rKuC3oxr4c3hHsYRkI",
    "2005" = "1eKNGWrwGEFRFOK2TLVXldfd8hB3OsbSG",
    "2015" = "1olWPzlM2SfMC8Fq_uXslJfYIINAd4wGP",
    "2020" = "1EGp7LUA7cXMR6KpXDmu617xsjwGM6aIx",
    "2025" = "1eb1zEWC3VRycA_aRzTB2ODhWDLZis-YG"
  )
  scanfiLCCFile <- function(y) {
    paste0("SCANFI_att_nfiLandcover_CanadaLCCclassCodes_", y, "_v2_20260119.tif")
  }
  lccYear <- as.character(P(sim)$dataYear)
  if (!lccYear %in% names(scanfiLCCIds)) {
    stop(
      "`dataYear` must be one of ", paste(names(scanfiLCCIds), collapse = ", "),
      " (the SCANFI v2 land-cover years this module has Drive ids for), not ", P(sim)$dataYear
    )
  }
  reproducible::preProcess(
    url = paste0("https://drive.google.com/file/d/", scanfiLCCIds[[lccYear]]),
    targetFile = scanfiLCCFile(lccYear),
    destinationPath = mod$dPath
  )
  ## The companions are named rather than "similar": beside a url, "similar" also makes
  ## reproducible ask the server for sidecars by name (.aux.xml, .msk, ...), and NFIS answers a
  ## missing file with an HTML page that is saved under the sidecar's name and then read by GDAL.
  ## The 2022 zip has no folder in it (2019's did), so take the path preProcess() extracted to.
  faoFile <- reproducible::preProcess(
    url = "https://opendata.nfis.org/downloads/forest_change/CA_FAO_forest_2022.zip",
    targetFile = "CA_FAO_forest_2022.tif",
    alsoExtract = c(
      "CA_FAO_forest_2022.tfw",
      "CA_FAO_forest_2022.tif.ovr",
      "CA_FAO_forest_2022.tif.vat.cpg",
      "CA_FAO_forest_2022.tif.vat.dbf"
    ),
    destinationPath = mod$dPath
  )$targetFilePath
  ## the 30 m land cover goes to temporary files (see the top of this function)
  terra::terraOptions(todisk = TRUE)
  ## study area as a SpatVector for the windowed crops below
  sa <- terra::vect(sf::st_as_sf(sim$studyArea_biomassParam))
  ## One lattice for every group (spec 5.2): the crop's extent snaps outward to multiples of
  ## `pixelSize` from the SCANFI grid's corner, so that after `aggregate()` the 240 m cells of
  ## every group coincide and neighbouring groups can be mosaicked without resampling. Cropping to
  ## the study area's own extent put each group's origin 30-210 m from the others'.
  lcc <- terra::rast(file.path(mod$dPath, scanfiLCCFile(lccYear)))
  lcc <- LandWebUtils::landweb_lattice_crop(lcc, sa, res = P(sim)$pixelSize) |>
    terra::as.int()
  ## FAO and LCC 2020 are cropped by the snapped extent, not by the study area's, so that they
  ## cover every cell of `lcc`
  latticeExtIn <- function(crs) {
    terra::as.polygons(terra::ext(lcc), crs = terra::crs(lcc)) |>
      terra::densify(interval = 5000) |>
      terra::project(crs) |>
      terra::ext()
  }
  fao <- terra::rast(faoFile)
  fao <- terra::crop(fao, latticeExtIn(terra::crs(fao))) |>
    terra::project(lcc, method = "near")
  ## Forest land, as LandR#228 decides it: ground the FAO 2022 forest layer calls forest (code 1,
  ## treed; code 2, opened by fire or harvest since 1984) or that SCANFI shows treed in any of
  ## LandR's default forest-land years (one per decade and the latest). FAO 2019 code 2 alone,
  ## the rule before, dropped every stand that had grown back by 2019.
  forestLandYears <- c("1985", "1995", "2005", "2015", "2025")
  lccYears <- lapply(forestLandYears, function(y) {
    tf <- scanfiLCCFile(y)
    reproducible::preProcess(
      url = paste0("https://drive.google.com/file/d/", scanfiLCCIds[[y]]),
      targetFile = tf,
      destinationPath = mod$dPath
    )
    out <- terra::crop(terra::rast(file.path(mod$dPath, tf)), lcc) |>
      terra::as.int()
    terra::compareGeom(out, lcc)
    out
  })
  forestLand <- LandR::forestLandMask(lccList = lccYears, faoRas = fao, faoForestCodes = c(1L, 2L))
  rm(lccYears)
  ## Canada LCC 2020 (NALCMS/CCRS) -- the CURRENT-CONDITIONS land cover, independent of SCANFI.
  ## Public datacube COG (no auth), EPSG:3979, tiled with overviews, so windowed reads are cheap.
  ## Reprojected onto the SCANFI grid: same LCC projection family but lat_0 = 0 vs 49, a constant
  ## 6,585,077 m northing shift that is NOT a whole pixel (/30 = 219502.57), so this always
  ## resamples -- `method = "near"` because the values are categorical.
  ## Guard the download: for a plain http source `preProcess()` ERRORS when the target file is
  ## already present ("already exists ... Use overwrite = TRUE?") rather than skipping the way the
  ## Drive path does. Re-downloading 2 GB every run to dodge that is not an option, so fetch once.
  ccFile <- file.path(mod$dPath, "landcover-2020-classification.tif")
  if (!file.exists(ccFile)) {
    reproducible::preProcess(
      url = paste0(
        "https://datacube-prod-data-public.s3.ca-central-1.amazonaws.com/",
        "store/land/landcover/landcover-2020-classification.tif"
      ),
      targetFile = basename(ccFile),
      destinationPath = mod$dPath
    )
  }
  cc2020 <- terra::rast(ccFile)
  cc2020 <- terra::crop(cc2020, latticeExtIn(terra::crs(cc2020))) |>
    terra::project(lcc, method = "near") |>
    terra::as.int()

  ## Forest land without trees in `dataYear` becomes 240 (disturbed). Water (20), snow/ice (31) and
  ## 0 (no data) keep their class, as in LandR#251: a lake or a glacier is not forest without trees.
  ## Nor does land LCC 2020 calls cropland (15) become 240: land cleared for farming since 1985 is
  ## treed in an earlier SCANFI year, but it is no longer forest land. LandR excludes cropland only
  ## where its land cover names it (SCANFI v3); SCANFI v2 has no cropland class. On
  ## WesternAlbertaUpland this keeps 37,950 pixels (about 219,000 ha) of cropland out of the forest.
  LCClarge <- terra::lapp(
    c(lcc, forestLand, cc2020),
    usenames = FALSE,
    fun = function(LCC, FL, CC) {
      LCC[FL == 1 & !is.na(LCC) & !LCC %in% c(0, 20, 31, 81, 210, 220, 230) & !CC %in% 15L] <- 240L
      LCC
    }
  )
  terra::terraOptions(todisk = terraOpts$todisk)

  if (P(sim)$pixelSize != 30) {
    stopifnot(P(sim)$pixelSize %in% c(240, 120, 90))
    aggFact <- as.integer(P(sim)$pixelSize / 30)
    LCClarge <- terra::aggregate(LCClarge, fact = aggFact, fun = "modal")
    ## MUST use the same fact/fun as LCClarge: the NRV envelope (from the simulated landscape)
    ## and the current-condition marker (from this layer) have to share one grid.
    cc2020 <- terra::aggregate(cc2020, fact = aggFact, fun = "modal")
  }
  LCClarge <- terra::as.int(LCClarge)
  cc2020 <- terra::as.int(cc2020)

  sim$rasterToMatch_biomassParam <- LCClarge
  sim$rasterToMatch <- terra::crop(
    LCClarge,
    terra::vect(sim$studyArea),
    mask = TRUE
  )
  sim$rasterToMatchReporting <- terra::crop(
    LCClarge,
    terra::vect(sim$studyAreaReporting),
    mask = TRUE
  )

  if (FALSE) {
    terra::plot(sim$rasterToMatchReporting)

    terra::plot(sim$rasterToMatch)
    terra::plot(terra::vect(sim$studyAreaReporting), add = TRUE)

    terra::plot(sim$rasterToMatch_biomassParam)
    terra::plot(terra::vect(sim$studyArea), add = TRUE)
    terra::plot(terra::vect(sim$studyAreaReporting), add = TRUE)
  }

  ## Current Conditions --------------------------------------------------------------------------

  ## Current-conditions land cover = Canada LCC 2020, NOT SCANFI. Using SCANFI here would be
  ## circular: it is already the LCC that drives the simulation. The two are methodologically
  ## independent (NFI photo-plot training vs unsupervised clustering + expert interpretation;
  ## kNN imputation vs per-tile random forest; CFS vs CCRS) -- see report 06.
  ##
  ## TWO layers are kept, deliberately:
  ##   sim$LandTypeCC           -- feeds the overlay; urban is sent to 99 and reclassified to the
  ##                               nearest type, approximating the PRE-INDUSTRIAL state we simulate.
  ##   sim$LandTypeCC_reporting -- urban RETAINED; the current-condition reference for reporting,
  ##                               so "where the landscape sits now" reflects the actual landscape.
  ## Feeding one layer to both would count imputed forest as real current forest.
  ##
  ## NB LandTypeCC keeps NATIVE LCC 2020 codes (1-19); it is not remapped to v2's 0-5 scheme.
  ## The semantics are carried by remapDT below instead.
  sim$LandTypeCC <- cc2020
  sim$LandTypeCC_reporting <- cc2020

  ## NOTE: LCC 2020 carries no age. The current-condition age comes from fRI's composite below,
  ## deliberately NOT from SCANFI. Unchanged by this switch.

  ## Non-Tree pixels -----------------------------------------------------------------------------
  ## Canada LCC 2020 (NALCMS level-II) classes, and the v2 CC class each stands in for:
  ##   1, 2, 5, 6   forest (needleleaf / taiga / broadleaf / mixed)  <- v2 CC 0-2 (tree)
  ##   8, 10-13     shrubland / grassland / lichen-moss              <- v2 CC 3 (no veg dynamics,
  ##   14           wetland                                             but burns)
  ##   15           cropland                                         <- v2 CC 5 (grassland for fire)
  ##   16, 18, 19   barren / water / snow-ice                        <- v2 CC 4 (dropped)
  ##   17           urban                                            <- NO v2 equivalent (see below)
  ## The class groups are defined once, in `LandWebUtils::lcc2020_classes()`, so the remap (which
  ## the flammability map follows) and the age check below cannot drift apart.
  lccCC <- LandWebUtils::lcc2020_classes()
  treeClassesCC <- lccCC$forest
  ## Urban has no v2 counterpart: v2's CC layer had no urban class at all. It is sent to 99 so
  ## convertUnwantedLCC() imputes the nearest type -- the correct PRE-INDUSTRIAL treatment, since
  ## that land was forest. Measured footprint is small: 0.15% of the FMA reporting area at 240 m
  ## (0.50% at 30 m; modal aggregation suppresses it 3.4x), max 1.44% in any one FMA.
  treePixelsCCTF <- sim$LandTypeCC[] %in% treeClassesCC
  LandTypeCCNA <- is.na(sim$LandTypeCC[])
  noDataPixelsCC <- LandTypeCCNA | (sim$LandTypeCC[] == 15L) ## cropland == v2's "no data" class 5
  treePixelsCC <- which(treePixelsCCTF)

  ## LCC map codes:
  ##  20 = water
  ##  30 = snow_ice, rock_rubble, exposed_barren_land
  ##  40 = bryoids
  ##  50 = shrubs
  ##  80 = wetland
  ##  81 = wetland-treed
  ##  100 = herbs
  ##  210 = coniferous
  ##  220 = broadleaf
  ##  230 = mixedwood
  ##  240 = recently disturbed
  uniqueLCCClasses <- na.omit(unique(LCClarge[]))
  nontreeClassesLCC <- sort(uniqueLCCClasses[
    !uniqueLCCClasses %in% P(sim)$treeClassesLCC
  ])

  ## for each LCC + CC class combo, define which LCC code should be used:
  ## setting a pixel to NA will omit it entirely (i.e., non-vegetated)
  ## CC does NOT override LCC's forest determination -- SCANFI still drives forest extent. Rule
  ## order matters (later rules overwrite earlier ones); the rules and their rationale are documented
  ## and tested in `LandWebUtils::lcc2020_remap_table()`, which reproduces v2's ordering verbatim.
  remapDT <- LandWebUtils::lcc2020_remap_table(
    lccClasses = uniqueLCCClasses,
    ccClasses = sim$LandTypeCC[],
    treeClassesToReplace = P(sim)$treeClassesToReplace,
    classes = lccCC
  )

  ## LandTypeCC now carries real data (Canada LCC 2020), so the all-NA workaround that forced an
  ## all-"5" filler is no longer needed (it existed because overlayLCCs cannot digest an all-NA
  ## CC layer: its internal pixelIndex join fails on logical vs integer columns).
  ## Only where SCANFI has a class: SCANFI is masked to the study area but LCC 2020 is only cropped,
  ## and the remap sends a pixel with no SCANFI class and LCC 2020 forest or urban to 99.
  ## overlayLCCs() never re-imputes a pixel with no class of its own, so those stayed 99 (957,299
  ## pixels outside the WesternAlbertaUpland polygon, 1,683 on its edge), and Biomass_borealDataPrep
  ## skips its site and composition step when rstLCC holds a code it does not know.
  LandTypeCCfiller <- terra::mask(sim$LandTypeCC, LCClarge)
  ## the pixels with land cover before the overlay, which may make some of them non-vegetated (NA)
  hasLandCover <- !is.na(terra::values(LCClarge, mat = FALSE))
  message("Overlaying land cover maps...")
  LCClarge <- overlayLCCs(
    LCCs = list(CC = LandTypeCCfiller, LCC = LCClarge),
    forestedList = list(CC = treeClassesCC, LCC = P(sim)$treeClassesLCC),
    outputLayer = "LCC",
    remapTable = remapDT,
    ## `convertUnwantedLCC()` draws each replaced pixel's new class from the surrounding pixels
    ## that are NOT in `classesToReplace` -- so membership here is also what excludes a class from
    ## the DONOR pool. `30` is included deliberately: SCANFI conflates urban into its `30`
    ## (rock/barren) code, so leaving it available let urban pixels be "reclassified" straight back
    ## to another urban pixel's code, perpetuating the industrial footprint this step exists to
    ## remove (37% of urban landed on `30` before this change).
    ##
    ## This is surgical rather than broad: every pixel LCC 2020 calls barren, water or snow/ice
    ## (`CC %in% c(16, 18, 19)`) is sent to NA (non-vegetated) by `remapDT` above, unless it is
    ## forest land without trees (240), and is untouched here. Before LandR 1.2.0.9061 overlayLCCs()
    ## dropped the remap's NAs and kept SCANFI's class, so SCANFI forest on LCC 2020 water or barren
    ## stayed forest. The only `30`s that survive to this point are pixels SCANFI reads as barren
    ## while LCC 2020 calls them vegetated or cropland, i.e. roads/clearings/industrial disturbance.
    ## Those are exactly what should be reclassified, not donated from.
    classesToReplace = c(P(sim)$treeClassesToReplace, 99L, 30L),
    availableERC_by_Sp = NULL
  ) |>
    Cache()
  message("...done.")

  treePixelsLCC <- which(LCClarge[] %in% P(sim)$treeClassesLCC)
  ## the pixels the overlay made non-vegetated (NA) are not trees either; before LandR 1.2.0.9061
  ## they kept their SCANFI class, mostly water (20) or rock (30), so this list caught them
  nonTreePixels <- which(LCClarge[] %in% nontreeClassesLCC | (hasLandCover & is.na(LCClarge[])))

  sim$nonTreePixels <- nonTreePixels

  ## Update rasterToMatch layer with all trees
  sim$rasterToMatch_biomassParam[sim$nonTreePixels] <- NA
  sim$rasterToMatch <- postProcess(
    sim$rasterToMatch_biomassParam,
    to = sim$studyArea,
    filename2 = NULL
  )

  ## The reporting CC layer is compared cell-for-cell with the simulation's year-0 maps, which are
  ## on the rasterToMatch grid; built above on the larger biomassParam grid (which the overlay
  ## needs), it failed NRV_summary's compareGeom() and the urban correction was skipped. Same cell
  ## grid, so cropping to the extent is exact; no mask, so no LCC 2020 value is lost.
  sim$LandTypeCC_reporting <- terra::crop(sim$LandTypeCC_reporting, sim$rasterToMatch)

  ## Age from Current Conditions -----------------------------------------------------------------
  ## fRI Research's composite (November 2026, `ForestAgein2025_November_v2Fixed.zip`), built in
  ## ArcGIS in three steps on the SCANFI v2 30 m grid:
  ##   1. the youngest of three inventory ages: AB AVIE and AB Crown AVI (2025 - ORIGIN), and BC
  ##      VRI R1 2025 `PROJ_AGE_1` (already projected to 2025-12-31). The VRI is clipped to the
  ##      LandWeb area rather than to BC, and it also covers Banff and Jasper, which the AVI does
  ##      not;
  ##   2. NTEMS 2022 forest age + 3 wherever no inventory has an age;
  ##   3. the CanLAD v1.1 age wherever it is younger: 2025 minus the latest year of class 1 (fire),
  ##      2 (harvest) or 5 (defoliation, then harvest) over the 41 annual maps, 1985-2025.
  ## Checked per pixel on delivery (2026-11-26): every 2025 CanLAD event is age 0, no pixel is older
  ## than its CanLAD disturbance, and BC equals `PROJ_AGE_1` on 99.8% of the undisturbed polygons
  ## sampled. NoData is 65535.
  ##
  ## The August 2026 delivery (`age_in2025`) had no step 2, reset age at every CanLAD class
  ## (defoliation and partial disturbance included), and added the years since the photo to BC ages
  ## twice (about +20 years). Outside AB/BC no pixel was older than 40 years (CanLAD's window) and
  ## 78-100% had no age, which is why this module gained its own NTEMS fill (below).

  ## Age map -------------------------------------------------------------------------------------

  ## Fetched via the authenticated googledrive API (`workflowtools::drive_download_once`): a
  ## reproducible Drive download of a large restricted file returns an unauthenticated sign-in
  ## HTML page, because the SA token works for the googledrive API but not for reproducible's
  ## content download. `drive_download_once()` skips a file already on disk, so each Drive id gets
  ## its own directory and a re-delivery cannot be shadowed by the previous zip. The raster is found
  ## by name: deliveries have put it at the zip root and in a subdirectory, as `age_in2025.tif` and
  ## `forest_age_in2025.tif`.
  ccAgeDir <- file.path(inputPath(sim), "age2025", P(sim)$ccAgeDriveId) |> fs::dir_create()
  ccAgeZip <- file.path(ccAgeDir, "ccAge.zip")
  workflowtools::drive_download_once(googledrive::as_id(P(sim)$ccAgeDriveId), ccAgeZip)
  workflowtools::archive_extract_once(ccAgeZip, dir = ccAgeDir)
  ccAgeTif <- list.files(
    ccAgeDir,
    "^(forest_)?age_in2025[.]tif$",
    recursive = TRUE,
    full.names = TRUE
  )
  if (length(ccAgeTif) != 1L) {
    stop(
      "Expected one `age_in2025.tif` or `forest_age_in2025.tif` in the zip with Drive id '",
      P(sim)$ccAgeDriveId, "'; found ", length(ccAgeTif), ".",
      call. = FALSE
    )
  }
  ccAgeFile <- terra::rast(ccAgeTif)
  ## `near` below needs the 30 m cells on the SCANFI 30 m grid, in LandWebCRS, or it would shift
  ## every age without a sign of it. The header of the delivered file is enough to check.
  checkCcAgeGrid(ccAgeFile, basename(ccAgeTif))
  ccAge <- ccAgeFile

  ## FILL, not MINIMUM: fRI's composite stays authoritative wherever it has a value, and the fill
  ## only supplies pixels it left empty. The composite covers only the LandWeb area (its bounding
  ## box), so the fill matters on the part of the 50 km buffer (`studyArea_biomassParam`) beyond
  ## it; `cc_age_composite()` extends the composite over the whole buffer so the fill reaches it
  ## (LandWebUtils 1.1.1.9007; before, it stopped at the composite's edge). Measured
  ## 2026-11-26, it ages forest in 9 of the 18 groups (BigTroutLake from 59.5% of forest with no age
  ## to 1.7%, WesternContinentalRanges from 39.9% to 2.2%) and adds nothing in the other 9. The
  ## fill is age-at-`ntemsAgeYear`, aged forward to 2025 as fRI's own NTEMS step is; omitting that
  ## would put a step discontinuity where the two meet. The mechanics -- cropping first (the
  ## composite alone is 6.5e9 cells), clearing both NoData sentinels (65535, cleared explicitly
  ## rather than trusted to the file's tag; NTEMS 255 = non-treed), and reprojecting the fill,
  ## which is NOT co-registered with the composite -- live in `LandWebUtils::cc_age_composite()`,
  ## where each is tested.
  ##
  ## NTEMS is the fill, as it is fRI's step 2: national, and unlike CanLAD it is not censored at
  ## 1985 -- it derives age
  ## three ways (Landsat disturbance 1985+, spectral recovery back to 1965, and allometric
  ## imputation from inverted site-index equations plus structure/productivity for stands showing
  ## neither), so it can age the old forest CanLAD structurally cannot. It is also the SAME source
  ## SBFI's own age is built from, by the same published method (Maltman et al. 2023), so pairing
  ## it with fRI's SBFI-derived species percent outside AB/BC is internally consistent rather than
  ## a mix of methodologies.

  saVect <- terra::vect(sf::st_as_sf(sim$studyArea_biomassParam))

  ## DELIBERATELY NOT SCANFI. Two independent reasons:
  ##
  ## (1) CIRCULARITY. `Biomass_borealDataPrep` already uses SCANFI: absent a supplied `standAgeMap`
  ##     it builds one from the "SCANFI-derived data product for 2020" via
  ##     `LandR::prepInputsStandAgeMap()` with NTEMS fire/harvest adjustments. A SCANFI-based
  ##     current condition would therefore restate the model's own age assumption rather than
  ##     observe against it, and the NRV comparison -- current condition vs simulated envelope --
  ##     is exactly where that circularity would do damage.
  ##
  ## (2) IT IS EMPIRICALLY WRONG OUTSIDE ALBERTA. Tested against the fire regime itself
  ##     (equilibrium Poisson, `P(age >= 120) = exp(-120 / FRI)`, area-weighted over LTHFC v10 --
  ##     independent of every age product). %Old = percent of treed pixels at age >= 120. Measured
  ##     2026-09 on the August delivery (`age_in2025`); re-measure on the November composite before
  ##     citing its column, since that layer no longer resets age at defoliation and its BC ages are
  ##     about 20 years younger:
  ##
  ##       group                  FRI   expected   age_in2025   NTEMS   SBFI   SCANFI
  ##       PeaceLowland          48.7        8.6         18.9     6.4      -        -
  ##       LakeoftheWoods        70.0       18.0            -       -    19.7       -
  ##       LacSeulUpland         70.0       18.0          0.0    28.0    28.1      1.3
  ##       ChurchillRiverUpland  73.3       19.4          0.0     9.6      -        -
  ##       BigTroutLake          74.9       20.2            -       -    22.9       -
  ##       SlaveRiverLowland     75.0       20.2            -       -    25.6      0.2
  ##       ClearHillsUpland      80.5       20.7         33.3    18.9      -        -
  ##       WesternAlbertaUpland  82.3       22.9         32.9    18.2    14.0     17.7
  ##
  ##     SCANFI is 14-100x too low outside AB, and both its variants (`_age_median_v2`,
  ##     `_att_age_S_v1_1`) agree with each other, so that is a product-level bias rather than a
  ##     median-vs-mean artefact. NTEMS and SBFI both track the expectation -- and in LacSeulUpland
  ##     they agree to within 0.1 (28.0 vs 28.1), which is about as direct a confirmation as we can
  ##     get that SBFI's stand age IS this product, summarised to polygons.
  ##
  ##     The three AB/BC groups are the informative ones, because only there do `age_in2025` and
  ##     NTEMS both have values. NTEMS sits at 0.74-0.91 of expectation across FRIs from 49 to 82 --
  ##     consistently just below, which is what harvest in a managed landscape should do --
  ##     while `age_in2025` sits at 1.44-2.20x ABOVE it, which harvest cannot explain. So where the
  ##     two disagree (and they do: rho = 0.20-0.35 per pixel, NTEMS median 65-75 vs 95), it is
  ##     NOT the case that the fill is degrading good inventory. They are two measurement systems --
  ##     photo-interpreted stand age vs satellite-modelled age -- and the independent yardstick sits
  ##     between them, nearer NTEMS. Inventory age is nonetheless kept authoritative where it
  ##     exists,
  ##     because switching source WITHIN a study area would be worse than a bias at its edge.
  ##
  ## LIMITATION, worth knowing before reading any old-seral result outside AB/BC: 100% of NTEMS's
  ## Old signal is ALLOMETRIC. Broken down by the companion `_approach` raster, the disturbance and
  ## recovery approaches contribute 0.0% Old in every group tested, and allometric 6.8-33.0%. That
  ## is structural rather than incidental -- disturbance detection reaches only 1985 (~40 yr) and
  ## recovery only 1965 (~60 yr), so neither can EVER produce a 120-year stand. Allometric covers
  ## 77-93% of treed pixels here (78.3% nationally). Old-seral area outside AB/BC is therefore
  ## MODELLED, not observed, and rests on the one component carrying the 150-year cap. There is no
  ## independent alternative: SBFI's old forest is this same model summarised, and SCANFI's is
  ## 14-100x too low. Document it; it is not a reason to switch source.
  ##
  ## ChurchillRiverUpland is the one group that does not fit (9.6% Old vs 19.4% expected, 0.49x;
  ## its allometric pixels give 12.4% against 20-33% elsewhere). Checked whether its detected
  ## disturbance rate accounts for it -- it does not generalise: disturbance-share/expectation runs
  ## 0.13-0.55 across groups with no correspondence to the old-share ratios. Left unexplained
  ## deliberately rather than rationalised; flag the group when reporting it.

  ## 151 means '>150' (NTEMS stops resolving age there) and is kept as-is: it is already past the
  ## 120-year Old cutoff, so the cap cannot change any seral-stage assignment.
  useNtems <- !is.na(P(sim)$ntemsAgeFile)
  terra::terraOptions(todisk = TRUE) ## the 30 m ages go to temporary files
  ccAge <- LandWebUtils::cc_age_composite(
    base = ccAge,
    studyArea = saVect,
    fill = if (useNtems) terra::rast(file.path(inputPath(sim), P(sim)$ntemsAgeFile)),
    fillYear = if (useNtems) P(sim)$ntemsAgeYear,
    epoch = 2025L,
    baseNAflag = 65535,
    fillNAflag = 255
  )

  ## Fail loudly rather than initialise a landscape we know is wrong.
  ##
  ## The measure is the percent of FOREST with no age. Forest is LCC 2020 (`treeClassesCC`),
  ## independent of both age sources and deliberately NOT SCANFI. Why neither the raster, the whole
  ## study area, nor a coarser grid can be the denominator -- each was tried and each silently
  ## mis-measured -- is documented and regression-tested in `LandWebUtils::cc_age_pct_missing()`.
  ## Measured 2026-11-26 on the November composite (percent of forest with no age; the other 12
  ## groups are at most 5.2% filled):
  ##
  ##   group                      unfilled   filled
  ##   BigTroutLake                   59.5      1.7
  ##   WesternContinentalRanges       39.9      2.2
  ##   InterlakePlain                 29.3     29.3
  ##   SlaveRiverLowland              20.4     20.4
  ##   MidBorealLowland               14.8     14.8
  ##   ChurchillRiverUpland           10.7     10.7
  ##
  ## Unfilled, BigTroutLake, WesternContinentalRanges and LakeoftheWoods (26.5%) stop, because
  ## their 50 km buffers reach well beyond the LandWeb area. Filled, every group but
  ## InterlakePlain passes the default limit of 25%. LandWeb raises the limit for a group whose gap
  ## is near or over it: each group's limit comes from its own measured gap, set by the pipeline
  ## (`_targets.R`, `cc_age_max_missing`).
  ##
  ## NOTE The gaps left after filling are real, not denominator artefacts. In ChurchillRiverUpland
  ## and MidBorealLowland, and half of InterlakePlain's, they are forest in LCC 2020 that NTEMS
  ## calls wetland or herbs and CanLAD never saw disturbed; the other half of InterlakePlain's is
  ## Prairies aspen outside the NTEMS map. SlaveRiverLowland's has not been broken down.
  ## ChurchillRiverUpland's NTEMS Old share is also half the FRI expectation; that the two share a
  ## cause is plausible but untested. Flag these groups when reporting them.
  pctMissing <- LandWebUtils::cc_age_pct_missing(
    age = ccAge,
    studyArea = saVect,
    landcover = terra::rast(ccFile),
    forestClasses = treeClassesCC
  )
  message(sprintf("%.2f%% of forest (LCC 2020) has no current-condition stand age", pctMissing))
  if (pctMissing > P(sim)$ccAgeMaxMissing) {
    stop(
      sprintf(
        paste(
          "%.1f%% of forest (LCC 2020) has no current-condition stand age for '%s'",
          "(limit %.1f%%). %s"
        ),
        pctMissing, P(sim)$.studyAreaName, P(sim)$ccAgeMaxMissing,
        if (useNtems) {
          paste(
            "The NTEMS fill is on, so this is forest that neither fRI's composite nor NTEMS ages.",
            "Find out where it is before raising `ccAgeMaxMissing` for this area."
          )
        } else {
          paste(
            "fRI's composite covers only the LandWeb area, so the rest of `studyArea_biomassParam`",
            "has no age. Supply `ntemsAgeFile` -- NTEMS is national and its age structure matches",
            "the fire-return interval, which SCANFI's does not (14-100x too low outside AB)."
          )
        }
      ),
      call. = FALSE
    )
  }

  terra::terraOptions(todisk = terraOpts$todisk)

  ## 30 m -> the biomass-parameter grid, taking the age of one 30 m pixel per 240 m cell
  ## (`near`). User's decision, 2026-12-10. `average` blends the 8 x 8 block of 30 m cells under a
  ## coarse cell, so a cell's age matches none of its 30 m cells; `near` takes one real 30 m age.
  ## In the December 2026 review, `average` cut the share aged 120 or more several-fold where ages
  ## come from NTEMS (Churchill River 5.7% to 1.3%, Mid-Boreal Lowland 6.2% to 0.7%); it is not a
  ## general effect, and an inventory-sourced BC square showed no drop. A cell whose sampled
  ## pixel has no age stays NA, and Biomass_borealDataPrep imputes it (`imputeBadAgeModel`,
  ## through `LandR::makeAndCleanInitialCohortData()`); it is not filled here from its
  ## neighbours. The 30 m grid is checked where the file is read.
  standAgeMap <- terra::project(ccAge, sim$rasterToMatch_biomassParam, method = "near") |>
    terra::mask(sim$rasterToMatch_biomassParam)

  ## `CC_TSF` is the same surface with non-treed pixels dropped. NOTE: in the v3 `targets`
  ## pipeline dataPrep consumes `standAgeMap`, NOT `CC_TSF` (`_targets.R`, dataPrep `sim_objects`);
  ## `CC_TSF` is consumed only by the legacy v2 orchestration (`00-main.R`), which passes it AS
  ## `standAgeMap`. Both therefore now resolve to the same composite.
  CC_TSF <- standAgeMap
  CC_TSF[sim$nonTreePixels] <- NA
  attr(CC_TSF, "imputedPixID") <- integer(0) ## TODO: reassess whether overlay counts as imputation

  ## Flammability and Fire Return Interval rasters -----------------------------------------------

  ## Flammability comes from the overlaid land cover the simulated forest comes from, as in the
  ## LandR modules (scfm and fireSense call defineFlammable() on the land cover that
  ## Biomass_borealDataPrep reads), so a forest pixel cannot be non-flammable. It used to come from
  ## LCC 2020 alone: the pixels SCANFI calls forest and LCC 2020 water or barren (0.8% of the
  ## WesternAlbertaUpland forest) had cohorts but never burned. Every vegetated class burns --
  ## forest, shrubs, herbs and bryoids, as LCC 2020's shrub, grass, lichen-moss and wetland classes
  ## (v2's CC class 3) did. The overlay makes LCC 2020 barren, water and snow/ice NA
  ## (non-vegetated); water (20), rock (30), snow/ice (31) and no data (0) cover the pixels it
  ## leaves with those codes. Non-vegetated pixels are 0, so NA remains only outside the land cover.
  flammableMap <- defineFlammable(
    LCClarge,
    nonFlammClasses = c(0L, 20L, 30L, 31L),
    mask = NULL,
    filename2 = NULL
  ) |>
    terra::as.int()
  flammableMap[which(hasLandCover & is.na(terra::values(LCClarge, mat = FALSE)))] <- 0L
  if (!all(terra::values(flammableMap, mat = FALSE)[treePixelsLCC] %in% 1L)) {
    stop("LandWeb_preamble: some forest pixels are not flammable.", call. = FALSE)
  }
  sim$flammableMap <- flammableMap |>
    terra::crop(sim$rasterToMatch) ## ensure it matches studyArea

  ## fireReturnInterval needs to be masked by flammableMap
  rstFireReturnInterval <- terra::rasterize(
    x = lthfc_clean, ## already a SpatVector (tidyterra); terra::vect() has no SpatVector method
    y = sim$rasterToMatch,
    field = "fireReturnInterval",
    wopt = list(datatype = "INT1U")
  ) |>
    terra::as.int() |>
    terra::classify(matrix(c(0, NA_integer_), ncol = 2))

  if (FALSE) {
    terra::plot(rstFireReturnInterval)
  }

  sim$fireReturnInterval <- rstFireReturnInterval
  sim$LCC <- LCClarge
  sim$rstLCC <- LCClarge ## standard LandR name expected by the pipeline + Biomass modules
  sim$CC_TSF <- CC_TSF
  sim$standAgeMap <- standAgeMap ## standard LandR name (current-condition stand age)

  ## some assertions:
  testObjs <- c(
    "studyArea",
    "studyArea_biomassParam",
    "studyAreaReporting",
    "rasterToMatch",
    "rasterToMatch_biomassParam",
    "rasterToMatchReporting",
    "fireReturnInterval",
    "CC_TSF"
  )
  lapply(testObjs, function(x) {
    if (is.null(sim[[x]])) {
      stop(
        "LandWeb_preamble: ",
        paste0("sim$", x, " returned NULL."),
        call. = FALSE
      )
    }
  })

  compareGeom(sim$rasterToMatch, rstFireReturnInterval, sim$flammableMap)

  ## every 240 m output is on the shared lattice (the province mosaics built from the groups'
  ## outputs rely on it)
  latticeObjs <- c(
    "rasterToMatch",
    "rasterToMatch_biomassParam",
    "rasterToMatchReporting",
    "rstLCC",
    "standAgeMap",
    "flammableMap",
    "fireReturnInterval",
    "LandTypeCC_reporting"
  )
  offLattice <- latticeObjs[
    !vapply(
      latticeObjs,
      function(x) LandWebUtils::landweb_on_lattice(sim[[x]], P(sim)$pixelSize),
      logical(1)
    )
  ]
  if (length(offLattice)) {
    where <- vapply(
      offLattice,
      function(x) {
        sprintf(
          "%s (%s x %s m, origin xmin %s, ymax %s)",
          x,
          terra::res(sim[[x]])[[1]],
          terra::res(sim[[x]])[[2]],
          terra::xmin(sim[[x]]),
          terra::ymax(sim[[x]])
        )
      },
      character(1)
    )
    stop(
      "LandWeb_preamble: not on the shared ", P(sim)$pixelSize, " m lattice: ",
      paste(where, collapse = "; "),
      call. = FALSE
    )
  }
  ## end assertions

  return(invisible(sim))
}

InitSpecies <- function(sim) {
  ## LandWeb species, one code per species. Which run on their own is decided per study area from
  ## their cover, after the speciesData stage (`LandWebUtils::landweb_species_units()`); the rest
  ## stay in their merged groups (`LandWebGroup`).
  sim$sppEquiv <- LandWebUtils::landweb_species_sppEquiv(LandR::sppEquivalencies_CA)
  sim$sppColorVect <- LandR::sppColors(
    sim$sppEquiv,
    "LandWeb",
    newVals = "Mixed",
    palette = "Accent"
  )

  ## species parameter tables
  sim$speciesTable <- LandR::getSpeciesTable(dPath = mod$dPath) ## uses default URL

  return(invisible(sim))
}

InitLandMine <- function(sim) {
  stopifnot(P(sim)$ROStype %in% c("default", "burny"))

  ## ROS classes and values from Table 3.2 of Andison 1996
  sim$ROSTable <- LandWebUtils::landmine_ros_table()

  return(invisible(sim))
}

## The group's tile, or a stop. The tile is the pipeline's (`studyAreaTile_<group>`, from the
## approved groups table); building one here from the partition builder's proposal would give
## another tile than the approved one, and would rewrite the shared partition cache.
requireTile <- function(tile, studyAreaName) {
  if (is.null(tile)) {
    stop(
      "LandWeb_preamble: no `studyAreaReporting` was supplied for '", studyAreaName, "'. It is ",
      "the study-area group's tile, which the LandWeb pipeline passes from the target ",
      "`studyAreaTile_", studyAreaName, "`. To run the module outside the pipeline, build the ",
      "tile with `LandWebUtils::prepStudyArea(<group>, <destinationPath>, partition = ",
      "<partition>)` from the approved partition and pass it as an object: ",
      "`simInit(..., objects = list(studyAreaReporting = <tile>))`, not through `inputs =`.",
      call. = FALSE
    )
  }
  tile
}

## Write `x` to the GeoPackage `path`, in a layer named after the file. Not a shapefile: its DBF cuts
## field names to 10 characters and stores `area` (m2) as Real(24.15), which cannot hold areas of 1e8 m2
## or more. Written to a temporary file in the same directory and renamed into place, so a file an
## earlier run left half-written is replaced, never opened. Returns `path`.
writeGpkg <- function(x, path) {
  tmp <- tempfile(pattern = ".writeGpkg_", tmpdir = dirname(path), fileext = ".gpkg")
  on.exit(unlink(tmp), add = TRUE)
  sf::write_sf(x, tmp, layer = tools::file_path_sans_ext(basename(path)))
  if (!file.rename(tmp, path)) {
    stop("could not move the GeoPackage into place: ", path, call. = FALSE)
  }
  path
}

## Stop unless the age composite is in LandWebCRS, at 30 m on the SCANFI grid. `near` takes one
## 30 m age per 240 m cell, so a raster in another CRS, or with its cells off that grid, would shift
## every age without a sign of it.
checkCcAgeGrid <- function(ccAgeFile, fileName) {
  if (!terra::same.crs(ccAgeFile, LandWebUtils::LandWebCRS)) {
    stop(
      "LandWeb_preamble: the current-condition age composite `", fileName, "` is not in ",
      "LandWebCRS: its coordinate reference system is ",
      terra::crs(ccAgeFile, describe = TRUE)$name, ". Its cells could not be matched to the ",
      "SCANFI 30 m grid, and reprojecting it would resample the ages.",
      call. = FALSE
    )
  }
  if (!LandWebUtils::landweb_on_lattice(ccAgeFile, res = 30)) {
    stop(
      "LandWeb_preamble: the current-condition age composite `", fileName,
      "` is not on the SCANFI 30 m grid: its resolution is ",
      paste(terra::res(ccAgeFile), collapse = " x "), " m and its origin (xmin, ymax) is (",
      terra::xmin(ccAgeFile), ", ", terra::ymax(ccAgeFile), "), where the grid is at whole ",
      "multiples of 30 m from (",
      paste(LandWebUtils::landweb_lattice_anchor(), collapse = ", "), "). ",
      "Resampling it with `near` would shift the ages.",
      call. = FALSE
    )
  }
  invisible(TRUE)
}
