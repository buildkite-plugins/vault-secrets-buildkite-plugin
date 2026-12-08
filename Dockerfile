FROM hashicorp/vault:2.2.2

# vault doesn't include bash by default, and we want some functionality that bash provides
# so we'll install it manually and pin the version
# Install openssh so that we can run sshkey intgeration tests
# The vault 2.x image runs as the non-root vault user, and apk needs root
USER root
RUN apk add --no-cache bash=5.3.9-r1 openssh=10.3_p1-r2
