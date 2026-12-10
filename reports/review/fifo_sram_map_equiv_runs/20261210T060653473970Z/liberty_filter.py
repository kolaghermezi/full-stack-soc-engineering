"""Remove excluded cell groups, preserving all remaining Liberty text."""
import re
import fnmatch

def cell_groups(text):
    masked=list(text);i=0
    while i<len(text):
        if text.startswith('/*',i):
            end=text.find('*/',i+2)
            if end<0:raise ValueError('Unterminated Liberty comment')
            end+=2
        elif text.startswith('//',i):
            end=text.find('\n',i+2)
            if end<0:end=len(text)
        elif text[i]=='"':
            end=i+1
            while end<len(text):
                if text[end]=='\\':end+=2;continue
                if text[end]=='"':end+=1;break
                end+=1
            else:raise ValueError('Unterminated Liberty string')
        else:i+=1;continue
        for j in range(i,min(end,len(text))):
            if text[j]!='\n':masked[j]=' '
        i=end
    masked=''.join(masked);groups=[]
    for m in re.finditer(r'\bcell\s*\(',masked):
        header=re.match(r'cell\s*\(\s*("(?:\\.|[^"\\])*"|[^)]*)\s*\)\s*\{',text[m.start():])
        if not header:raise ValueError('Unsupported Liberty cell header')
        name=header.group(1).strip().strip('"')
        start=m.start();brace=start+header.end()-1;level=1;end=brace+1
        while end<len(masked) and level:
            if masked[end]=='{':level+=1
            if masked[end]=='}':level-=1
            end+=1
        if level:raise ValueError('Unterminated Liberty cell '+name)
        groups.append((name,start,end))
    if not groups:raise ValueError('No Liberty cells found')
    return groups

def filter_cells(text,patterns):
    groups=cell_groups(text)
    removed=[(n,s,e) for n,s,e in groups if any(fnmatch.fnmatchcase(n,p) for p in patterns)]
    for _,start,end in reversed(removed):text=text[:start]+text[end:]
    return text,[n for n,_,_ in removed],[n for n,_,_ in groups if not any(fnmatch.fnmatchcase(n,p) for p in patterns)]
