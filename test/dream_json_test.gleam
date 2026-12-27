import architecture_snippets_test
import doc_snippets_test
import dream_json/guide_getting_started_test
import dream_json/guide_timestamps_test
import dream_json/json_decoders_test
import dream_json/json_encoders_test
import dream_test/coverage.{json_path, minimum_percent, show_missing}
import dream_test/reporters/bdd.{color}
import dream_test/reporters/progress
import dream_test/runner.{
  exit_on_failure, progress_reporter, results_reporters, run,
}
import readme_snippets_test
import snippets/guide_getting_started_testing
import snippets/guide_timestamps_testing

pub fn main() {
  runner.new([
    json_encoders_test.tests(),
    json_decoders_test.tests(),
    readme_snippets_test.tests(),
    doc_snippets_test.tests(),
    architecture_snippets_test.tests(),
    guide_getting_started_test.tests(),
    guide_getting_started_testing.tests(),
    guide_timestamps_test.tests(),
    guide_timestamps_testing.tests(),
  ])
  |> progress_reporter(progress.new())
  |> results_reporters([bdd.new() |> color()])
  |> runner.coverage(
    coverage.new()
    |> show_missing()
    |> minimum_percent(100.0)
    |> json_path("build/coverage/coverage.json"),
  )
  |> exit_on_failure()
  |> run()
}
