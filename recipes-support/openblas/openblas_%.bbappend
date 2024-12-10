# The OpenBLAS recipe in meta-python-ai layer has its default configuration carried over from meta-scikit-learn. But it
# is not enough to satisfy the python3-scipy recipe. To allow python3-scipy build and work, this PACKAGECONFIG are must.
PACKAGECONFIG = "lapack cblas affinity dynarch"
