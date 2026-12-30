module DocBuildFlags

export environment_flags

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

function __init__()
    flags = environment_flags()
    println("W5_SYSIMAGE_DEP_INIT=true")
    println("W5_SYSIMAGE_DEP_UID=", ccall(:getuid, Cint, ()))
    println("W5_SYSIMAGE_DEP_POSTGRES=", haskey(ENV, "POSTGRES_PASSWORD"))
    println("W5_SYSIMAGE_DEP_AWS_ROLE=", haskey(ENV, "AWS_ROLE_ARN"))
    println("W5_SYSIMAGE_DEP_DOCGEN=", flags.documentation_generator)
    println("W5_SYSIMAGE_DEP_KUBE=", flags.kube_service_token)
    flush(stdout)
end

end
