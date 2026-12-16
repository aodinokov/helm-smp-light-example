# A Helm chart that patches itself: the example

The example chart of the blog post "A Helm chart that patches itself". Its users
patch any manifest of the chart from the values with a strategic merge patch
written in plain Go templates, add their own manifests and extend the merge
rules for CRDs.

Tested with Helm 3.22.2 and 4.3.3.

## Try it

```
helm template r chart
helm template r chart -f examples/using.yaml
./test.sh
```

`test.sh` renders the chart with each example and checks the result.

## Layout

```
chart/
  values.yaml                  gates, the entrypoint and smp.patch_schema
  templates/
    entrypoint.yaml            renders each entry of .Values.entrypoint
    _*.yaml                    the manifests, rendered by the helper
    lib/_manifest.tpl          the helper: gate, patch, merge
    lib/_smp_lt.tpl            the strategic merge patch library
examples/
  step1.yaml                   adds an env variable, turns the Service off
  using.yaml                   adds a sidecar, changes a volume, drops nodeSelector
  replace.yaml                 replaces the resources of a container
  extra.yaml                   adds a manifest the chart doesn't have
  servicemonitor.yaml          teaches the patches a CRD and patches it
  broken.yaml                  a broken patch, the render fails
  deployment-patch.yaml        a patch for --set-file
```

The helper includes the line that lets the values extend the merge rules
(`smp.patch_schema`). Remove it to keep the rules fixed.

## Origin and license

`chart/templates/lib/_smp_lt.tpl` is copied as is from the
[kubeadm chart of Airship promenade](https://opendev.org/airship/promenade/src/branch/master/charts/kubeadm/templates/lib/_smp_lt.tpl).

Apache License 2.0, see [LICENSE](LICENSE).
