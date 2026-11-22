# shellcheck shell=bash

. "${APPS_LIB}/strict-mode.bash"

dt_args_to_tree() {
  while (( $# > 0 )); do
    case "$1" in
      (--*=*)
        printf '%s\n' "${1#--}"
        shift
        ;;
      (-*=*)
        printf '%s\n' "${1#-}"
        shift
        ;;
      (--*)
        printf '%s\n' "${1#--}=true"
        shift
        ;;
      (-*)
        printf '%s\n' "${1#-}=true"
        shift
        ;;
      (*)
        printf '%s\n' "$1"
        shift
        ;;  
    esac
  done
}

dt_parse_to_tree() {
  local input_code=""
  input_code="$1"
  shift

  # 1. Lexical cleaning and normalization
  # Replace semicolons with newlines (they act as statement separators)
  input_code="${input_code//;/$'\n'}"
  
  # Remove spaces around equality signs (e.g., .src = 'logo.png' -> .src='logo.png')
  local prev_code=""
  while [[ "${input_code}" == *[[:space:]]=[[:space:]]* || "${input_code}" == *=[[:space:]]* || "${input_code}" == *[[:space:]]=* ]]; do
    prev_code="${input_code}"
    input_code="${input_code//[[:space:]]=[[:space:]]/=}"
    input_code="${input_code//=[[:space:]]/=}"
    input_code="${input_code//[[:space:]]=/=}"
    [[ "${input_code}" == "${prev_code}" ]] && break
  done

  # 2. Token extraction (Tokenization)
  local -a tokens=()
  
  # Regular expression matches:
  # - '[^']*' : text wrapped in single quotes (preserves internal spaces)
  # - [^[:space:])]*\( : words ending with an opening parenthesis (e.g., `body(`, `p(`, `var=p(`)
  # - [^[:space:]()]+ : any other standalone words or attributes (.id='main')
  # - [()] : standalone structural parentheses
  local re="('[^']*'|[^[:space:])]*\(|[^[:space:]()]+|\(|\))"
  
  while [[ "${input_code}" =~ ${re} ]]; do
    local match="${BASH_REMATCH[1]}"
    tokens+=("${match}")
    input_code="${input_code#*"${match}"}"
  done

  # 3. Tree construction using pure case pattern matching
  local -a tree=()
  local token=""

  for token in "${tokens[@]}"; do
    # Trim edge spaces for safety
    token="${token#"${token%%[![:space:]]*}"}"
    token="${token%"${token##*[![:space:]]}"}"

    if [[ -z "${token}" ]]; then
      continue
    fi

    case "${token}" in
      # Closing parenthesis
      (")")
        tree+=(")")
        ;;

      # Case 1: Named element, e.g., named_element=p(
      (*"="*"(")
        tree+=("${token}")
        ;;

      # Case 2: Syntactic sugar for ID with parenthesis, e.g., #anon_with_id(
      ("#"*"(")
        local id_name="${token#\#}"
        id_name="${id_name%\(}"
        tree+=("(")
        tree+=(".id='${id_name}'")
        ;;

      # Case 3: Syntactic sugar for class with parenthesis, e.g., @anon_with_class(
      ("@"*"(")
        local class_name="${token#@}"
        class_name="${class_name%\(}"
        tree+=("(")
        tree+=(".class='${class_name}'")
        ;;

      # Case 4: Clean anonymous opening parenthesis
      ("(")
        tree+=("(")
        ;;

      # Case 5: Tag with inline attributes, e.g., div#main@content( or body(
      (*"(")
        local clean_tag="${token%\(}"
        
        local base_tag="${clean_tag%%#*}"
        base_tag="${base_tag%%@*}"
        
        local rem="${clean_tag#*#}"
        local id_val=""
        case "${clean_tag}" in
          (*"#"*)
            id_val="${rem%%@*}"
            ;;
        esac
        
        local class_val=""
        case "${clean_tag}" in
          (*"@"*)
            class_val="${clean_tag#*@}"
            ;;
        esac

        tree+=("${base_tag}(")
        if [[ -n "${id_val}" ]]; then
          tree+=(".id='${id_val}'")
        fi
        if [[ -n "${class_val}" ]]; then
          tree+=(".class='${class_val}'")
        fi
        ;;

      # Case 6: Universal attribute processing (e.g., .id='main', .src='logo.png')
      (\.*=*)
        local attr_name="${token%%=*}"
        local attr_val="${token#*=}"
        
        attr_val="${attr_val#\'}"
        attr_val="${attr_val%\'}"
        attr_val="${attr_val#\"}"
        attr_val="${attr_val%\"}"
        
        tree+=("${attr_name}='${attr_val}'")
        ;;

      # Case 7: Standalone unquoted ID (e.g., #main)
      ("#"*)
        local val="${token#\#}"
        tree+=(".id='${val}'")
        ;;

      # Case 8: Standalone unquoted class (e.g., @content)
      ("@"*)
        local val="${token#@}"
        tree+=(".class='${val}'")
        ;;

      # Case 9: All other elements (quoted strings like '#main', '@content', 'Sveiki!')
      (*)
        tree+=("${token}")
        ;;
    esac
  done

  # Output the generated tree array element by element
  printf '%s\n' "${tree[@]}"
}