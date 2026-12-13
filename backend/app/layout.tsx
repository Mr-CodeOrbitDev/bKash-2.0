import type { Metadata } from 'next';
export const metadata: Metadata = { title: 'Mock Auth API', description: 'Sandbox account authentication API' };
export default function RootLayout({ children }: Readonly<{ children: React.ReactNode }>) { return <html lang="en"><body style={{fontFamily:'system-ui',margin:0,padding:32}}>{children}</body></html>; }
