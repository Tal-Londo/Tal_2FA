import tkinter as tk
import hmac
import hashlib
import base64
import time
import struct

# Parse otpauth URI
URI = "otpauth://totp/Passkou?secret=6shyg3uens2sh5slhey3dmh47skvgq5y&issuer=Test"

def parse_uri(uri):
    path_and_query = uri[15:]
    query_idx = path_and_query.index('?')
    label = path_and_query[:query_idx]
    query = path_and_query[query_idx + 1:]
    name = label
    issuer = ""
    if ':' in label:
        colon_idx = label.index(':')
        issuer = label[:colon_idx]
        name = label[colon_idx + 1:]
    pairs = query.split('&')
    secret = ""
    alg = "SHA1"
    digits = 6
    period = 30
    for pair in pairs:
        k, v = pair.split('=', 1)
        if k == 'secret':
            secret = v
        elif k == 'issuer':
            issuer = v
        elif k == 'algorithm':
            alg = v
        elif k == 'digits':
            digits = int(v)
        elif k == 'period':
            period = int(v)
    return name, issuer, secret, alg, digits, period

def base32_decode(s):
    s = s.upper().replace('=', '').replace(' ', '').replace('-', '')
    alphabet = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ234567'
    output = bytearray()
    buffer = 0
    bits_left = 0
    for c in s:
        if c not in alphabet:
            continue
        val = alphabet.index(c)
        buffer = (buffer << 5) | val
        bits_left += 5
        if bits_left >= 8:
            bits_left -= 8
            output.append((buffer >> bits_left) & 0xFF)
    return bytes(output)

def int_to_bytes_be(val):
    return struct.pack('>Q', val)

def dynamic_truncation(hmac_result):
    offset = hmac_result[-1] & 0x0F
    binary = ((hmac_result[offset] & 0x7F) << 24) | \
             ((hmac_result[offset + 1] & 0xFF) << 16) | \
             ((hmac_result[offset + 2] & 0xFF) << 8) | \
             (hmac_result[offset + 3] & 0xFF)
    return binary

def compute_totp(secret, alg, digits, period):
    key = base32_decode(secret)
    now_sec = int(time.time())
    counter = now_sec // period
    counter_bytes = int_to_bytes_be(counter)

    hash_algo = hashlib.sha1
    if alg == 'SHA256':
        hash_algo = hashlib.sha256
    elif alg == 'SHA512':
        hash_algo = hashlib.sha512

    hmac_result = hmac.new(key, counter_bytes, hash_algo).digest()
    offset = hmac_result[-1] & 0x0F
    truncated = dynamic_truncation(hmac_result)
    otp = truncated % (10 ** digits)

    return {
        'name': NAME, 'issuer': ISSUER, 'secret': secret,
        'alg': alg, 'digits': digits, 'period': period,
        'key_len': len(key), 'key_hex': key.hex(),
        'now_sec': now_sec, 'counter': counter,
        'counter_hex': counter_bytes.hex(),
        'hmac_len': len(hmac_result), 'hmac_hex': hmac_result.hex(),
        'offset': offset, 'truncated': truncated, 'otp': otp,
        'code': str(otp).zfill(digits)
    }

NAME, ISSUER, SECRET, ALG, DIGITS, PERIOD = parse_uri(URI)

root = tk.Tk()
root.title("TOTP Debug - Python Reference")
root.configure(bg='#1a1a2e')
root.geometry("500x420")

labels = {}
row = 0

def make_row(text, value_color='#00cc66'):
    global row
    lbl = tk.Label(root, text="", font=('Consolas', 11),
                   bg='#1a1a2e', fg='#888888', anchor='w', justify='left')
    lbl.grid(row=row, column=0, sticky='w', padx=12, pady=1)
    labels[row] = lbl
    row += 1
    return lbl

tk.Label(root, text="Python TOTP Reference (vs HarmonyOS)", font=('Consolas', 13, 'bold'),
         bg='#1a1a2e', fg='#C0B8E0').grid(row=row, column=0, sticky='w', padx=12, pady=(10, 6))
row += 1

fields = [
    ('Name: {}  Issuer: {}', ['name', 'issuer']),
    ('Secret: {} (len: {})', ['secret', 'key_len']),
    ('Key bytes: {}', ['key_hex']),
    ('Time: {}  Counter: {}', ['now_sec', 'counter']),
    ('Counter bytes: {}', ['counter_hex']),
    ('HMAC({}): len={}', ['alg', 'hmac_len']),
    ('HMAC hex: {}', ['hmac_hex']),
    ('Offset: {}  Truncated: {}', ['offset', 'truncated']),
    ('OTP raw: {}  % 10^{} = {}', ['otp', 'digits', 'code']),
    ('', []),
    ('FINAL CODE: {}', ['code']),
]

field_widgets = []
for fmt_str, keys in fields:
    lbl = make_row('')
    field_widgets.append((lbl, fmt_str, keys))

def update():
    data = compute_totp(SECRET, ALG, DIGITS, PERIOD)
    for lbl, fmt_str, keys in field_widgets:
        vals = [data.get(k, '?') for k in keys]
        text = fmt_str.format(*vals)
        color = '#00cc66'
        if 'FINAL CODE' in fmt_str:
            color = '#00cc66'
            lbl.configure(font=('Consolas', 18, 'bold'))
        else:
            lbl.configure(font=('Consolas', 11))
        lbl.configure(text=text, fg=color)
    root.after(200, update)

update()
root.mainloop()
