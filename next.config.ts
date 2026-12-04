import type { NextConfig } from "next";

// The first milestone is a static-exportable web client so it can be hosted
// on Cloudflare Pages Free without a paid server/runtime.
const nextConfig: NextConfig = {
  poweredByHeader: false,
  output: "export",
};

export default nextConfig;
