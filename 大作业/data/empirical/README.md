# Callaway and Sant'Anna `mpdta` data

- Paper: Callaway, B., & Sant'Anna, P. H. C. (2021), *Difference-in-Differences with Multiple Time Periods*.
- Official package documentation: <https://bcallaway11.github.io/did/reference/mpdta.html>
- Original package data: <https://raw.githubusercontent.com/bcallaway11/did/master/data/mpdta.rda>
- Preparation command: `python code/prepare_mpdta.py`

Files:

- `mpdta.rda`: original object from the authors' `did` package.
- `mpdta.csv`: portable converted data.
- `mpdta.dta`: Stata-ready converted data.
- `mpdta_metadata.json`: source and validation summary.

The data contain 500 U.S. counties observed from 2003 to 2007. The outcome is log teen employment (`lemp`), and `first_treat` records the first year that the county's state raised its minimum wage; zero denotes counties remaining at the federal minimum wage throughout the sample.
