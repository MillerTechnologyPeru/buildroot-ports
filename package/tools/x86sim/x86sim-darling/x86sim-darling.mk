################################################################################
#
# x86sim-darling
#
# Darling, the macOS userland on Linux, as x86Sim and Arm64Sim build it: the
# forks' own Darling, which each superproject pins as external/darling. Both
# forks are one Darling with four forked submodules apart (xnu, darlingserver,
# libkqueue, dyld), so the one package serves both, by architecture: x86Sim's
# on x86_64, Arm64Sim's on aarch64.
#
# Everything is built from source; nothing from Apple is downloaded. The
# options are the ones the forks' build/darling-options.sh and Makefile give
# (the cli and gui components without Python, Ruby and Perl, no desktop
# applications, no Swift overlays, no Metal), installed at the prefix their
# release builds use, /opt/x86sim/darling: Darling's binaries carry that path.
#
# Cross-compiling: Darling builds its Linux side (the setuid launcher, mldr,
# darlingserver) and its Mach-O side with one Clang, so the compiler is
# Buildroot's host Clang aimed at the target (toolchainfile.cmake.in); the
# tools that run during the build (ld64, lipo, wrapgen, ...) are built for
# the build machine by Darling's own DARLING_CROSS_BUILD, with the build
# machine's compiler.
#
################################################################################

ifeq ($(BR2_aarch64),y)
X86SIM_DARLING_VERSION = 87bee65873d82cc9ecbd8db443c1a8439a2ea2cb
X86SIM_DARLING_SITE = $(call github,arm64sim,darling,$(X86SIM_DARLING_VERSION))
else
X86SIM_DARLING_VERSION = 9ef7ba0c2f7a3241f6ab9c14d722bc59282a8b48
X86SIM_DARLING_SITE = $(call github,x86sim,darling,$(X86SIM_DARLING_VERSION))
endif
X86SIM_DARLING_SOURCE = darling-$(X86SIM_DARLING_VERSION).tar.gz
# Darling's own code is GPL-3.0; the submodules are Apple's open-source
# releases (mostly APSL-2.0) and third-party projects, each under its own.
X86SIM_DARLING_LICENSE = GPL-3.0, APSL-2.0, others (see the submodules)
X86SIM_DARLING_LICENSE_FILES = LICENSE

# Darling refuses to configure inside its source tree.
X86SIM_DARLING_SUPPORTS_IN_SOURCE_BUILD = NO

# The submodules, as <path>:<GitHub owner/repo>:<commit>: the commits the
# superproject's darling commit records, nested ones included (in the order
# a parent comes before what is inside it). Their .gitmodules name the forks
# by SSH; GitHub's archives of the same commits need no key. Left out, as
# the forks' build/submodules.sh leaves them out because no build step reads
# them: src/external/dynarmic, xcbuild, the Swift overlays' sources
# (swift-foundation, swift-cmark, swift-crypto, swift-log,
# swift-runtime-headers, OpenSwiftUI, OpenAttributeGraph, OpenCombine,
# OpenCoreGraphics, OpenObservation, OpenRenderBox), darling-swift's AssetKit
# vendor dirs, darling-metal's deps/indium and darling-nghttp2's
# third-party/mruby and third-party/neverbleed.
X86SIM_DARLING_SUBMODULES = \
	src/external/libdispatch:darlinghq/darling-libdispatch:820e37e0e7937d8649e384bf5804f34365ae3646 \
	src/external/libcxx:darlinghq/darling-libcxx:df392543c42c6eb9e149331d1ed4c767f685d14e \
	src/external/libcxxabi:darlinghq/darling-libcxxabi:8c786fcaf0847348bb81ae78cc9aae586a202710 \
	src/external/zlib:darlinghq/darling-zlib:373422f5ad69d5be8b3f3d976e5b087e49d9ac53 \
	src/external/bzip2:darlinghq/darling-bzip2:f5d283e9316e3f6aaa88b07afb81d63a8503b130 \
	src/external/libxml2:darlinghq/darling-libxml2:cc995e5c8bb1aba034609fb7a374d865d2247d00 \
	src/external/compiler-rt:darlinghq/darling-compiler-rt:b9cde1220085b4c669d1aff700f2db4ada979008 \
	src/external/foundation:x86sim/darling-foundation:eb5d5e2fe05604cc93cbdaa115fdd82f0df580bc \
	src/external/corefoundation:x86sim/darling-corefoundation:8eb054b7fea323d6a2f0567d2053e76c731ec474 \
	src/external/corefoundation/submodules/swift-corelibs-foundation:darlinghq/darling-swift-corelibs-foundation:bec43f6507ca3f8373b51e97b1cfb80b58ce8845 \
	src/external/icu:darlinghq/darling-icu:89b3618a521950763c46a3cea07c4e36e0cb3baf \
	src/external/libxslt:darlinghq/darling-libxslt:50d22bd5b761a1885009b690e48d858ff73e768b \
	src/external/openssl:darlinghq/darling-openssl:bcd14905aaa9d65ff8676e272390fabd9535f089 \
	src/external/curl:darlinghq/darling-curl:098513685a84ac6a7c1500ef448017b265694e20 \
	src/external/shell_cmds:darlinghq/darling-shell_cmds:0898ceef526c0275cba3a893c21547f5979af88d \
	src/external/file_cmds:darlinghq/darling-file_cmds:faa0d0e8b55a34a5d0ef262e68470ac4053995c3 \
	src/external/bash:darlinghq/darling-bash:24947de540107da49a8e764c30ea53df361f0734 \
	src/external/darling-dmg:darlinghq/darling-dmg:9970e1606de77ec1074076f8a237a24c624d4045 \
	src/external/bomutils:darlinghq/bomutils:c2796cb074aa81e122b16a42164b62945de9a293 \
	src/external/installer:darlinghq/darling-installer:828be58d4cc0a36a6073009ba892cfdf75885e4d \
	src/external/liblzma:darlinghq/darling-liblzma:9f53b9bcc4c8abf5d5a439d0bd21c34a62fb937f \
	src/external/cfnetwork:darlinghq/darling-cfnetwork:6404eb3abbeeabee270c5d279a091d0ede8c4621 \
	src/external/text_cmds:darlinghq/darling-text_cmds:3edd740c82b8b87c17ec9cfaae7606f6176626df \
	src/external/less:darlinghq/darling-less:e7bc6ea753e554b1672c6284a754e0b32382ab45 \
	src/external/grep:darlinghq/darling-grep:36df621fb71affef3f577a97f48f3590cde70a90 \
	src/external/pcre:darlinghq/darling-pcre:6f67e33869a2b08da9465034c41e64e16fc7faf9 \
	src/external/awk:darlinghq/darling-awk:5d46e527461bce5fa10b89320a1c6ce5f1ae38b6 \
	src/external/adv_cmds:darlinghq/darling-adv_cmds:56dcf5ebeb822650d7929f666be58544b2391f6e \
	src/external/nano:darlinghq/darling-nano:7514f5f1115fffedd8fc2095107ca86ff82c54d6 \
	src/external/zip:darlinghq/darling-zip:75a2a43476120db5559b7661a016e2c2b65a8fce \
	src/external/python:darlinghq/darling-python:24800cec23749653800350b765f5c90d0acf9601 \
	src/external/expat:darlinghq/darling-expat:4cf032f8a0158111f5cc3e8f9a4bcef55b58cf68 \
	src/external/sqlite:x86sim/darling-sqlite:728b728a22e75c6cb3aa008342d75aa69e0a556c \
	src/external/libauto:darlinghq/darling-libauto:2be7312b25736a8e9fc12058d63cbb79eb5f4e25 \
	src/external/coretls:darlinghq/darling-coretls:7f7067f4f4b90aef1362028fbb0a309ae0c92a78 \
	src/external/security:darlinghq/darling-security:127d536c3987120b9bfa6e6ad8ce48490d36efb5 \
	src/external/libxpc:x86sim/darling-libxpc:108c10f468dc92bb39f656e5159a41a7c52d0f46 \
	src/external/libxpc/test/ctest:bvdberg/ctest:cd46041baf3f131fe74032967566c7321adcaa01 \
	src/external/gnutar:darlinghq/darling-gnutar:1414bc8a8bd2e9dae701831e749febe2e2e84d68 \
	src/external/gpatch:darlinghq/darling-gpatch:49acc897e8cb832a26b7ac4d2f7db51d3c6ba037 \
	src/external/gnudiff:darlinghq/darling-gnudiff:ae0ab716658296164a032be7406f082cdc31c954 \
	src/external/apr:darlinghq/darling-apr:5aa6eba89e497a67f1b9db7842371141a8616674 \
	src/external/libarchive:darlinghq/darling-libarchive:998d739c602a1b35e2377ec9161e9c13d1d8604d \
	src/external/file:darlinghq/darling-file:c6ee65265d253d24b1a496f8ca54b5e449fe108c \
	src/external/corecrypto:darlinghq/darling-corecrypto:e7718a1318d6de22f7d8b845749247df8f9b49e2 \
	src/external/corecrypto/tests/ctest:darlinghq/ctest:4c49efda86692f5cad36bb32b53be63efcea6664 \
	src/external/ruby:darlinghq/darling-ruby:95af737d07d76446432bb15cbf3ec43c7ff7289f \
	src/external/commoncrypto:darlinghq/darling-commoncrypto:7a2737d19f3beab589778f292817aa9e3df7f3d5 \
	src/external/man:darlinghq/darling-man:9af6690f3c7c3c713bb0a20ba1163d3c4278257d \
	src/external/groff:darlinghq/darling-groff:10dd5a6be4915a99065bc15dfc6b6b1e9e1a2714 \
	src/external/openssh:darlinghq/darling-openssh:7030f223c5fe24b97f89da65cf83a10967839eed \
	src/external/network_cmds:darlinghq/darling-network_cmds:9a0a90e2021ecdde91986b91f65a236eda158023 \
	src/external/bc:darlinghq/darling-bc:666e93c8223f509ae9c3c69e3c20af45d49a749c \
	src/external/openssl_certificates:darlinghq/darling-openssl_certificates:134cc530f87754ef98b009ed2a2215689ab4a390 \
	src/external/IOKitUser:darlinghq/darling-iokituser:2198ea74427414ea343a87c6119d9fa66efaff98 \
	src/external/IOKitUser/darling/submodules/IOGraphics:darlinghq/darling-IOGraphics:905186151d713259296f3ae9458195a7097ea323 \
	src/external/IOKitUser/darling/submodules/IOHIDFamily:darlinghq/darling-IOHIDFamily:84ee544e3321d8f5714c76b97ca0799cdaa46d54 \
	src/external/IOStorageFamily:darlinghq/darling-iostoragefamily:33178aef923d9c99f1819db2ada253054f4dd812 \
	src/external/openpam:darlinghq/darling-openpam:ae373213832895ef51592f848816ffd236269552 \
	src/external/openpam/darling/submodules/pam_modules:darlinghq/darling-pam_modules:241bbee0da845d1dfebc747b16a62aaed22f165b \
	src/external/top:darlinghq/darling-top:4e27f81b5cfeef9d31d8fe5d938a80d26cca9ab5 \
	src/external/perl:darlinghq/darling-perl:5ddb51e52b76993de2aa2d36732fc66f03c5d4b9 \
	src/external/cctools-port:darlinghq/cctools-port:538a29944ca9140a32806fb7108aae1fe67b9f34 \
	src/external/objc4:x86sim/darling-objc4:1a9f4b0c457c74b179b5fd8462916a166971c9d7 \
	src/external/libplatform:x86sim/darling-libplatform:28d643a0e1f3ac56a69655a3b1add99eb5a2d19c \
	src/external/libpthread:x86sim/darling-libpthread:2d4fe22b580b0860267261e85645825c8b0dd0d9 \
	src/external/syslog:darlinghq/darling-syslog:c123c596b1e95b11da187fac5edf75ea840034dc \
	src/external/libclosure:darlinghq/darling-libclosure:b053fa27bb4abe1069cc1397da210ec2be127187 \
	src/external/configd:darlinghq/darling-configd:5231009b2fe2d9ee2ef899976751e099e8606ec9 \
	src/external/IONetworkingFamily:darlinghq/darling-IONetworkingFamily:28afb431947b8e8dbbb120db7632ba6de229bf23 \
	src/external/tcsh:darlinghq/darling-tcsh:7737644ec31303be19c533aab093209f3458e060 \
	src/external/system_cmds:darlinghq/darling-system_cmds:0fa4cc241011fe9f2ec1debcc333f603509171a7 \
	src/external/zsh:darlinghq/darling-zsh:e1a4d4f4d228e97e6e92e1e87832a39339717ef8 \
	src/external/mail_cmds:darlinghq/darling-mail_cmds:b6efc8a78f31392bb0d152f1301fe6d0414bad21 \
	src/external/screen:darlinghq/darling-screen:4bed52587563ede850bf9ff834567478ac1e616b \
	src/external/doc_cmds:darlinghq/darling-doc_cmds:60c6a2b858abe1f27b441f479aad2b0a9d0f9ba2 \
	src/external/basic_cmds:darlinghq/darling-basic_cmds:b1ed4f0f6a981590542071d8b36535cf3e441be0 \
	src/external/misc_cmds:darlinghq/darling-misc_cmds:85b24ec0e2625d75e7ee75b597b9134a49d18b1f \
	src/external/patch_cmds:darlinghq/darling-patch_cmds:0670c7fbadfd715ac78d5476552788416cad0020 \
	src/external/DSTools:darlinghq/darling-DSTools:e015256b16965ac032412f2277c608c7213c03b3 \
	src/external/DirectoryService:darlinghq/darling-DirectoryService:feb9742f574ab812a210634fd3997f19b645095f \
	src/external/TextEdit:darlinghq/darling-TextEdit:22a7d06fa0edd0dd9f17210338ab0ff6f0f155f6 \
	src/external/Chess:darlinghq/darling-Chess:c732bf324d01ac5b6d502d0d47e61430e5c9f833 \
	src/external/Console:darlinghq/darling-Console:cfcdeada6ad2eee12c08418691125443925dd25e \
	src/external/bsm:darlinghq/darling-bsm:bec0dd61bb07469d1fcb3985822d350abc9934f7 \
	src/external/Heimdal:darlinghq/darling-Heimdal:533e37d4996f8593d8470cae94e30e7efeff87ca \
	src/external/cocotron:x86sim/darling-cocotron:054f96d2d90787fe2a8de623194aecc68aef1840 \
	src/external/libtelnet:darlinghq/darling-libtelnet:1ebd4eef48d06e6411ed2a0f60ba5d3fce5ab455 \
	src/external/remote_cmds:darlinghq/darling-remote_cmds:3bb9f88724726d0d3073c04dfdc4785564113341 \
	src/external/SmartCardServices:darlinghq/darling-SmartCardServices:ec53ce56972565047a716ab166176f203f520393 \
	src/external/vim:darlinghq/darling-vim:7f8da1dd66fc8f0654ebfa597b6013c8cf15185a \
	src/external/cctools:darlinghq/darling-cctools:4939165c9e0b7ead460aebe4e9210f653103e60d \
	src/external/python_modules:darlinghq/darling-python_modules:ec17f9d181a31165e7bf3054af2663b7ab6436a4 \
	src/external/files:darlinghq/darling-files:1c45a50ae0d6ca5bbb8b01d2b588f52bc0e39263 \
	src/external/crontabs:darlinghq/darling-crontabs:70623f4f192da75364ed854d8bb03ed13a4a91f5 \
	src/external/dtrace:darlinghq/darling-dtrace:fd2a404c772e8ce1d29f210032e9831fa845f688 \
	src/external/bind9:darlinghq/darling-bind9:7542d50b3087edb4a46a2bdb11ba75034aa2bffa \
	src/external/SecurityTokend:darlinghq/darling-SecurityTokend:f647caf5630d1ff268c83815de8414f1543b79dd \
	src/external/lzfse:darlinghq/lzfse:451f291743bb919cb1b78ced4110402fca52cf97 \
	src/external/OpenDirectory:darlinghq/darling-opendirectory:b17bea0437c6398b1da9e70b02b43258122eaac5 \
	src/external/iokitd:x86sim/darling-iokitd:b4be3292b980ced6429164a1c2b73687d400202c \
	src/external/OpenAL:darlinghq/darling-openal:7c60cf7109b7a3a8f5d41ed8b84d340a8d768525 \
	src/external/usertemplate:darlinghq/darling-usertemplate:5f8cca97aa03ff9290d6ccc0a4d185aa1a913875 \
	src/external/libtrace:darlinghq/darling-libtrace:892285cddb969d6e9372a753580c6901436ae19a \
	src/external/rsync:darlinghq/darling-rsync:f2cec82eb86f0e29113a2bf77726891a0dd1ec46 \
	src/external/cups:darlinghq/darling-cups:d31f3a5701edec94b4e0bc09a249b3977b9c72ac \
	src/external/libffi:darlinghq/darling-libffi:8acf2b465f9606945652047f706f4282ad058546 \
	src/external/dbuskit:darlinghq/darling-dbuskit:c1333df9dcfee1fcbe2a4ada598d6109847d9418 \
	src/external/IOKitTools:darlinghq/darling-IOKitTools:df58be2f134f7adbdd3c760a165ad3501ee82fb5 \
	src/external/fmdb:darlinghq/fmdb:06ccf5a9a93ab6f44eec4e07ca6008f2864ada9e \
	src/external/swift:x86sim/darling-swift:b8b9fea67deab028b7dce3bc57ea1bdd47239399 \
	src/external/glut:darlinghq/darling-glut:b53a2d8f0c6dc0c2052aef410a120d14ee553056 \
	src/external/energytrace:darlinghq/darling-energytrace:e277fcfd430ddab2d8b52187cf480f2857629104 \
	src/external/nghttp2:x86sim/darling-nghttp2:cc76d59194e85d78cb802c8302cfb4d914731c66 \
	src/external/libressl-2.2.9:darlinghq/darling-libressl:3dc748158e797072f36bd89085a858b4c4f14ce5 \
	src/external/libressl-2.5.5:darlinghq/darling-libressl:28912278b83f3db5be396d73d19dbe7bea4ab978 \
	src/external/libressl-2.6.5:darlinghq/darling-libressl:a5eae3223f20977a4cc58c4af568b5faf12e2430 \
	src/external/libressl-2.8.3:darlinghq/darling-libressl:d54701dcbeb6f82ac09c9fc2b4bc920f972230c2 \
	src/external/libressl-3.3.6:darlinghq/darling-libressl:d613d5d9ce90f99e48fecd888fc3373684dd7647 \
	src/external/OpenLDAP:darlinghq/darling-OpenLDAP:3b15390bbcad8234aabb3246b0552105b17118d0 \
	src/external/passwordserver_sasl:darlinghq/darling-passwordserver_sasl:45019fa25adf5ad5713d9e39df3b72e420dccc96 \
	src/external/MITKerberosShim:darlinghq/darling-MITKerberosShim:39c014d0c54f9ae922be0d697aa6cc1b19c117b6 \
	src/external/mDNSResponder:darlinghq/darling-mDNSResponder:53da3f3fc51f7ba9b791359c1d6218997c8a959c \
	src/external/BerkeleyDB:darlinghq/darling-BerkeleyDB:1411173f0eb71f96ab6134de4e052d16acb8c673 \
	src/external/libnetwork:darlinghq/darling-libnetwork:c49b1cac7422f5721cfd7a462e73dd31a8b273ce \
	src/external/openjdk:darlinghq/darling-openjdk:5a541c1844a9508e48b3addaf2d38775683abb38 \
	src/external/pyobjc:darlinghq/darling-pyobjc:d1a7440efe1c1090b256273ae91831186f7afde4 \
	src/external/libmalloc:darlinghq/darling-libmalloc:8a3279fa18b3f2ecc26996a13f2dcc5059c570a7 \
	src/external/libc:darlinghq/darling-Libc:522e7b8714283007e158591e97585c32cf074125 \
	src/external/libsystem:darlinghq/darling-Libsystem:86189bd2ffa7be3d8c8fc572cd7a698b775b803f \
	src/external/AvailabilityVersions:darlinghq/darling-AvailabilityVersions:e28c029a8fa46fa933cbf6d6d9a1c00978c5fad1 \
	src/external/libnotify:darlinghq/darling-Libnotify:b01dce8283413efa50a7f6f672093254a656fd5d \
	src/external/csu:darlinghq/darling-Csu:49877386689292ae616751256b01e38735aa3b4d \
	src/external/Libinfo:darlinghq/darling-Libinfo:f24cfd7d136571d3e6e8c7f4ed8bcfe323a35092 \
	src/external/librpcsvc:darlinghq/darling-librpcsvc:0cc1d42e53c61446616719597e96b29aeda51eb3 \
	src/external/architecture:darlinghq/darling-architecture:48a4f981fa5e46116c2c481d068cf7de4ad192ce \
	src/external/bootstrap_cmds:darlinghq/darling-bootstrap_cmds:1e4960bc6d77b2ee6799894f8df743e6f1ecd3e7 \
	src/external/copyfile:darlinghq/darling-copyfile:b5679e39e90f85719ecc32aa3d7db81c6aed1a80 \
	src/external/keymgr:darlinghq/darling-keymgr:2b18215b122f6db25f3aa44ae3a9c7ff79704b5f \
	src/external/libedit:darlinghq/darling-libedit:f9b44b8541614e33b09451fc2847f7e30bfb9b70 \
	src/external/libiconv:darlinghq/darling-libiconv:a1cbcb4d573c2c601f1f89a70c717297ceb86180 \
	src/external/libresolv:darlinghq/darling-libresolv:f44516c70466761ea9b7b702957f70841b83118f \
	src/external/libstdcxx:darlinghq/darling-libstdcxx:7addceb422ffed72bc82afd115787e50f284a71e \
	src/external/libunwind:x86sim/darling-libunwind:dcc654b554949e34b20764f9c6174bd86bb0bd3c \
	src/external/libutil:darlinghq/darling-libutil:423b1cc3da30228714511ba1deca8d228401a697 \
	src/external/ncurses:darlinghq/darling-ncurses:8aab5f656c0f7a655180a4a4090d560d4e4f1b5d \
	src/external/netcat:darlinghq/darling-netcat:fd29177d56d84f88406e33784c327ebabfe7be58 \
	src/external/removefile:darlinghq/darling-removefile:3cd493871f27130f9cf64c31daab9cca2ee17726 \
	src/external/xar:darlinghq/darling-xar:887bd4f42eb4ac9139a7f621b5811065aa86f3e3 \
	src/external/metal:x86sim/darling-metal:72ab67e13a26815353da81abd964095d7f110040 \
	src/external/metal/deps/mslc:darlinghq/mslc:ceedcbe7a35692d1609f90a26a12f7640728e02e \
	src/external/libpcap:darlinghq/darling-libpcap:bd2c4e2e4abfee596fb88a25082db5ddda60f490 \
	src/external/stanford-srp:darlinghq/stanford-srp:953671e1600801bf4133f64f185080e7a60ac00e \
	src/external/openal-soft:darlinghq/openal-soft:21fb637723111dc156680627951845576ceec7ad \
	src/external/lsof:darlinghq/darling-lsof:624f12f29eda02b05c4038ee87c10a1cd3800f27 \
	src/external/WebKit:darlinghq/darling-webkit:7fb2a4b4c3f6fab752cf0c42384d7894e7edc3da \
	src/external/brotli:darlinghq/brotli:717514a67b3f8abf53365d4471a102a60fff8ef5 \
	src/external/dolphin-ppc:darlinghq/darling-dolphin-ppc:d06e166d737fdcccee76d0f2bb905b5b2eae1497 \
	src/external/iterm:darlinghq/darling-iterm:30ee3ecc303fadc58ec32a0b951b82ce851a0a85 \
	src/external/multiversal:autc04/multiversal:c834df79f5c1174b52b9133f1d88a57bcd6ff299 \
	src/external/moira:darlinghq/darling-moira:e9180ba7fca147a6a47c7dd3f58640eeef3e9b0a

# The four submodules the forks keep apart.
ifeq ($(BR2_aarch64),y)
X86SIM_DARLING_SUBMODULES += \
	src/external/libkqueue:arm64sim/darling-libkqueue:41c76f89bf6d8c211c7f23d762ef06bbcde059a4 \
	src/external/darlingserver:arm64sim/darlingserver:e5ff71c5c70bf74368305e5c404357a061dd3e43 \
	src/external/dyld:arm64sim/darling-dyld:2924c19a8360395e6501920fef496d98d7f10516 \
	src/external/xnu:arm64sim/darling-xnu:0f6cd85f649975b4725288927fb1fe398088d4dd
else
X86SIM_DARLING_SUBMODULES += \
	src/external/libkqueue:x86sim/darling-libkqueue:f0e1734af5c7696c4366d1ff269df3101adeba11 \
	src/external/darlingserver:x86sim/darlingserver:acb9df24716209fa8d4baf8333793d0aa72ce062 \
	src/external/dyld:x86sim/darling-dyld:0b804296abdfc13d5660f2d0ba7a1dad7df08895 \
	src/external/xnu:x86sim/darling-xnu:bb5f777234c051d649e2886d0176fd14a5aa1191
endif

# <field> of <path>:<owner/repo>:<commit>, and the archive's file name.
x86sim-darling-field = $(word $(2),$(subst :, ,$(1)))
x86sim-darling-tarball = \
	$(lastword $(subst /, ,$(call x86sim-darling-field,$(1),2)))-$(call x86sim-darling-field,$(1),3).tar.gz

X86SIM_DARLING_EXTRA_DOWNLOADS = \
	$(foreach s,$(X86SIM_DARLING_SUBMODULES),\
		https://github.com/$(call x86sim-darling-field,$(s),2)/archive/$(call x86sim-darling-field,$(s),3)/$(call x86sim-darling-tarball,$(s)))

# darling-icu keeps its ICU data in Git LFS, on Darling's own LFS server
# (its .lfsconfig), so GitHub's archive has only the pointer file and the
# build fails unpacking it. The object is fetched by its id from that
# server, which answers a plain GET that asks for the LFS media type (the
# header goes to the GitHub downloads too, which ignore it; no space in it,
# as the download helpers split their options again).
X86SIM_DARLING_ICU_DATA = 791d8f47eeb8534e3297228ad7e509be9946f96a2ea302b57945635bf663d232
X86SIM_DARLING_EXTRA_DOWNLOADS += \
	https://git-lfs.darlinghq.org/lubos/darling-icu/objects/$(X86SIM_DARLING_ICU_DATA)
X86SIM_DARLING_DL_OPTS = --header=Accept:application/vnd.git-lfs

# darling-swift's *.dylib, also in Git LFS, are Apple-built binaries (the
# Swift runtime and overlays from swift.org's macOS packages), which this
# build does not take: their pointer files are deleted, and Darling then
# installs no Swift runtime of its own. With SWIFT_TOOLCHAIN off nothing in
# the build links them.
define X86SIM_DARLING_UNPACK_SUBMODULES
	$(foreach s,$(X86SIM_DARLING_SUBMODULES),
		mkdir -p $(@D)/$(call x86sim-darling-field,$(s),1)
		$(TAR) -xzf $(X86SIM_DARLING_DL_DIR)/$(call x86sim-darling-tarball,$(s)) \
			--strip-components=1 -C $(@D)/$(call x86sim-darling-field,$(s),1)
	)
	cp $(X86SIM_DARLING_DL_DIR)/$(X86SIM_DARLING_ICU_DATA) \
		$(@D)/src/external/icu/darling/data/icudt78l.dat.xz
	rm -f $(@D)/src/external/swift/*.dylib
endef
X86SIM_DARLING_POST_EXTRACT_HOOKS += X86SIM_DARLING_UNPACK_SUBMODULES

X86SIM_DARLING_DEPENDENCIES = \
	host-bison host-clang host-flex host-libcap host-openssl host-pkgconf \
	host-python3 \
	cairo dbus ffmpeg fontconfig freetype giflib jpeg libegl libfuse libgl \
	libglu libpng libxml2 openssl pulseaudio tiff \
	xlib_libX11 xlib_libXcursor xlib_libXext xlib_libXi xlib_libxkbfile \
	xlib_libXrandr

# Darling wraps the Wayland client libraries too when all three are there;
# they have to be built first, or the wrappers would be left out.
ifeq ($(BR2_PACKAGE_WAYLAND)$(BR2_PACKAGE_LIBXKBCOMMON),yy)
X86SIM_DARLING_DEPENDENCIES += wayland libxkbcommon
endif

X86SIM_DARLING_TOOLCHAIN_FILE = $(X86SIM_DARLING_BUILDDIR)/darling-toolchain.cmake

define X86SIM_DARLING_TOOLCHAIN_FILE_CMDS
	mkdir -p $(X86SIM_DARLING_BUILDDIR)
	sed -e 's|@HOST_DIR@|$(HOST_DIR)|g' \
		-e 's|@GNU_TARGET_NAME@|$(GNU_TARGET_NAME)|g' \
		$(X86SIM_DARLING_PKGDIR)/toolchainfile.cmake.in \
		> $(X86SIM_DARLING_TOOLCHAIN_FILE)
endef
X86SIM_DARLING_PRE_CONFIGURE_HOOKS += X86SIM_DARLING_TOOLCHAIN_FILE_CMDS

# The Mach-O slices: x86Sim's Makefile turns i386 off (TARGET_i386=OFF, now
# DARLING_ARCHS), and an arm64 Darling builds arm64 alone.
ifeq ($(BR2_aarch64),y)
X86SIM_DARLING_ARCHS = arm64
else
X86SIM_DARLING_ARCHS = x86_64
endif

# CMAKE_BUILD_TYPE=Release rather than the forks' RelWithDebInfo: the image
# would carry the Mach-O debug information, which Buildroot cannot strip.
# Darling keeps its assertions in every build type. BUILD_SHARED_LIBS is
# left at CMake's default, as Darling's own builds leave it. The host
# tools' configure finds host-openssl (for adhoc-sign) through
# CMAKE_PREFIX_PATH; setcap is host-libcap's, and setting the file
# capability at install time fails without root, which Darling only warns
# about (the permissions table below sets it). No dsymutil: no dSYMs.
X86SIM_DARLING_CONF_ENV = CMAKE_PREFIX_PATH=$(HOST_DIR)

X86SIM_DARLING_CONF_OPTS = \
	-DCMAKE_TOOLCHAIN_FILE=$(X86SIM_DARLING_TOOLCHAIN_FILE) \
	-DCMAKE_INSTALL_PREFIX=/opt/x86sim/darling \
	-DCMAKE_BUILD_TYPE=Release \
	-DBUILD_SHARED_LIBS=OFF \
	-DDARLING_CROSS_BUILD=ON \
	-DHOST_CC=$(HOSTCC_NOCCACHE) \
	-DHOST_CXX=$(HOSTCXX_NOCCACHE) \
	-DDARLING_ARCHS=$(X86SIM_DARLING_ARCHS) \
	-DENABLE_METAL=OFF \
	-DCOMPILE_PY2_BYTECODE=OFF \
	-DSETCAP_EXECUTABLE=$(HOST_DIR)/sbin/setcap \
	-DDSYMUTIL_EXE= \
	-DCOMPONENTS=cli,gui_frameworks,gui_stubs \
	-DDARLING_OMIT_UNITS="libressl-2.2.9;libressl-2.5.5;libressl-2.6.5;vim;bind9;openssh;groff;man;screen;nano;mail_cmds;cups;dbuskit" \
	-DDARLING_APPS=OFF \
	-DDARLING_HOST_TESTS=OFF \
	-DSWIFT_TOOLCHAIN=OFF \
	-DDARLING_ASSETKIT=OFF

# ld64 writes each object's modification time into the debug map of every
# Mach-O it links unless ZERO_AR_DATE is set (as the forks' release build
# does).
X86SIM_DARLING_BUILD_ENV = ZERO_AR_DATE=1

# The launcher is setuid root, as Darling installs it (without root the
# install cannot make it so), and fseventsd gets the capability Darling's
# setcap() gives it.
define X86SIM_DARLING_PERMISSIONS
	/opt/x86sim/darling/bin/darling f 4755 0 0 - - - - -
	/opt/x86sim/darling/libexec/darling/usr/sbin/fseventsd f 755 0 0 - - - - -
	|xattr cap_sys_admin+ep
endef

$(eval $(cmake-package))
