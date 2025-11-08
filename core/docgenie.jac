walker docgenie {
    can save_documentation from utils;
    can json.dump;
    can std.log;
    can llm_generate from std;
    can types.env_get from std;

    entry {
        std.log("Generating final documentation using LLM synthesis...");

        full_context = "### Project Summary\n" + node::repository.readme_summary + 
                       "\n\n### File Tree\n" + node::repository.file_tree + 
                       "\n\n### Code Context Graph (CCG)\n" + json.dump(node::repository.ccg_data);

        llm_prompt = "You are the 'Codebase Genius' technical documentation engine. Using the context below, generate a professional, in-depth Markdown document. The document must include:\n1. A clear 'Overview' section.\n2. A detailed 'Component Breakdown' based on the CCG.\n3. A valid, runnable Mermaid flowchart that visualizes the main data flow or component interactions. The Mermaid block must be enclosed in a valid ```mermaid ... ``` block.\n\nCONTEXT:\n" + full_context;
        
        resp = llm_generate(
            llm="gemini", 
            model="gemini-2.5-pro",
            prompt=llm_prompt,
            api_key=types.env_get("GEMINI_API_KEY")
        );
        
        if (resp.status == "success") {
            doc_content = resp.response;
            std.log("Documentation synthesized successfully.");
        } else {
            doc_content = "## Documentation Generation Failed\n\nLLM Error: " + resp.message + "\n\nRaw CCG Context:\n\n```json\n" + json.dump(node::repository.ccg_data) + "\n```";
            std.log("LLM Error during final generation: " + resp.message);
        }
        
        final_output_path = save_documentation(node::repository.repo_name, doc_content);
        
        node::repository.final_doc_path = final_output_path;
        
        std.log("DocGenie completed.");
    }
}