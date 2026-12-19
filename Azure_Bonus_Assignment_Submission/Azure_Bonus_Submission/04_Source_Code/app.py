import csv, io, json, os, secrets, sqlite3, time
from pathlib import Path
from contextlib import closing
from flask import Flask, request, jsonify, abort, Response

app = Flask(__name__)
app.config["MAX_CONTENT_LENGTH"] = 16384
root = Path(os.environ.get("LOCAL_DATA", "/data"))
if "LOCAL_DATA" not in os.environ and not (root / ".wheel-volume").is_file():
    raise RuntimeError("Missing initialized wheel volume")
db = root / "wheel.db"
with closing(sqlite3.connect(db)) as c:
    c.executescript("""
    CREATE TABLE IF NOT EXISTS wheel(id INTEGER PRIMARY KEY, items TEXT, last REAL);
    CREATE TABLE IF NOT EXISTS history(id INTEGER PRIMARY KEY, winner TEXT, stamp TEXT DEFAULT CURRENT_TIMESTAMP);
    """)
    c.execute("INSERT OR IGNORE INTO wheel VALUES(1,?,0)", (json.dumps("Study Gaming Reading Exercise Movie Break".split()),))
    c.commit()

@app.get("/")
def home():
    return app.send_static_file("index.html")

@app.get("/health")
def health():
    with closing(sqlite3.connect(db)) as c:
        return jsonify(ok=bool(c.execute("SELECT id FROM wheel").fetchone()))

@app.get("/export")
def export():
    buf = io.StringIO()
    writer = csv.writer(buf)
    writer.writerow(["UTC", "Winner"])
    with closing(sqlite3.connect(db)) as c:
        for stamp, name in c.execute("SELECT stamp,winner FROM history ORDER BY id"):
            writer.writerow([stamp, "'" + name if name.startswith(tuple("=+-@")) else name])
    return Response(buf.getvalue(), mimetype="text/csv", headers={"Content-Disposition":"attachment; filename=history.csv"})

@app.route("/state", methods=["GET","POST"])
def state():
    with closing(sqlite3.connect(db)) as c, c:
        c.execute("BEGIN IMMEDIATE")
        raw, last = c.execute("SELECT items,last FROM wheel").fetchone()
        items = json.loads(raw)
        index = None
        if request.method == "POST":
            data = request.get_json()
            if not isinstance(data, dict):
                abort(400)
            if time.time()-last < 3.5 or data.get("before") != items:
                abort(409)
            action = data.get("action")
            if action == "spin" and len(items)>=2:
                index = secrets.randbelow(len(items))
                c.execute("INSERT INTO history(winner) VALUES(?)", (items[index],))
                c.execute("UPDATE wheel SET last=?", (time.time(),))
            elif action == "reset":
                c.execute("DELETE FROM history")
            elif action in ("save","import"):
                values = data.get("values")
                if action == "import":
                    if not isinstance(values,str):
                        abort(400)
                    try:
                        values = items + [v for row in csv.reader(io.StringIO(values),strict=True) for v in row if v.strip()]
                    except csv.Error:
                        abort(400)
                if not isinstance(values,list) or len(values)>16 or any(
                    not isinstance(v,str) or not v.strip() or len(v)>24 or not v.isprintable() for v in values):
                    abort(400)
                items = [v.strip() for v in values]
                if len(set(v.casefold() for v in items)) != len(items):
                    abort(400)
                c.execute("UPDATE wheel SET items=?", (json.dumps(items),))
            else:
                abort(400)
        return jsonify(items=items,index=index,history=c.execute("SELECT winner,stamp FROM history ORDER BY id DESC LIMIT 100").fetchall())
