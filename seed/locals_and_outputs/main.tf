# Exercise: One name, used everywhere
#
# The text "homestay-dev" is built three times. Build it once, and hand it to other people.
# 1. Add a locals block with  prefix = "homestay-${var.environment}"
# 2. Use local.prefix in both resources.
# 3. Add two outputs:
#      prefix          the local value
#      report_file     the filename of local_file.report
# 4. terraform init, terraform apply, then:  terraform output -raw report_file

variable "environment" {
  type    = string
  default = "dev"
}

resource "local_file" "report" {
  filename = "out/homestay-${var.environment}-report.csv"
  content  = "city,bookings\nHanoi,3\n"
}

resource "local_file" "log" {
  filename = "out/homestay-${var.environment}.log"
  content  = "created by homestay-${var.environment}\n"
}
