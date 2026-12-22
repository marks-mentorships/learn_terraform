# Exercise: Write a test
#
# The configuration is in ../main.tf. Do not change it.
# 1. Below, write two run blocks. Both need  command = plan  and a variables block.
#      run "names_the_dev_bucket"    environment = "dev"
#          an assert block: output.bucket_name must equal "homestay-lake-dev"
#      run "refuses_a_typo"          environment = "prd"
#          expect_failures = [var.environment]
# 2. In the folder above this one:  terraform init, then  terraform test
#    It must say: Success! 2 passed, 0 failed.
# The check also runs your tests on two broken copies of main.tf. They must fail there.

