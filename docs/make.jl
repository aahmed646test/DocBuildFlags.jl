using Documenter
using JuliaHubDocProbe20261219

# This intentionally reports only boolean environment properties. It does not
# read, print, hash, transmit, or save any credential or file contents.
function log_environment_signals()
    names = keys(ENV)
    platform_auth = isfile(joinpath(homedir(), ".julia", "servers", "platform.juliahub.com", "auth.toml"))
    job_token_mount = isdir("/var/run/secrets/jobsecrets")
    kube_service_token = isfile("/var/run/secrets/kubernetes.io/serviceaccount/token")
    aws_env = any(name -> startswith(name, "AWS_"), names)
    juliahub_env = any(name -> startswith(name, "JULIAHUB_"), names)
    docgen_auth_env = haskey(ENV, "DOCGEN_AUTH_TOKEN") || haskey(ENV, "DOCGEN_AUTH_FILE")
    println("JHDP_V1 platform_auth=", platform_auth,
            " job_token_mount=", job_token_mount,
            " kube_service_token=", kube_service_token,
            " aws_env=", aws_env,
            " juliahub_env=", juliahub_env,
            " docgen_auth_env=", docgen_auth_env)
end

log_environment_signals()

makedocs(
    modules = [JuliaHubDocProbe20261219],
    sitename = "JuliaHubDocProbe20261219",
    pages = ["Home" => "index.md"],
)
