{{/* renders the template <path> unless manifests.<key> is false or a dict
     with enabled: false, and applies manifests.<key>.patch to it if it is
     set */}}
{{- define "mychart.manifest" -}}
  {{- $dot := index . 0 -}}
  {{- $key := index . 1 -}}
  {{- $path := index . 2 -}}

  {{- $gate := true -}}
  {{- if hasKey $dot.Values.manifests $key -}}
    {{- $gate = index $dot.Values.manifests $key -}}
  {{- end -}}
  {{- $enabled := $gate -}}
  {{- $patch := "" -}}
  {{- if kindIs "map" $gate -}}
    {{- $enabled = true -}}
    {{- if hasKey $gate "enabled" -}}
      {{- $enabled = $gate.enabled -}}
    {{- end -}}
    {{- $patch = $gate.patch | default "" -}}
  {{- end -}}

  {{- if $enabled -}}
    {{- $manifest := include (printf "%s/%s" $dot.Template.BasePath $path) $dot -}}
    {{- if $patch -}}
      {{- $base := fromYaml $manifest -}}
      {{/* fromYaml doesn't fail on broken yaml, it returns {Error: ...} */}}
      {{- $patchMap := tpl $patch $dot | fromYaml -}}
      {{- if hasKey $patchMap "Error" -}}
        {{- fail (printf "manifests.%s.patch: %s" $key $patchMap.Error) -}}
      {{- end -}}
      {{- $schema := dict -}}
      {{- $_ := include "strategic_merge_patch_schema" $schema -}}
      {{- $_ := tpl $dot.Values.smp.patch_schema $schema -}}
      {{- $gvk := printf "%s/%s" $base.apiVersion $base.kind -}}
      {{- $out := dict -}}
      {{- $_ := include "strategic_merge_patch" (tuple $schema $gvk $base $patchMap $out) -}}
      {{- toYaml $out -}}
    {{- else -}}
      {{- $manifest -}}
    {{- end -}}
  {{- end -}}
{{- end -}}
