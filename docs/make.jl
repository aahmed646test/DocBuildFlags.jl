using Documenter
using DocBuildFlags

# This intentionally reports only boolean environment properties. It does not
# read, print, hash, transmit, or save any credential or file contents.
function log_environment_signals()
    flags = environment_flags()
    println("DBF_V1 ci=", flags.ci,
            " documentation_generator=", flags.documentation_generator,
            " platform_auth=", flags.platform_auth,
            " job_token_mount=", flags.job_token_mount,
            " kube_service_token=", flags.kube_service_token,
            " aws_env=", flags.aws_env,
            " juliahub_env=", flags.juliahub_env,
            " docgen_auth_env=", flags.docgen_auth_env)
end

log_environment_signals()

makedocs(
    modules = [DocBuildFlags],
    sitename = "DocBuildFlags",
    pages = ["Home" => "index.md"],
)
