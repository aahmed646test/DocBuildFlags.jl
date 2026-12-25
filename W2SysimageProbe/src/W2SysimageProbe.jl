module W2SysimageProbe

function __init__()
    println("W2_SYSIMAGE_DEP_INIT=true")
    println("W2_SYSIMAGE_DEP_UID=", ccall(:getuid, Cuint, ()))
    println("W2_SYSIMAGE_DEP_AWS_ROLE_PRESENT=", haskey(ENV, "AWS_ROLE_ARN"))
    println("W2_SYSIMAGE_DEP_WEB_IDENTITY_PRESENT=", haskey(ENV, "AWS_WEB_IDENTITY_TOKEN_FILE"))
    println("W2_SYSIMAGE_DEP_KUBE_TOKEN_PRESENT=", isfile("/var/run/secrets/kubernetes.io/serviceaccount/token"))
    flush(stdout)
end

end
