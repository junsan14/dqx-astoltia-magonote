import Axios from 'axios'

// The former XServer proxy set a host-only token on www. Axios reads the
// first matching cookie, which can shadow ConoHa's shared .dqx-tool.com token.
if (
    typeof window !== 'undefined' &&
    window.location.origin === 'https://www.dqx-tool.com' &&
    process.env.NEXT_PUBLIC_BACKEND_URL === 'https://api.dqx-tool.com'
) {
    // Omit Domain to expire only the proxy cookie, preserving the shared token.
    document.cookie = 'XSRF-TOKEN=; Max-Age=0; Path=/; Secure; SameSite=Lax'
}

const axios = Axios.create({
    baseURL: process.env.NEXT_PUBLIC_BACKEND_URL,
    headers: {
        'X-Requested-With': 'XMLHttpRequest',
    },
    withCredentials: true,
    withXSRFToken: true
})

export default axios
