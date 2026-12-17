function strLine = fetchMatchedLine(fid, strSearch, rewindFile)
if nargin < 3
    rewindFile = false;
end
if rewindFile
    frewind(fid);
end
while ~feof(fid)
    strLine = fgetl(fid);
    if strncmp(strLine, strSearch, length(strSearch))
        return;
    end
end
strLine = '';

