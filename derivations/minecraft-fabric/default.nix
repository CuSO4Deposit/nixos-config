{ pkgs }:
let
  maven = "https://maven.fabricmc.net";

  vanillaServer = pkgs.minecraftServers.vanilla-26-3.src;

  fabricLoaderLibs = [
    (pkgs.fetchurl {
      url = "${maven}/org/ow2/asm/asm/9.11/asm-9.11.jar";
      hash = "sha256-X+O0abhkblvFOol4QJUtY7cS1JI9KnomrrxYXx/sdnY=";
    })
    (pkgs.fetchurl {
      url = "${maven}/org/ow2/asm/asm-analysis/9.11/asm-analysis-9.11.jar";
      hash = "sha256-oUIcIJeMoKMw8kGxeSOnUaI/sclCP9oaunWRuwhrAdg=";
    })
    (pkgs.fetchurl {
      url = "${maven}/org/ow2/asm/asm-commons/9.11/asm-commons-9.11.jar";
      hash = "sha256-/P835qAiep9e6Bp8B/USSTB/oViJtWo1mub3c8Fkwis=";
    })
    (pkgs.fetchurl {
      url = "${maven}/org/ow2/asm/asm-tree/9.11/asm-tree-9.11.jar";
      hash = "sha256-2orSTQv377BnSpBvWafUQWkrZBcYNx87zmdisZGhaf0=";
    })
    (pkgs.fetchurl {
      url = "${maven}/org/ow2/asm/asm-util/9.11/asm-util-9.11.jar";
      hash = "sha256-1aI6Z38xuKfSQZiVkG4fy9msmVvv+yCUTIYQwbw3dgk=";
    })
    (pkgs.fetchurl {
      url = "${maven}/net/fabricmc/sponge-mixin/0.17.5+mixin.0.8.7/sponge-mixin-0.17.5+mixin.0.8.7.jar";
      hash = "sha256-A/AGUCO/wwRdcb+5mHJFHZrVoIAKWg2sNKuMfVwTT10=";
    })
    (pkgs.fetchurl {
      url = "${maven}/net/fabricmc/fabric-loader/0.20.0/fabric-loader-0.20.0.jar";
      hash = "sha256-kRrWCfb68wlAH65PXIog5mXBG0ddZr78Qd016m9B4V4=";
    })
  ];

  intermediary = pkgs.fetchurl {
    url = "${maven}/net/fabricmc/intermediary/26.3/intermediary-26.3.jar";
    hash = "sha256-LgDFJ/HLesmWpZqSzLRpeNKfs9oEqj1LUhycc37jy3Q=";
  };

  fabricApi = pkgs.fetchurl {
    url = "${maven}/net/fabricmc/fabric-api/fabric-api/0.170.0%2B26.3/fabric-api-0.170.0+26.3.jar";
    hash = "sha256-sJ0jh0mNZvGrr2ioitfSbp9Z0qPrdeb3xM0ltJcs5js=";
  };
  numenFabric = pkgs.fetchurl {
    url = "https://github.com/CuSO4Deposit/minecraft-numen/releases/download/v0.1.4.2%2Bunofficial.cuso4deposit-26.3/numen-fabric-26.3-0.1.4.2%2Bunofficial.cuso4deposit.jar";
    hash = "sha256-2ELHIxyYWeWZOW2imxSD8yPHVDQ8jh4aDhZ09kI/2qc=";
  };
  easyAuth = pkgs.fetchurl {
    url = "https://cdn.modrinth.com/data/aZj58GfX/versions/YYhFd8wx/easyauth-mc26.3-3.5.3.jar";
    hash = "sha256-+/YTCJD9ffwkquxf+OpV42+AYf3NZtymfuPmLx17r60=";
  };
  skinsRestorer = pkgs.fetchurl {
    url = "https://cdn.modrinth.com/data/TsLS8Py5/versions/XuyP5rdG/SkinsRestorer-Mod-Fabric-15.12.6.jar";
    hash = "sha256-YALQQnotVNRofiRSv1+eiCKJjXS+KEaitEmFz9Xbhlk=";
  };
  jei = pkgs.fetchurl {
    url = "https://cdn.modrinth.com/data/u6dRKJwZ/versions/E9rh5OqA/jei-26.3-fabric-31.25.0.136.jar";
    hash = "sha256-dmVUeoKaKk3IHGQui3AOjALgAp10hIU8ExOZHREqDM4=";
  };
  jade = pkgs.fetchurl {
    url = "https://cdn.modrinth.com/data/nvQzSEkH/versions/71CTWqdE/Jade-mc26.3-Fabric-26.3.5.jar";
    hash = "sha256-SJnWxgr6KvhZs6fggk0O9rQE8mRY+DHj2Hf6o2vprxw=";
  };
  mezzConfig = pkgs.fetchurl {
    # dependency of JEI
    url = "https://cdn.modrinth.com/data/7tEfOcA7/versions/MzGKWwYI/mezz_config-26.3-fabric-0.7.6.jar";
    hash = "sha256-4gAO3eIYRAVo6pE879oWXL7Rxv5qeZsqs38KMbEZb2o=";
  };
  fuji = pkgs.fetchurl {
    url = "https://cdn.modrinth.com/data/1TowMm2v/versions/QFw23LsJ/fuji-fabric-14.12.0-38824a5371-mc26.3.jar";
    hash = "sha256-OjT3h1v/H+61DWVI0i4RK4WS6vn3neg1X+vEC4DWQZ8=";
  };

  mods = pkgs.runCommand "minecraft-fabric-mods" { } ''
    mkdir -p $out
    ln -s ${fabricApi} $out/fabric-api-0.170.0+26.3.jar
    ln -s ${numenFabric} $out/numen-fabric-26.3-0.1.4.2.jar
    ln -s ${easyAuth} $out/easyauth-mc26.3-3.5.3.jar
    ln -s ${skinsRestorer} $out/SkinsRestorer-Mod-Fabric-15.12.6.jar
    ln -s ${jei} $out/jei-26.3-fabric-31.25.0.136.jar
    ln -s ${jade} $out/Jade-mc26.3-Fabric-26.3.5.jar
    ln -s ${mezzConfig} $out/mezz_config-26.3-fabric-0.7.6.jar
    ln -s ${fuji} $out/fuji-fabric-14.12.0-mc26.3.jar
  '';

  vanillaUnbundled =
    pkgs.runCommand "minecraft-26.3-unbundled"
      {
        nativeBuildInputs = [ pkgs.unzip ];
      }
      ''
        mkdir -p $out
        unzip -q -o ${vanillaServer} 'META-INF/libraries/*' -d $out
        mv $out/META-INF/libraries $out/libraries
        unzip -q -o ${vanillaServer} 'META-INF/versions/26.3/server-26.3.jar' -d $out
        mv $out/META-INF/versions/26.3/server-26.3.jar $out/server.jar
        rm -rf $out/META-INF
      '';

  classpathFile = pkgs.runCommand "minecraft-fabric-classpath" { } ''
    printf '%s' "${
      pkgs.lib.concatStringsSep ":" (map toString (fabricLoaderLibs ++ [ intermediary ]))
    }" > $out
    printf ':%s' "${vanillaUnbundled}/server.jar" >> $out
    find ${vanillaUnbundled}/libraries -type f -name '*.jar' | sort | while read -r jar; do
      printf ':%s' "$jar"
    done >> $out
  '';

  server = pkgs.writeShellScriptBin "minecraft-fabric-server" ''
    export LD_LIBRARY_PATH=${
      pkgs.lib.makeLibraryPath [ pkgs.udev ]
    }''${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}
    exec ${pkgs.jdk25}/bin/java \
      -Xmx2048M -Xms2048M \
      -Dfabric.gameJarPath.server=${vanillaUnbundled}/server.jar \
      -cp "$(cat ${classpathFile})" \
      net.fabricmc.loader.impl.launch.knot.KnotServer nogui "$@"
  '';
in
{
  inherit mods server;
}
