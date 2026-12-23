#!/bin/bash

# Function to extract the first title from a markdown file
extract_title() {
    local file="$1"
    grep -m 1 '^# ' "$file" | sed 's/^# //'
}

# Function to read the contents of a .title file
read_title_file() {
    local file="$1"
    cat "$file"
}

process_sections() {
    local file_path="$1"
    local title="$2"
    local indent="$3"
    local output_file="$4"
    local root_dir="$5"
    local rel_file_path="${file_path#"$root_dir"/}"

    echo "${indent}- \"${title}\":" >> "$output_file"
    indent="$indent  "
    echo "${indent}- \"Introduction\": ${rel_file_path}" >> "$output_file"

    # Extract only section links that start with /sections and end in .md
    grep -oE '\[[^]]+\]\(/sections[^)]*\.md\)' "$file_path" | while IFS= read -r section_link; do
        [ -z "$section_link" ] && continue

        title=$(printf '%s' "$section_link" | sed -E 's/^\[([^]]+)\]\((\/sections[^)]*\.md)\)$/\1/')
        link=$(printf '%s' "$section_link" | sed -E 's/^\[([^]]+)\]\(\/(sections[^)]*\.md)\)$/\2/')

        if [ -z "$title" ] || [ -z "$link" ]; then
            continue
        fi

        echo "${indent}- \"${title}\": ${link}" >> "$output_file"
    done
}

process_folder() {
    local folder="$1"
    local indent="$2"
    local lookup_name="$3"
    local output_file="$4"
    local root_dir="$5"
    
    local title;
    local file_path
    title=$(basename "$folder")
    file_path="$folder/index.md"

    if [ "$lookup_name" = true ]; then
        if [ -f "$file_path" ]; then
            title=$(extract_title "$file_path")
        else
            echo "Failed to generate nav tree. Directory does not contain an index.md file"
            exit 2
        fi
    fi    

    
    local rel_file_path
    rel_file_path="${file_path#"$root_dir"/}"

    # First check if there are sections
    if ! grep -qE '\[[^]]+\]\(/sections[^)]*\.md\)' "$file_path"; then
        echo "${indent}- \"${title}\": ${rel_file_path}" >> "$output_file"
    else
        process_sections "$file_path" "$title" "$indent" "$output_file" "$root_dir"
    fi
}

# Function to generate nav tree
generate_nav_tree() {
    local dir="$1"
    local indent="$2"
    local output_file="$3"
    local root_dir="$4"

    # Read the sorted records produced below: priority, display title, and path.
    while IFS=$'\t' read -r sort_priority title entry; do
        if [ -d "$entry" ]; then
            local folder_name
            local version_folder

            folder_name=$(basename "$entry")
            if [ "$folder_name" = "0-intro" ]; then
                process_folder "$entry" "$indent" true "$output_file" "$root_dir"
                continue
            fi
            
            # Does the current folder have version subfolders
            version_folders=$(find "$entry" -maxdepth 1 -type d -name '[0-9][0-9][0-9][0-9][0-1][0-9][0-3][0-9]' -prune | sort)
                        
            if [ -n "$version_folders" ]; then
                versions=$(echo "$version_folders" | wc -l)
                
                if [ "$versions" = 1 ]; then
                    # There is only a single version

                    version_folder=$version_folders
                    process_folder "$version_folder" "$indent" true "$output_file" "$root_dir" 

                    continue
                else
                    # There are multiple versions

                    # Print the name of the current folder
                    title=$folder_name
                    if [ -f "$entry/.title" ]; then
                        title=$(read_title_file "$entry/.title")
                    fi
                    
                    echo "${indent}- ${title}:" >> "$output_file"

                    # Print the latest version subfolder
                    latest_version=$(echo "$version_folders" | tail -n 1)
                    file_path="$latest_version/index.md"
                    rel_file_path="${file_path#$root_dir/}"
                    echo "  ${indent}- Latest Version: ${rel_file_path}" >> "$output_file"
                    
                    # Print the older version subfolders
                    echo "  ${indent}- Older Versions:" >> "$output_file"
                    older_versions=$(echo "$version_folders" | head -n -1)

                    while IFS= read -r version_folder; do
                        process_folder "$version_folder" "    $indent" false "$output_file" "$root_dir"
                    done <<< "$older_versions"

                    continue
                fi
            fi

            # Continue traversing the folder structure
            title=$folder_name
            if [ -f "$entry/.title" ]; then
                title=$(read_title_file "$entry/.title")
            fi
            
            echo "${indent}- ${title}:" >> "$output_file"
            generate_nav_tree "$entry" "  $indent" "$output_file" "$root_dir"
        fi
    done < <(
        # Build tab-separated sort records so directory names are ordered by
        # their .title value, with the directory path as a stable tie-breaker.
        for entry in "$dir"/*; do
            [ -d "$entry" ] || continue

            folder_name=$(basename "$entry")
            title=$folder_name
            if [ -f "$entry/.title" ]; then
                title=$(read_title_file "$entry/.title")
            fi

            sort_priority=1
            [ "$folder_name" = "0-intro" ] && sort_priority=0
            printf '%s\t%s\t%s\n' "$sort_priority" "$title" "$entry"
        done |
            # Sort by priority, then title, then path. Case-insensitive C
            # locale sorting keeps the generated navigation deterministic.
            LC_ALL=C sort -f -t $'\t' -k1,1n -k2,2 -k3,3
    )
}

# Main script
main() {
    local root_dir="$1"
    local output_file="$2"
    local top_level_dirs=("reference-architectures" "best-practices" "guides" "pathways" "learning-assets" "tools")

    if [ -z "$root_dir" ] || [ -z "$output_file" ]; then
        echo "Usage: $0 <root_directory> <output_file>"
        exit 1
    fi

    echo "nav:" >> "$output_file"
    echo "  - Home: index.md" >> "$output_file"
    
    for top_dir in "${top_level_dirs[@]}"; do
        if [ -d "$root_dir/$top_dir" ]; then
            local folder_name

            folder_name="$root_dir/$top_dir"
            if [ -f "$root_dir/$top_dir/.title" ]; then
                folder_name=$(read_title_file "$root_dir/$top_dir/.title")
            fi

            echo "  - $folder_name:" >> "$output_file"
            generate_nav_tree "$root_dir/$top_dir" "    " "$output_file" "$root_dir"
        fi
    done

    echo "  - Contributing: contributing.md" >> "$output_file"
    echo "  - Glossary: glossary.md" >> "$output_file"
    echo "  - Search: search.md" >> "$output_file"
}

main "$@"