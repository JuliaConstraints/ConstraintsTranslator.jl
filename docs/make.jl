using Documenter, ConstraintsTranslator

makedocs(;
    sitename = "ConstraintsTranslator.jl",
    modules = [ConstraintsTranslator],
    remotes = nothing,
    format = Documenter.HTML(prettyurls = false, edit_link = nothing, repolink = nothing),
    pages = ["Translation" => "index.md", "API and migration" => "reference.md"],
)
