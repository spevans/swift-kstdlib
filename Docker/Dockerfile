# Build with `docker build --tag kstdlib-builder Docker`
# docker run --rm -v `pwd`:/swift-project -w /swift-project/swift -it kstdlib-builder

FROM swift:latest

RUN groupadd -g 998 build-user && \
    useradd -m -r -u 998 -g build-user build-user

ENV DEBIAN_FRONTEND="noninteractive"

RUN apt-get -y update && apt-get -y install \
  cmake                 \
  curl                  \
  diffutils             \
  git                   \
  icu-devtools          \
  libcurl4-openssl-dev  \
  libedit-dev           \
  libicu-dev            \
  libncurses-dev        \
  libpython3-dev        \
  libsqlite3-dev        \
  libxml2-dev           \
  ninja-build           \
  pkg-config            \
  python3-pip           \
  python3-pkg-resources \
  python3-psutil        \
  rsync                 \
  sccache               \
  swig                  \
  systemtap-sdt-dev     \
  tzdata                \
  uuid-dev              \
  zip                   \
  libstdc++-12-dev

RUN apt-get -y remove gcc g++
#RUN cd / && curl -O https://download.swift.org/swift-6.1-release/debian12-aarch64/swift-6.1-RELEASE/swift-6.1-RELEASE-debian12-aarch64.tar.gz && tar --strip-components=1 -zxvf swift-6.1-RELEASE-debian12-aarch64.tar.gz


#USER build-user

WORKDIR /home/build-user
