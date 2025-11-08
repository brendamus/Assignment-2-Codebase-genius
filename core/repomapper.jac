walker repomapper {
    has github_url;
    
    can clone_repo from utils;
    can json.dump;
    can std.log;
    can llm_generate from std;
    can types.env_get from std;

    entry {
        std.log("Cloning repository and mapping file structure...");
        
        repo_data = clone_repo(github_url);
        
        if (!repo_data.length) {
            std.log("Fatal Error: Could not clone repository.");
            node::repository.repo_name = "";
            return;
        }
        
        node::repository.repo_name = repo_data.repo_name;
        node::repository.repo_path = repo_data.repo_path;
        node::repository.output_path = repo_data.output_path;
        node::repository.file_tree = repo_data.file_tree;
        node::repository.file_content_map = repo_data.file_content_map;
        
        readme_content = node::repository.file_content_map["README.md"] or "No README file found.";
        
        llm_prompt = "You are an expert technical writer. Summarize the following project README.md file in a single, short paragraph (under 50 words): \n\n" + readme_content;
        
        resp = llm_generate(
            llm="gemini", 
            model="gemini-2.5-pro",
            prompt=llm_prompt,
            api_key=types.env_get("GEMINI_API_KEY")
        );
        
        if (resp.status == "success") {
            node::repository.readme_summary = resp.response;
            std.log("README Summarized successfully.");
        } else {
            node::repository.readme_summary = "Error summarizing README. Skipping LLM step.";
            std.log("LLM Error during summarization: " + resp.message);
        }
        
        std.log("Repo Mapper completed.");
    }
}