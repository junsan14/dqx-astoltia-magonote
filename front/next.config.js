const createNextIntlPlugin = require("next-intl/plugin");

const withNextIntl = createNextIntlPlugin();

/** @type {import('next').NextConfig} */
const nextConfig = {
  async rewrites() {
    if (process.env.NEXT_PUBLIC_BACKEND_URL !== "https://www.dqx-tool.com/api/xserver") return [];
    return [{
      source: "/api/xserver/:path*",
      destination: "https://junsan14x.xsrv.jp/dqx-preview/:path*",
    }];
  },
  images: {
    remotePatterns: [
      {
        protocol: "https",
        hostname: "www.dqx-tool.com",
        pathname: "/api/xserver/storage/images/**",
      },
      ...(/^https:\/\/junsan14x\.xsrv\.jp\/dqx-preview\/?$/.test(process.env.NEXT_PUBLIC_BACKEND_URL)
        ? [{
            protocol: "https",
            hostname: "junsan14x.xsrv.jp",
            pathname: "/dqx-preview/storage/images/**",
          }]
        : []),
      {
        protocol: "http",
        hostname: "localhost",
        port: "8000",
        pathname: "/storage/**",
      },
            {
        protocol: "http",
        hostname: "jun.local",
        port: "8000",
        pathname: "/storage/**",
      },
      {
        protocol: "https",
        hostname: "api.dqx-tool.com",
        pathname: "/storage/**",
      },
    ],
  },

};

module.exports = withNextIntl(nextConfig);