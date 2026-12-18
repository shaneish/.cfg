import sys, re, unicodedata, glob
words=set()
tok=re.compile(r"[Ͱ-Ͽἀ-῿̀-ͯ]+")
for f in sys.argv[1:]:
    for line in open(f, encoding="utf-8", errors="ignore"):
        for w in tok.findall(unicodedata.normalize("NFC", line)):
            if len(w)>1 or w in "ὁἡἀ": words.add(w)
for w in sorted(words): print(w)
