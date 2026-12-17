# deploy/Dockerfile
# The production image. The OpenShift BuildConfig `dutopia` builds it from this
# folder (contextDir: deploy, dockerfilePath: Dockerfile); podman does the same
# with `podman build -t <registry>/duapi:<v> deploy/`. Nothing compiles here:
# duapi and public/ sit next to this file, committed (doc/openshift-deploy.md)
# or staged by build-linux.sh.
#
# Base: Red Hat's Hardened Image hi/core-runtime (glibc 2.43, the CA bundle, no
# package manager), so it runs a duapi built on RHEL/Rocky 8 or 9 or Ubuntu
# 22.04/24.04. registry.redhat.io needs the cluster's Red Hat pull secret;
# without a Red Hat login, build from registry.access.redhat.com/hi/core-runtime.
FROM registry.redhat.io/hi/core-runtime:latest

WORKDIR /app
COPY duapi /app/duapi
COPY public /app/public

EXPOSE 8080
# OpenShift's restricted-v2 SCC replaces 1001 with a random UID in group 0. The
# files are root-owned and world-readable (duapi 0755) and duapi writes only to
# its volumes (/data, /tmp), so any UID runs it.
USER 1001
CMD ["/app/duapi"]
