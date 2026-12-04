test_that("nc_global_attributes reads NetCDF-3 and NetCDF-4 files", {
  skip_if_not_installed("RNetCDF")
  for (format in c("classic", "netcdf4")) {
    f <- withr::local_tempfile(fileext = ".nc")
    nc <- RNetCDF::create.nc(f, format = format)
    RNetCDF::att.put.nc(nc, "NC_GLOBAL", "title", "NC_CHAR", "test")
    RNetCDF::att.put.nc(nc, "NC_GLOBAL", "range", "NC_DOUBLE", c(1.0, 2.0))
    RNetCDF::close.nc(nc)
    expect_identical(nc_global_attributes(f), c("title=test", "range=1, 2"))
  }

  bad <- withr::local_tempfile(fileext = ".nc", lines = "not netcdf")
  expect_error(nc_global_attributes(bad), "not a valid NetCDF")
})
