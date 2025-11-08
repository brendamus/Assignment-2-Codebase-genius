walker codeanalyzer {
    has repo_path;
    has file_content_map;
    
    can analyze_code_for_ccg from utils;
    can json.dump;
    can std.log;

    entry {
        std.log("Analyzing code to generate the Code Context Graph (CCG)...");
        
        ccg_result = analyze_code_for_ccg(repo_path, file_content_map);
        
        if (!ccg_result.length) {
            std.log("Fatal Error: CCG analysis returned empty.");
            node::repository.ccg_data = {};
            return;
        }
        
        node::repository.ccg_data = ccg_result;
        
        std.log("CCG Analysis completed. Analyzed " + ccg_result.files_analyzed.length + " files.");
    }
}