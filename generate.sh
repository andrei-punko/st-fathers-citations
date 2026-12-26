#!/usr/bin/env bash
set -euo pipefail

script_dir="${BASH_SOURCE[0]%/*}"
if [[ "$script_dir" == "${BASH_SOURCE[0]}" ]]; then
    script_dir="."
fi
cd "$script_dir"

jar="github-pages-content-generator/target/github-pages-content-generator.jar"
if [[ ! -f "$jar" ]]; then
    echo "ERROR: JAR not found: $jar" >&2
    echo "Build it first in github-pages-content-generator with: ./mvnw package" >&2
    exit 1
fi

shopt -s nullglob
for source in src/*.txt; do
    filename="${source##*/}"
    name="${filename%.txt}"
    if [[ "$name" != "citations" ]]; then
        java -jar "$jar" "$source" templates/template.html "$name.html"
    fi
done

java -jar "$jar" src/citations.txt templates/template-index.html index.html
