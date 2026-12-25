# Gradle can't recompile build scripts when its caches folder is a symlink,
# so point it straight at the real location on /mnt/data.
if test -d /mnt/data/gradle-home
    set -gx GRADLE_USER_HOME /mnt/data/gradle-home
end
