## The module's helper functions, taken from its source without running the module: the file is
## parsed and only the named function's definition is evaluated.
moduleFunction <- function(name) {
  exprs <- as.list(parse(file.path(moduleRoot, paste0(moduleName, ".R")), keep.source = FALSE))
  isDef <- vapply(
    exprs,
    function(e) is.call(e) && identical(e[[1]], as.name("<-")) && identical(e[[2]], as.name(name)),
    logical(1)
  )
  if (sum(isDef) != 1L) {
    stop("the module defines `", name, "` ", sum(isDef), " times; expected once.")
  }
  eval(exprs[[which(isDef)]][[3]], envir = globalenv())
}

test_that("without a tile the module stops, naming the pipeline target that supplies it", {
  requireTile <- moduleFunction("requireTile")
  expect_error(requireTile(NULL, "ContinentalRangesN"), "studyAreaTile_ContinentalRangesN")
  expect_error(requireTile(NULL, "ContinentalRangesN"), "objects = ")
  tile <- sf::st_sf(geometry = sf::st_sfc(sf::st_point(c(0, 0))))
  expect_identical(requireTile(tile, "ContinentalRangesN"), tile)
})

test_that("the age composite must be in LandWebCRS, on the SCANFI 30 m grid", {
  checkCcAgeGrid <- moduleFunction("checkCcAgeGrid")
  a <- LandWebUtils::landweb_lattice_anchor()
  ## 10 x 10 cells of 30 m with the upper-left corner `dx` metres right of the anchor
  mk <- function(dx = 0, crs = LandWebUtils::LandWebCRS) {
    terra::rast(
      nrows = 10, ncols = 10, crs = crs,
      xmin = a[["x"]] + dx, xmax = a[["x"]] + dx + 300, ymin = a[["y"]] - 300, ymax = a[["y"]]
    )
  }
  expect_no_error(checkCcAgeGrid(mk(), "forest_age_in2025.tif"))
  expect_error(checkCcAgeGrid(mk(dx = 15), "forest_age_in2025.tif"), "not on the SCANFI 30 m grid")
  ## the same numbers in another CRS (the LCC 2020 land cover's) name other places
  expect_error(
    checkCcAgeGrid(mk(crs = "EPSG:3979"), "forest_age_in2025.tif"),
    "coordinate reference system"
  )
})
