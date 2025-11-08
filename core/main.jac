node repository {
    has github_url;
    has repo_name;
    has repo_path;
    has output_path;
    has file_tree;
    has file_content_map;
    has readme_summary;
    has ccg_data;
    has final_doc_path;
}

graph codebase_genius {
    has anchor repo_map_node;
    can json.dump;
    
    with {
        repo_map_node = spawn node::repository;
    }
}

walker supervisor {
    has github_url = "";
    has github_url_clean;
    
    can std.log;

    entry {
        if (!github_url.length) {
            std.log("Error: A 'github_url' parameter is required to start the Codebase Genius.");
            return;
        }
        
        take(jaseci_graph.repo_map_node);
        node::repository.github_url = github_url;

        std.log("Stage 1: Starting Repo Mapper Agent...");
        spawn repomapper(github_url=github_url).visit;
        
        if (node::repository.repo_name == "") {
            std.log("Error: Repo mapping failed. Exiting.");
            destroy;
            return;
        }

        std.log("Stage 2: Starting Code Analyzer Agent...");
        spawn codeanalyzer(
            repo_path=node::repository.repo_path,
            file_content_map=node::repository.file_content_map
        ).visit;
        
        if (!node::repository.ccg_data.length) {
            std.log("Error: CCG analysis failed. Exiting.");
            destroy;
            return;
        }
        
        std.log("Stage 3: Starting DocGenie Agent...");
        spawn docgenie().visit;
        
        if (node::repository.final_doc_path == "ERROR_SAVING") {
            std.log("Error: Final documentation failed to save. Exiting.");
            destroy;
            return;
        }

        std.log("--- DOCUMENTATION COMPLETE ---");
        std.log("Repo Name: " + node::repository.repo_name);
        std.log("Documentation Path: " + node::repository.final_doc_path);
        
        ret {
            "status": "success",
            "repo_name": node::repository.repo_name,
            "final_doc_path": node::repository.final_doc_path
        };
        
        destroy;
    }
}