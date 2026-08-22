function value = file_sha256(filePath)
%FILE_SHA256 返回文件内容的小写 SHA-256 十六进制摘要。

fid = fopen(filePath,'rb');
assert(fid >= 0,'无法读取文件：%s',filePath);
cleanup = onCleanup(@() fclose(fid)); %#ok<NASGU>
bytes = fread(fid,Inf,'*uint8');
digest = java.security.MessageDigest.getInstance('SHA-256');
digest.update(typecast(bytes,'int8'));
value = lower(reshape(dec2hex(typecast(digest.digest(),'uint8'),2).',1,[]));
end
