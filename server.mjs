import { createServer } from 'node:http';
import { readFile } from 'node:fs/promises';
import { extname, join, normalize } from 'node:path';
const root=process.cwd();
createServer(async(req,res)=>{try{const url=new URL(req.url,'http://localhost');const path=normalize(decodeURIComponent(url.pathname)).replace(/^\.\.(\/|\\)/,'');const file=join(root,path==='/'?'index.html':path);const data=await readFile(file);const types={'.html':'text/html; charset=utf-8','.js':'text/javascript','.css':'text/css','.json':'application/json'};res.writeHead(200,{'content-type':types[extname(file)]||'application/octet-stream','cache-control':'no-cache'});res.end(data);}catch{res.writeHead(404);res.end('Not found')}}).listen(3002,'0.0.0.0',()=>console.log('Vesperhold listening on http://localhost:3002'));
