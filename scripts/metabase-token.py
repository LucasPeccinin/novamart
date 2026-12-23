# You'll need to install PyJWT via pip 'pip install PyJWT' or your project packages file

import jwt
import time


METABASE_SECRET_KEY = "c6cf9b4aa7a63f677f56d633e057ab182141d8252944bca746fbd456eac1ed13"

payload = {
  "resource": {"dashboard": 2},
  "params": {
    
  },
  "exp": round(time.time()) + (60 * 10) # 10 minute expiration
}
token = jwt.encode(payload, METABASE_SECRET_KEY, algorithm="HS256")

print(token)