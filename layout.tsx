import type { Metadata } from "next";
import "./globals.css";

export const metadata: Metadata = {
  title: "EpicStream — Your entertainment, together",
  description: "Discover, organise and watch your authorised media in one place.",
};

export default function RootLayout({ children }: Readonly<{ children: React.ReactNode }>) {
  return <html lang="en"><body>{children}</body></html>;
}
