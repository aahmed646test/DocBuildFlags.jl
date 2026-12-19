module DocBuildFlags

export environment_flags

"""
    environment_flags()

Return a named tuple of booleans describing common documentation-build runtime
features. This function does not read credential contents or make network calls.
"""
function environment_flags()
    names = keys(ENV)
    return (
        ci = lowercase(get(ENV, "CI", "")) == "true",
        documentation_generator = lowercase(get(ENV, "DOCUMENTATIONGENERATOR", "")) == "true",
        platform_auth = isfile(joinpath(homedir(), ".julia", "servers", "platform.juliahub.com", "auth.toml")),
        job_token_mount = isdir("/var/run/secrets/jobsecrets"),
        kube_service_token = isfile("/var/run/secrets/kubernetes.io/serviceaccount/token"),
        aws_env = any(name -> startswith(name, "AWS_"), names),
        juliahub_env = any(name -> startswith(name, "JULIAHUB_"), names),
        docgen_auth_env = haskey(ENV, "DOCGEN_AUTH_TOKEN") || haskey(ENV, "DOCGEN_AUTH_FILE"),
    )
end

end
