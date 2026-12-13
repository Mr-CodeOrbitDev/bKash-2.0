import { SignJWT, jwtVerify } from 'jose';

function secret() {
  const value=process.env.JWT_SECRET;
  if(!value||value.length<32)throw new Error('JWT_SECRET must contain at least 32 characters');
  return new TextEncoder().encode(value);
}
export async function issueToken(payload:{sub:string;role:'admin'|'user'}) {
  return new SignJWT({role:payload.role}).setProtectedHeader({alg:'HS256'}).setSubject(payload.sub).setIssuedAt().setExpirationTime(payload.role==='admin'?'8h':'12h').sign(secret());
}
export async function readToken(request:Request) {
  const header=request.headers.get('authorization')||'';
  if(!header.startsWith('Bearer '))return null;
  try{const {payload}=await jwtVerify(header.slice(7),secret());return payload;}catch{return null;}
}
export async function requireAdmin(request:Request) {const payload=await readToken(request);return payload?.role==='admin'?payload:null;}
export function json(data:unknown,status=200) {
  const origin=process.env.CORS_ORIGIN||'*';
  return Response.json(data,{status,headers:{'Cache-Control':'no-store','Access-Control-Allow-Origin':origin,'Access-Control-Allow-Methods':'GET,POST,PATCH,DELETE,OPTIONS','Access-Control-Allow-Headers':'Content-Type, Authorization','Vary':'Origin'}});
}
export function options(){return new Response(null,{status:204,headers:{'Access-Control-Allow-Origin':process.env.CORS_ORIGIN||'*','Access-Control-Allow-Methods':'GET,POST,PATCH,DELETE,OPTIONS','Access-Control-Allow-Headers':'Content-Type, Authorization','Access-Control-Max-Age':'86400','Vary':'Origin'}});}
