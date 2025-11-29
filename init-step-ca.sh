#!/bin/bash
set -x -e
mkdir -p step/secrets

dd if=/dev/urandom bs=1 count=64 status=none |openssl sha256 | awk '{print $NF}' > step/secrets/password


docker run -it -v ./step:/home/step -v /etc/ssl/certs:/etc/ssl/certs smallstep/step-ca:latest step ca init --deployment-type=standalone --name="${PKI_NAME:-Pinewood Derby CA}" --acme --dns=step-ca --address=:9000 --provisioner="step-ca@step-ca.lan" --password-file=/home/step/secrets/password

jq '
  .authority |= (. // {}) |
  .authority.policy |= (. // {}) |
  .authority.policy.x509 |= (. // {}) |
  .authority.policy.x509.allow |= (. // {}) |
  .authority.policy.x509.allow.dns |= (
    . // []
    | . + ["*.lan"]
    | unique
  )
' "step/config/ca.json" > "step/config/ca-new.json"
mv "step/config/ca-new.json" "step/config/ca.json"
