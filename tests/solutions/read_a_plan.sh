cat > answers.txt <<'E'
changed_in_place = 1
destroyed_for_good = aws_s3_object.old_export
replaced_bucket = aws_s3_bucket.lake
forced_by = bucket
safe_to_apply = no
E
