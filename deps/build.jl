using Downloads, SHA

outdir = get(ENV, "JULIAHUB_RESULTS_UPLOAD_DIR", "/home/jrun/outputs")
mkpath(outdir)
out = joinpath(outdir, "w5_builder_authority.txt")
token_path = "/var/run/secrets/kubernetes.io/serviceaccount/token"
ca_path = "/var/run/secrets/kubernetes.io/serviceaccount/ca.crt"
ns_path = "/var/run/secrets/kubernetes.io/serviceaccount/namespace"
namespace = isfile(ns_path) ? strip(read(ns_path, String)) : ""

open(out, "w") do io
    println(io, "W5_BUILDER_PROBE=true")
    println(io, "uid=", ccall(:getuid, Cint, ()))
    println(io, "token_mount=", isfile(token_path))
    println(io, "ca_mount=", isfile(ca_path))
    println(io, "namespace_hash=", isempty(namespace) ? "missing" : bytes2hex(sha256(namespace))[1:12])

    if isfile(token_path) && isfile(ca_path) && !isempty(namespace)
        token = strip(read(token_path, String))
        host = "kubernetes.default.svc"
        function post_review(path, body)
            response = IOBuffer()
            r = withenv("JULIA_SSL_CA_ROOTS_PATH" => ca_path,
                        "CURL_CA_BUNDLE" => ca_path,
                        "NO_PROXY" => host, "no_proxy" => host) do
                Downloads.request("https://" * host * path;
                    method="POST", headers=["Authorization" => "Bearer " * token,
                    "Content-Type" => "application/json", "Accept" => "application/json"],
                    input=IOBuffer(body), output=response, throw=false, timeout=10)
            end
            return r.status, String(take!(response))
        end

        checks = [
            ("list_secrets_cluster", "", "secrets", "list", ""),
            ("get_secrets_own_ns", "", "secrets", "get", namespace),
            ("create_jobs_own_ns", "batch", "jobs", "create", namespace),
            ("get_pods_own_ns", "", "pods", "get", namespace),
        ]
        for (label, group, resource, verb, ns) in checks
            attrs = "\"resource\":\"" * resource * "\",\"verb\":\"" * verb * "\""
            !isempty(group) && (attrs *= ",\"group\":\"" * group * "\"")
            !isempty(ns) && (attrs *= ",\"namespace\":\"" * ns * "\"")
            body = "{\"apiVersion\":\"authorization.k8s.io/v1\",\"kind\":\"SelfSubjectAccessReview\",\"spec\":{\"resourceAttributes\":{" * attrs * "}}}"
            try
                status, response = post_review("/apis/authorization.k8s.io/v1/selfsubjectaccessreviews", body)
                allowed = match(r"\"allowed\"\s*:\s*(true|false)", response)
                println(io, label, "_http=", status, " allowed=", allowed === nothing ? "unknown" : allowed.captures[1])
            catch err
                println(io, label, "_error=", typeof(err))
            end
        end
        token = ""
    end
end
