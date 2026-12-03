# Usage

Verify the installation:

```bash
msb doctor
```

Start a sandbox in foreground and try it:

```bash
SECRET_EXAMPLE='example-secret-value' \
msb sandbox run \
    --name=example-debian \
    --tls-intercept \
    --net-rule 'deny@bing.com:tcp:443' \
    --secret 'SECRET_EXAMPLE@httpbin.org' \
    debian:13
apt-get update && apt-get install -y \
    iproute2 \
    procps \
    bind9-dnsutils \
    curl
env
ip addr
ip route
cat /etc/resolv.conf
mount
df -h
ps -efww --forest
# try bing.com.
# NB it should fail the dns resolution because its denied by the --net-rule
#    cli arg.
dig bing.com
curl https://bing.com
# try other site.
dig ip4only.me
curl https://ip4only.me/api/
# use the SECRET_EXAMPLE secret.
# NB inside the VM the environment variable it does not actually have a value,
#    its a placeholder that is replaced inside the VM host side.
# NB only the request is intercepted, thus, if the server returns the secret,
#    like https://httpbin.org/headers does, the secret will be leaked.
echo "SECRET_EXAMPLE: $SECRET_EXAMPLE"
curl \
    --silent \
    --show-error \
    --fail-with-body \
    --header "Authorization: Bearer $SECRET_EXAMPLE" \
    https://httpbin.org/headers
# try to use the SECRET_EXAMPLE secret in the httpbingo.org site.
# NB this will fail with a 403 because that secret is only allowed for the
#    httpbin.org site by the --secret cli arg.
curl \
    --silent \
    --show-error \
    --fail-with-body \
    --header "Authorization: Bearer $SECRET_EXAMPLE" \
    https://httpbingo.org/headers
```

Open a new shell session and poke the sandbox:

```bash
msb sandbox list
msb sandbox inspect example-debian
msb sandbox logs example-debian
msb sandbox exec example-debian -- id
msb sandbox exec example-debian -- ps -efww --forest
msb image list
```

Destroy the sandbox:

```bash
msb sandbox stop example-debian
msb sandbox list
msb sandbox rm example-debian
```

# Alternatives

* [smolvm](https://github.com/smol-machines/smolvm)
* [mxc](https://github.com/microsoft/mxc)
* [box](https://github.com/strands-agents/box)
