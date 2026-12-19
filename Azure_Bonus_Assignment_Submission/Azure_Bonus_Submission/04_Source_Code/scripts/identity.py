import urllib.request as u, json,sys,hashlib
req=u.Request('http://169.254.169.254/metadata/identity/oauth2/token?api-version=2018-02-01&resource=https%3A%2F%2Fstorage.azure.com%2F',headers={'Metadata':'true'})
token=json.load(u.urlopen(req))['access_token']
base='https://'+sys.argv[1]+'.blob.core.windows.net/wheel-exports/'
for method,obj in [('GET','history.csv'),('PUT','denied-test.csv')]:
 req=u.Request(base+obj,method=method,headers={'Authorization':'Bearer '+token,'x-ms-version':'2023-11-03','x-ms-blob-type':'BlockBlob','If-None-Match':'*'},data=None if method=='GET' else b'demo')
 if method=='GET': req.remove_header('If-none-match')
 try:
  with u.urlopen(req) as res:print(method,obj,res.status,hashlib.sha256(res.read()).hexdigest())
 except u.HTTPError as ex:print(method,obj,ex.code,ex.headers.get('x-ms-error-code'))


