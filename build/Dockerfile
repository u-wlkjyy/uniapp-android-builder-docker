FROM ubuntu:20.04 AS android-build

LABEL maintainer="wlkjyy@vip.qq.com"
LABEL description="A base container with Java 17 and Android SDK for modern Android builds."

# --- 可配置的构建参数 ---
ARG ANDROID_CMDLINE_TOOLS_VERSION=9477386
ARG ANDROID_BUILD_TOOLS_VERSION=30.0.3
ARG ANDROID_PLATFORM_VERSION=31
# -------------------------

# 设置环境变量
ENV DEBIAN_FRONTEND=noninteractive

# 设置 Android SDK 的环境变量
ENV ANDROID_SDK_ROOT=/opt/android-sdk
ENV PATH=$PATH:$ANDROID_SDK_ROOT/cmdline-tools/latest/bin:$ANDROID_SDK_ROOT/platform-tools

# 1. 安装系统依赖和 OpenJDK 17
RUN apt-get update && \
    apt-get install -y --no-install-recommends \
    wget \
    unzip \
    git \
    ca-certificates \
    openjdk-17-jdk && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists/*

# 2. 从构建上下文复制并配置 Android SDK
COPY commandlinetools.zip /tmp/commandlinetools.zip
RUN mkdir -p ${ANDROID_SDK_ROOT}/cmdline-tools && \
    unzip /tmp/commandlinetools.zip -d ${ANDROID_SDK_ROOT}/cmdline-tools && \
    mv ${ANDROID_SDK_ROOT}/cmdline-tools/cmdline-tools ${ANDROID_SDK_ROOT}/cmdline-tools/latest && \
    rm /tmp/commandlinetools.zip

# 3. 动态设置 JAVA_HOME，并执行所有 sdkmanager 操作
# 这段脚本会自动找到 Java 17 的路径
RUN export JAVA_HOME=$(dirname $(dirname $(readlink -f $(which java)))) && \
    echo "JAVA_HOME is dynamically set to $JAVA_HOME" && \
    sdkmanager --update && \
    yes | sdkmanager --licenses > /dev/null && \
    sdkmanager "platform-tools" \
    "platforms;android-${ANDROID_PLATFORM_VERSION}" \
    "build-tools;${ANDROID_BUILD_TOOLS_VERSION}"

# 创建工作目录
WORKDIR /workspace

# 默认命令
CMD ["bash"]

# 1. 基于你已经制作好的 'android-build' 基础镜像
FROM android-build

# 2. 设置工作目录
WORKDIR /workspace

# 3. 将本地的 android-project 完整地复制到镜像中
COPY android-project ./android-project

# 4. 【新增优化】预热 Gradle Wrapper 缓存
# 运行一个轻量级命令来触发 Gradle 下载并将其存入镜像层
RUN cd /workspace/android-project && ./gradlew --version

# 5. 将打包脚本复制到镜像中
COPY build.sh /usr/local/bin/build.sh
RUN chmod +x /usr/local/bin/build.sh

# 6. 设置容器启动时默认执行的命令
CMD ["build.sh"]