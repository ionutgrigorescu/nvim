; extends
; Outline (aerial) for YAML, on top of aerial's own query: a list item whose
; first key has a one-line value is shown as "key: value", e.g. Azure
; Pipelines "stage: publish", "job: build", "task: Bash@3"; GitHub Actions
; "uses: actions/checkout@v4". Items starting with "name:" are already shown
; by aerial (as the name alone).
(block_sequence_item
  (block_node
    (block_mapping
      .
      (block_mapping_pair
        key: (flow_node) @_key
        value: (flow_node)) @name))
  (#not-eq? @_key "name")
  (#set! "kind" "Module")) @symbol
