cat > tests/naming.tftest.hcl <<'E'
run "names_the_dev_bucket" {
  command = plan

  variables {
    environment = "dev"
  }

  assert {
    condition     = output.bucket_name == "homestay-lake-dev"
    error_message = "The dev bucket has the wrong name."
  }
}

run "refuses_a_typo" {
  command = plan

  variables {
    environment = "prd"
  }

  expect_failures = [var.environment]
}
E
terraform init
terraform test
