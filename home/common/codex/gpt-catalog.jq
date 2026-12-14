def with_context:
  .context_window = 1000000
  | .max_context_window = 1000000;

def astra:
  if any(.models[]; .slug == "gpt-6.3-astra") then
    .models[] | select(.slug == "gpt-6.3-astra")
  # The bundled catalog lacks gpt-6.3-astra, so derive it from the newest astra
  # entry it does ship. When a newer astra release is bundled (e.g. gpt-6.4-astra),
  # point the check, select and rename below at that release.
  elif any(.models[]; .slug == "gpt-6.2-astra") then
    .models[]
    | select(.slug == "gpt-6.2-astra")
    | .slug = "gpt-6.3-astra"
    | .display_name = "GPT-6.3-Astra"
  else
    error("the bundled codex catalog has no gpt-6.2-astra entry to build gpt-6.3-astra from")
  end;

{
  models: [
    (astra | .default_reasoning_level = "high" | with_context),
    (
      .models[]
      | select(.slug == "gpt-6.1-sol")
      | .default_reasoning_level = "xhigh"
      | with_context
    )
  ]
}
