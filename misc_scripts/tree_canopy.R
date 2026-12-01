# land cover raster from NLCD
balt <- tigris::counties(state = "MD") |>
    dplyr::filter(
        NAMELSAD %in%
            c(
                "Baltimore city",
                "Baltimore County",
                "Anne Arundel County",
                "Howard County"
            )
    ) |>
    sf::st_union() |>
    sf::st_bbox() |>
    sf::st_as_sfc()


yrs <- c(2011, 2021)
purrr::walk(yrs, function(yr) {
    canopy <- FedData::get_nlcd(
        template = balt,
        label = "balt",
        year = yr,
        dataset = "canopy"
    )

    # NA encoded as 254
    terra::NAflag(canopy) <- 254

    terra::writeRaster(
        canopy,
        stringr::str_glue("assets/canopy_{yr}.tif"),
        overwrite = TRUE,
        gdal = c("COMPRESS=DEFLATE"),
        datatype = "INT1U"
    )
})
