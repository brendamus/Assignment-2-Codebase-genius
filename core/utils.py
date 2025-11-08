import os
import shutil
from pathlib import Path
import json
from git import Repo
import re

CLONE_DIR = "cloned_repos"
OUTPUT_DIR = "outputs"

def clean_repo_name(url: str) -> str:
    match = re.search(r'/([^/]+/[^/]+?)(\.git)?$', url)
    if match:
        repo_name = Path(match.group(1)).name
        return repo_name
    return "unknown_repo"

def clone_repo(github_url: str) -> dict:
    repo_name = clean_repo_name(github_url)
    repo_path = Path(CLONE_DIR) / repo_name
    output_path = Path(OUTPUT_DIR) / repo_name
    
    if repo_path.exists():
        shutil.rmtree(repo_path)
    if output_path.exists():
        shutil.rmtree(output_path)
        
    os.makedirs(repo_path, exist_ok=True)
    os.makedirs(output_path, exist_ok=True)

    try:
        Repo.clone_from(github_url, repo_path)
    except Exception:
        return {}

    file_tree = []
    file_content_map = {}
    
    IGNORED_DIRS = {'.git', CLONE_DIR, OUTPUT_DIR, '__pycache__', '.venv'}
    IGNORED_EXTENSIONS = {'.md', '.gitignore', '.yaml', '.json', '.txt', '.log'}
    
    for item in repo_path.rglob('*'):
        relative_path = item.relative_to(repo_path)
        
        if any(part.startswith('.') for part in relative_path.parts) or \
           item.is_dir() and item.name in IGNORED_DIRS:
            continue
            
        if item.is_file():
            if item.suffix.lower() in IGNORED_EXTENSIONS and item.name.lower() != 'readme.md':
                continue
                
            file_tree.append(str(relative_path))
            
            try:
                with open(item, 'r', encoding='utf-8') as f:
                    file_content_map[str(relative_path)] = f.read()
            except UnicodeDecodeError:
                file_content_map[str(relative_path)] = "[BINARY CONTENT SKIPPED]"

    result = {
        "repo_name": repo_name,
        "repo_path": str(repo_path),
        "output_path": str(output_path),
        "file_tree": "\n".join(file_tree),
        "file_content_map": file_content_map
    }
    
    return result

def analyze_code_for_ccg(repo_path: str, file_content_map: dict) -> dict:
    
    ccg_data = {
        "summary": "CCG analysis required. This is the output placeholder for real parsing.",
        "files_analyzed": list(file_content_map.keys()),
        "ccg_structure": {
            "function_main": {
                "file": "main.py",
                "calls": ["helper_function"],
                "complexity": 4
            }
        }
    }
    
    return ccg_data

def save_documentation(repo_name: str, doc_content: str) -> str:
    output_dir = Path(OUTPUT_DIR) / repo_name
    output_file = output_dir / "docs.md"
    
    os.makedirs(output_dir, exist_ok=True)
    
    try:
        with open(output_file, 'w', encoding='utf-8') as f:
            f.write(doc_content)
        return str(output_file)
    except Exception:
        return "ERROR_SAVING"