

;设置编码输出信息
_show_coder proc,_dwCoder,_dwSysfmt
	local	_buf[20]:byte
	invoke	_mem_fill,addr _buf,sizeof _buf,0
	@coder:
	;文件编码
	cmp 	_dwCoder,MYCP_ACP
	jne		@f
	invoke	_str_cat,addr _buf,$TZO('ANSI/')
	jmp 	@sysfmt
	@@:
	cmp 	_dwCoder,MYCP_UTF8
	jne		@f
	invoke	_str_cat,addr _buf,$TZO('UTF-8/')
	jmp 	@sysfmt
	@@:
	cmp 	_dwCoder,MYCP_UTF8_BOM
	jne		@f
	invoke	_str_cat,addr _buf,$TZO('UTF-8_BOM/')
	jmp 	@sysfmt
	@@:
	cmp 	_dwCoder,MYCP_UTF16_LE
	jne		@f
	invoke	_str_cat,addr _buf,$TZO('UTF-16_LE/')
	jmp 	@sysfmt
	@@:
	cmp 	_dwCoder,MYCP_UTF16_BE
	jne		@f
	invoke	_str_cat,addr _buf,$TZO('UTF-16_BE/')
	jmp 	@sysfmt
	@@:
	invoke	_str_cat,addr _buf,$TZO('UNKNOWN/')
	@sysfmt:
	;文件系统格式
	cmp 	_dwSysfmt,MYSYS_DOS
	jne		@f
	invoke	_str_cat,addr _buf,$TZO('DOS')
	jmp 	@out
	@@:
	cmp 	_dwSysfmt,MYSYS_UNIX
	jne		@f
	invoke	_str_cat,addr _buf,$TZO('UNIX')
	jmp 	@out
	@@:
	cmp 	_dwSysfmt,MYSYS_MAC
	jne		@f
	invoke	_str_cat,addr _buf,$TZO('MAC')
	jmp 	@out
	@@:
	invoke	_str_cat,addr _buf,$TZO('UNKNOWN')
	@out:
	;输出信息
	$PTVL	_buf
	ret
_show_coder endp
;--------------------------------------------------------------------------------
;显示MD5,SHA1,SHA256,SHA512,CRC32
_ShowHash proc,_pstMH
	local	_buf[10]:byte
	mov 	edi,_pstMH
	assume	edi:ptr MEM_HASH
	;显示MD5
	$PT 	'md5   : '
	mov 	ecx,16
	mov 	esi,[edi].lpMd5
	@@:
	lodsb
	invoke	_conv_sprintf,addr _buf,$TZO('%02x'),al
	$PTV 	_buf
	loop 	@b
	$PT 	ENDL
	;显示SHA1
	$PT 	'sha1  : '
	mov 	ecx,[edi].dwSha1
	mov 	esi,[edi].lpSha1
	@@:
	lodsb
	invoke	_conv_sprintf,addr _buf,$TZO('%02x'),al
	$PTV 	_buf
	loop 	@b
	$PT 	ENDL
	;显示SHA256
	$PT 	'sha256: '
	mov 	ecx,[edi].dwSha256
	mov 	esi,[edi].lpSha256
	@@:
	lodsb
	invoke	_conv_sprintf,addr _buf,$TZO('%02x'),al
	$PTV 	_buf
	loop 	@b
	$PT 	ENDL
	;显示SHA512
	$PT 	'sha512: '
	mov 	ecx,[edi].dwSha512
	mov 	esi,[edi].lpSha512
	@@:
	lodsb
	invoke	_conv_sprintf,addr _buf,$TZO('%02x'),al
	$PTV 	_buf
	cmp 	ecx,33
	jne		@a
	$PT		<ENDL,'        '>
	@a:
	loop 	@b
	$PT 	ENDL
	;显示CRC32
	$PT 	'crc32 : '
	invoke	_conv_sprintf,addr _buf,$TZO('%04x'),[edi].dwCrc32
	$PTVL	_buf
	mov 	eax,TRUE
	ret
_ShowHash endp
;--------------------------------------------------------------------------------
;获取并显示字符串hash值
;成功返回TRUE,失败返回FALSE
_ShowStrHash proc,_lpszStr
	local	_stMH:MEM_HASH
	local	_ret
	;初始化hash
	invoke	_mem_hash_init,addr _stMH
	mov 	_ret,FALSE
	;计算字符串hash
	invoke	_str_len,_lpszStr
	invoke	_mem_hash_calc,addr _stMH,_lpszStr,eax
	cmp 	eax,TRUE
	jne		@close
	;刷新hash
	invoke	_mem_hash_flush,addr _stMH
	;显示hash
	invoke	_ShowHash,addr _stMH
	mov 	_ret,TRUE
	@close:
	;关闭资源
	invoke	_mem_hash_deinit,addr _stMH
	mov 	eax,_ret
	ret
_ShowStrHash endp
;--------------------------------------------------------------------------------
;获取并显示文件hash值
;成功返回TRUE,失败返回FALSE
_ShowFileHash proc,_lpszPath
	local	_stMH:MEM_HASH
	local	_ret
	;初始化
	mov 	_ret,FALSE
	invoke	_file_hash_init,_lpszPath,addr _stMH
	cmp 	eax,TRUE
	jne		@close
	;获取文件hash
	invoke	_file_hash_get,addr _stMH
	cmp 	eax,TRUE
	jne 	@close
	;显示文件hash
	invoke	_ShowHash,addr _stMH
	mov 	eax,TRUE
	ret
	@close:
	;关闭资源
	invoke	_file_hash_deinit,addr _stMH
	mov 	eax,_ret
	ret
_ShowFileHash endp
;--------------------------------------------------------------------------------
;格式化文件信息
_FmtFileAttr proc,_dwAttr,_lpBuf
	local	_dw1
	mov 	eax,_lpBuf
	mov 	byte ptr [eax],0
	@@:
	test 	_dwAttr,FILE_ATTRIBUTE_HIDDEN
	jz		@f
	invoke	_str_cat,_lpBuf,$TZO('hidden | ')
	@@:
	test 	_dwAttr,FILE_ATTRIBUTE_READONLY
	jz		@f
	invoke	_str_cat,_lpBuf,$TZO('readonly | ')
	@@:
	test 	_dwAttr,FILE_ATTRIBUTE_SYSTEM
	jz		@f
	invoke	_str_cat,_lpBuf,$TZO('system | ')
	@@:
	test 	_dwAttr,FILE_ATTRIBUTE_OFFLINE
	jz		@f
	invoke	_str_cat,_lpBuf,$TZO('offline | ')
	@@:
	test 	_dwAttr,FILE_ATTRIBUTE_COMPRESSED
	jz		@f
	invoke	_str_cat,_lpBuf,$TZO('compressed | ')
	@@:
	test 	_dwAttr,FILE_ATTRIBUTE_ENCRYPTED
	jz		@f
	invoke	_str_cat,_lpBuf,$TZO('encryped | ')
	@@:
	invoke	_str_len,_lpBuf
	cmp 	eax,0
	je 		@f
	add 	eax,_lpBuf
	sub 	eax,2
	mov 	byte ptr [eax],0
	ret
	@@:
	invoke	_str_cat,_lpBuf,$TZO('normal')
	ret
_FmtFileAttr endp
;--------------------------------------------------------------------------------
;获取并显示文件信息
;成功返回TRUE,失败返回FALSE
_ShowFileInfo proc,_lpszPath
	local	_buf[MAX_PATH]:byte,_dw1,_dw2,_dw3
	local	_buf1[MAX_PATH]:byte
	local	_qw1:qword
	local	_stCT:FILETIME,_stAT:FILETIME,_stWT:FILETIME,_stFT:FILETIME,_stST:SYSTEMTIME
	local	_stMFR:MY_FILE_READ,_stMH:MEM_HASH
	local	_stFAD:WIN32_FILE_ATTRIBUTE_DATA
	local	_ret
	;初始化返回值
	mov 	_ret,FALSE
	;获取文件属性
	invoke	GetFileAttributesEx,_lpszPath,0,addr _stFAD
	cmp 	eax,TRUE
	jne 	@ret
	;获取并显示文件名
	invoke	GetFullPathName,_lpszPath,sizeof _buf,addr _buf,addr _dw2
	$PFL	'name  : %s',_dw2	
	;显示文件大小
	invoke	_mem_cpy,addr _qw1,$MKQWA(_stFAD.nFileSizeHigh,_stFAD.nFileSizeLow),sizeof qword
	invoke	_file_fmt_size,_qw1,addr _buf1
	$PFL 	'size  : %q(%s)',addr _qw1,addr _buf1
	;显示文件时间
	invoke	FileTimeToLocalFileTime,addr _stFAD.ftCreationTime,addr _stFT
	invoke	FileTimeToSystemTime,addr _stFT,addr _stST
	$PFL	'ctime : %4d-%2d-%2d %2d:%2d:%2d',_stST.wYear,_stST.wMonth,_stST.wDay,_stST.wHour,_stST.wMinute,_stST.wSecond
	invoke	FileTimeToLocalFileTime,addr _stFAD.ftLastAccessTime,addr _stFT
	invoke	FileTimeToSystemTime,addr _stFT,addr _stST
	$PFL	'atime : %4d-%2d-%2d %2d:%2d:%2d',_stST.wYear,_stST.wMonth,_stST.wDay,_stST.wHour,_stST.wMinute,_stST.wSecond
	invoke	FileTimeToLocalFileTime,addr _stFAD.ftLastWriteTime,addr _stFT
	invoke	FileTimeToSystemTime,addr _stFT,addr _stST
	$PFL	'wtime : %4d-%2d-%2d %2d:%2d:%2d',_stST.wYear,_stST.wMonth,_stST.wDay,_stST.wHour,_stST.wMinute,_stST.wSecond
	;显示文件属性
	invoke	_FmtFileAttr,_stFAD.dwFileAttributes,addr _buf1
	$PFL 	'attr  : %s',addr _buf1
	;获取并显示文件路径
	$PFL 	'path  : %s',addr _buf
	invoke	GetShortPathName,addr _buf,addr _buf1,sizeof _buf1
	$PFL 	'spath : %s',addr _buf1
	mov 	_ret,TRUE
	@ret:
	;设置返回值
	mov 	eax,_ret
	ret
_ShowFileInfo endp
;--------------------------------------------------------------------------------
;根据输入编码字符串设置编码数字或系统格式
;成功返回TRUE,失败返回FALSE
_ParseCodeNum proc,_lpszInput,_pdwOut1,_pdwOut2
	local	_dw1,_dw2
	;初始化
	mov 	_dw1,MYCP_ERROR
	mov 	_dw2,MYSYS_ERROR
	;判断编码数字,
	@@:
	invoke	lstrcmpi,_lpszInput,$TZO('ANSI')		
	cmp 	eax,0
	jne		@f
	mov 	_dw1,MYCP_ACP	; _dw1 = 编码数字
	jmp 	@set
	@@:
	invoke	lstrcmpi,_lpszInput,$TZO('UTF-8')		
	cmp 	eax,0
	jne		@f
	mov 	_dw1,MYCP_UTF8
	jmp 	@set
	@@:
	invoke	lstrcmpi,_lpszInput,$TZO('UTF-8_BOM')		
	cmp 	eax,0
	jne		@f
	mov 	_dw1,MYCP_UTF8_BOM
	jmp 	@set
	@@:
	invoke	lstrcmpi,_lpszInput,$TZO('UTF-16_LE')		
	cmp 	eax,0
	jne		@f
	mov 	_dw1,MYCP_UTF16_LE
	jmp 	@set
	@@:
	invoke	lstrcmpi,_lpszInput,$TZO('UTF-16_BE')		
	cmp 	eax,0
	jne		@f
	mov 	_dw1,MYCP_UTF16_BE
	jmp 	@set
	@@:
	invoke	lstrcmpi,_lpszInput,$TZO('DOS')		
	cmp 	eax,0
	jne		@f
	mov 	_dw2,MYSYS_DOS	;_dw2 = 系统格式
	jmp 	@set
	@@:
	invoke	lstrcmpi,_lpszInput,$TZO('UNIX')		
	cmp 	eax,0
	jne		@f
	mov 	_dw2,MYSYS_UNIX
	jmp 	@set
	@@:
	invoke	lstrcmpi,_lpszInput,$TZO('MAC')		
	cmp 	eax,0
	jne		@unknown
	mov 	_dw2,MYSYS_MAC
	@set:
	;设置输出数据
	mov 	eax,_pdwOut1
	push 	_dw1
	pop 	dword ptr [eax]
	mov 	eax,_pdwOut2
	push 	_dw2
	pop 	dword ptr [eax]
	mov 	eax,TRUE		;解析成功返回TRUE
	ret
	@unknown:
	;未知编码或格式
	mov 	eax,FALSE		;解析失败返回FALSE
	ret
_ParseCodeNum endp
;--------------------------------------------------------------------------------
;处理文件
;[文件路径(读取)buffer,buffer长度,_dwType 处理方式,附加参数]
;成功返回TRUE,失败返回FALSE
_HandleFile proc,_lpReadBuf,_dwFileBuf,_dwAction,_dwArgv1,_dwArgv2
	local	_lpMem,_dwMem,_dw1
	local	_stMFR:MY_FILE_READ
	;初始化
	cmp 	_dwAction,ACT_RADIX_ENCODE
	jne 	@f
	mov 	_dwMem,BUF_SIZE * 10	;设置进制编码action内存大小 BUF_SIZE*10
	jmp 	@alloc
	@@:
	mov 	_dwMem,BUF_SIZE * 5		;设置其它action内存 BUF_SIZE*5
	@alloc:
	invoke	HeapAlloc,hHeap,HEAP_ZERO_MEMORY,_dwMem
	mov		_lpMem,eax				;申请action内存
	cmp 	eax,NULL
	jne 	@set_buf_len
	mov 	eax,FALSE
	ret
	@set_buf_len:
	;如果是进制解码,重新设置读取数据buffer的长度	_dwArgv1 = 进制
	cmp 	_dwAction,ACT_RADIX_DECODE	
	jne 	@bs64
	mov 	eax,1
	mov 	ebx,1
	@r:
	imul	eax,_dwArgv1
	cmp 	eax,0ffh
	jge		@f
	inc 	ebx
	jmp 	@r					;ebx=进制数据字节占位宽度, _dwArgv1^ebx >= 0xff
	@@:
	inc 	ebx					;空格占位+1
	mov 	eax,74
	imul 	ebx,eax				;兼容certutil -encodehex 的每行74字节数据
	jmp		@reset_buf_len
	@bs64:
	cmp 	_dwAction,ACT_BASE64_DECODE
	jne 	@f
	cmp 	_dwAction,ACT_BASE64_ENCODE
	jne 	@f
	mov 	ebx,12				;base64编解码一组数据(3 or 4)个字节
	jmp 	@reset_buf_len
	@@:
	;其它action默认最小为1
	mov 	ebx,1
	;buffer长度调整
	@reset_buf_len:
	mov 	eax,_dwFileBuf
	xor 	edx,edx
	div 	ebx
	mov 	eax,_dwFileBuf
	sub 	eax,edx
	mov 	_dwFileBuf,eax		;buffer调整长度 = buffer原长度 - (buffer原长度 % 最小buf长度[ebx])
	@open_file:
	;打开文件流
	invoke	_str_cpy,addr _stMFR.bufPath,_lpReadBuf
	mov 	_stMFR.dwBuf,BUF_SIZE*10
	invoke	_file_stream_open,addr _stMFR
	jnc		@f
	mov 	eax,FALSE			;文件打开失败返回FALSE
	ret
	@@:
	;如果不是编码转换,则不预处理编码
	cmp 	_dwAction,ACT_CONVERT_CODE
	jne		@loop_read
	@handle_cp1:
	;源编码预处理
	cmp 	_dwArgv1,MYCP_ACP
	je 		@handle_cp2
	cmp 	_dwArgv1,MYCP_UTF8		;ASNI和UTF8没有文件头
	je 		@handle_cp2			
	mov 	ebx,2					
	cmp 	_dwArgv1,MYCP_UTF16_BE
	je 		@f						;UTF16_BE文件头2个字节
	cmp 	_dwArgv1,MYCP_UTF16_LE
	je 		@f						;UTF16_LE文件头2个字节
	mov 	ebx,3				
	mov 	eax,_dwArgv1
	cmp 	_dwArgv1,MYCP_UTF8_BOM
	mov 	_dwArgv1,MYCP_UTF8	
	je 		@f						;UTF8_BOM文件头3个字节 UTF8_BOM->UTF-8
	mov 	ebx,0					;不用处理源编码的ACTION
	mov 	_dwArgv1,eax
	@@:
	invoke	_file_stream_seek,addr _stMFR,ebx,NULL,FILE_BEGIN		;文件指针偏移文件头
	jnc		@handle_cp2
	invoke	_file_stream_close,addr _stMFR
	invoke	HeapFree,hHeap,HEAP_NO_SERIALIZE,_lpMem
	mov 	eax,FALSE				;偏移失败返回FALSE
	ret
	@handle_cp2:
	;目标编码预处理
	cmp 	_dwArgv2,MYCP_ACP
	je 		@loop_read
	cmp 	_dwArgv2,MYCP_UTF8		;ASNI和UTF8没有文件头
	je 		@loop_read													
	cmp 	_dwArgv2,MYCP_UTF8_BOM	;输出UTF8_BOM文件头 UTF8_BOM->UTF-8
	jne 	@f
	invoke	_prt_str_ex,STD_OUTPUT_HANDLE,$TZO(<0EFh,0BBh,0BFh>),3	
	mov 	_dwArgv2,MYCP_UTF8
	jmp 	@loop_read
	@@:
	cmp 	_dwArgv2,MYCP_UTF16_LE	;输出UTF16_LE文件头
	jne 	@f
	invoke	_prt_str_ex,STD_OUTPUT_HANDLE,$TZO(<0FFh,0FEh>),2
	jmp 	@loop_read
	@@:
	cmp 	_dwArgv2,MYCP_UTF16_BE	;输出UTF16_BE文件头
	jne 	@f
	invoke	_prt_str_ex,STD_OUTPUT_HANDLE,$TZO(<0FEh,0FFh>),2		
	jmp 	@loop_read
	@@:
	@loop_read:
	;循环读取
	invoke	_file_stream_get,addr _stMFR,_lpReadBuf,_dwFileBuf,addr _dw1		;_dw1 = 成功获取到文件流中的字节数
	jc 		@close		;读取失败退出
	;判断处理方式并执行
	;----------------------------------------------------------------------------------
	;直接打印
	cmp 	_dwAction,ACT_PRINT			
	jne 	@f	
	invoke	_mem_cpy,_lpMem,_lpReadBuf,_dw1
	mov		eax,_dw1				
	jmp 	@print
	@@:
	;编码转换
	cmp 	_dwAction,ACT_CONVERT_CODE
	jne 	@f
	invoke	_str_conv,_lpReadBuf,_dwArgv1,_dw1,_lpMem,_dwArgv2,_dwMem,NULL
	jmp 	@print
	@@:
	;进制编码
	cmp 	_dwAction,ACT_RADIX_ENCODE
	jne 	@f
	invoke	_conv_data_to_radix,_lpReadBuf,_dw1,_lpMem,_dwMem,_dwArgv1
	jmp 	@print
	@@:
	;进制解码
	cmp 	_dwAction,ACT_RADIX_DECODE
	jne 	@f
	; invoke	_prt_str_ex,STD_OUTPUT_HANDLE,_lpReadBuf,_dw1
	; $BP
	invoke	_conv_radix_to_data,_lpReadBuf,_dw1,_lpMem,_dwMem,_dwArgv1
	jmp 	@print
	@@:
	;URL解码
	cmp 	_dwAction,ACT_URL_DECODE	
	jne 	@f
	invoke	_str_url_decode,_lpReadBuf,_lpMem,_dwMem
	jmp 	@print
	@@:
	;URL编码
	cmp 	_dwAction,ACT_URL_ENCODE	
	jne 	@f
	invoke	_str_url_encode,_lpReadBuf,_lpMem,_dwMem,FALSE
	jmp 	@print
	@@:
	;URL全编码
	cmp 	_dwAction,ACT_URL_ENCODE_ALL
	jne 	@f
	invoke	_str_url_encode,_lpReadBuf,_lpMem,_dwMem,TRUE
	jmp 	@print
	@@:
	;Base64解码
	cmp 	_dwAction,ACT_BASE64_DECODE	
	jne 	@f
	invoke	_str_bs64_decode,_lpReadBuf,_dw1,_lpMem,_dwMem
	jmp 	@print
	@@:
	;Base64编码
	cmp 	_dwAction,ACT_BASE64_ENCODE	
	jne 	@print
	invoke	_str_bs64_encode,_lpReadBuf,_dw1,_lpMem,_dwMem
	jmp 	@print
	;----------------------------------------------------------------------------------
	@print:
	;输出数据
	invoke	_prt_str_ex,STD_OUTPUT_HANDLE,_lpMem,eax
	jmp		@loop_read			;继续读取
	@close:
	;关闭文件流
	invoke	_file_stream_close,addr _stMFR
	invoke	HeapFree,hHeap,HEAP_NO_SERIALIZE,_lpMem
	mov 	eax,TRUE
	ret
_HandleFile endp
;--------------------------------------------------------------------------------
;转换文件系统格式
;参数	[文件路径,源格式,目标格式]
_ConvertFileSysfmt proc,_lpszPath,_dwSrcSys,_dwDstSys
	local	_stMFR:MY_FILE_READ,_hHeap,_lpMem
	local	_dw1,_dw2,_dw3,_dw4,_dw5,_dw6,_dw7,_dw8,_dw9
	local	_buf[10]:byte
	@init:
	;初始化
	invoke	_str_cpy,addr _stMFR.bufPath,_lpszPath
	mov 	_stMFR.dwBuf,102400
	;打开文件流
	invoke	_file_stream_open,addr _stMFR
	jc 		@err
	;读取文件头
	invoke	_file_stream_get,addr _stMFR,addr _buf,2,addr _dw1
	jc		@no_unicode_set1
	invoke	_file_stream_seek,addr _stMFR,0,NULL,FILE_BEGIN
	jc 		@err
	invoke	_mem_cmp,addr _buf,$TO(<0FEh,0FFh>),2
	je		@u16_be_set1
	invoke	_mem_cmp,addr _buf,$TO(<0FFh,0FEh>),2
	je		@u16_le_set1
	jmp 	@no_unicode_set1
	;-----------------------------
	@u16_be_set1:
	;设置u16_be编码源格式分割数据标志 dw1->源标志,dw2=源标志长度
	cmp 	_dwSrcSys,MYSYS_UNIX
	jne 	@f
	mov 	_dw1,$TO(<0,10>)
	mov 	_dw2,2		;unix	[\0\n,2]
	jmp 	@u16_be_set2
	@@:
	cmp 	_dwSrcSys,MYSYS_MAC
	jne 	@f
	mov 	_dw1,$TO(<0,13>)
	mov 	_dw2,2		;mac	[\0\r,2]
	jmp 	@u16_be_set2
	@@:
	cmp 	_dwSrcSys,MYSYS_DOS
	jne 	@err
	mov 	_dw1,$TO(<0,13,0,10>)
	mov 	_dw2,4		;dos 	[\0\r\0\n,4]
	@u16_be_set2:
	;设设置u16_be编码目标格式分割数据标志 dw3->目标标志,dw4=目标标志长度
	cmp 	_dwDstSys,MYSYS_UNIX
	jne 	@f
	mov 	_dw3,$TO(<0,10>)
	mov 	_dw4,2		;unix	[\0\n,2]
	jmp 	@chk_same
	@@:
	cmp 	_dwDstSys,MYSYS_MAC
	jne 	@f
	mov 	_dw3,$TO(<0,13>)
	mov 	_dw4,2		;mac	[\0\r,2]
	jmp 	@chk_same
	@@:
	cmp 	_dwDstSys,MYSYS_DOS
	jne 	@err
	mov 	_dw3,$TO(<0,13,0,10>)
	mov 	_dw4,4		;dos 	[\0\r\0\n,2]
	jmp 	@chk_same
	;---------------------------------------
	@u16_le_set1:
	;设置u16_le编码源格式分割数据标志 dw1->源标志,dw2=源标志长度
	cmp 	_dwSrcSys,MYSYS_UNIX
	jne 	@f
	mov 	_dw1,$TO(<10,0>)
	mov 	_dw2,2		;unix	[\n\0,2]
	jmp 	@u16_le_set2
	@@:
	cmp 	_dwSrcSys,MYSYS_MAC
	jne 	@f
	mov 	_dw1,$TO(<13,0>)
	mov 	_dw2,2		;mac	[\r\0,2]
	jmp 	@u16_le_set2
	@@:
	cmp 	_dwSrcSys,MYSYS_DOS
	jne 	@err
	mov 	_dw1,$TO(<13,0,10,0>)
	mov 	_dw2,4		;dos 	[\r\0\n\0,4]
	@u16_le_set2:
	;设设置u16_le编码目标格式分割数据标志 dw3->目标标志,dw4=目标标志长度
	cmp 	_dwDstSys,MYSYS_UNIX
	jne 	@f
	mov 	_dw3,$TO(<10,0>)
	mov 	_dw4,2		;unix	[\n\0,2]
	jmp 	@chk_same
	@@:
	cmp 	_dwDstSys,MYSYS_MAC
	jne 	@f
	mov 	_dw3,$TO(<13,0>)
	mov 	_dw4,2		;mac	[\r\0,2]
	jmp 	@chk_same
	@@:
	cmp 	_dwDstSys,MYSYS_DOS
	jne 	@err
	mov 	_dw3,$TO(<13,0,10,0>)
	mov 	_dw4,4		;dos 	[\r\0\n\0,4]
	jmp 	@chk_same
	;---------------------------------------
	@no_unicode_set1:
	;设置非unicode编码源格式分割数据标志 dw1->源标志,dw2=源标志长度
	cmp 	_dwSrcSys,MYSYS_UNIX
	jne 	@f
	mov 	_dw1,$TO(<10>)
	mov 	_dw2,1		;unix	[\n,1]
	jmp 	@no_unicode_set2
	@@:
	cmp 	_dwSrcSys,MYSYS_MAC
	jne 	@f
	mov 	_dw1,$TO(<13>)
	mov 	_dw2,1		;mac	[\r,1]
	jmp 	@no_unicode_set2
	@@:
	cmp 	_dwSrcSys,MYSYS_DOS
	jne 	@err
	mov 	_dw1,$TO(<13,10>)
	mov 	_dw2,2		;dos 	[\r\n,2]
	@no_unicode_set2:
	;设置非unicode编码目标格式分割数据标志 dw3->目标标志,dw4=目标标志长度
	cmp 	_dwDstSys,MYSYS_UNIX
	jne 	@f
	mov 	_dw3,$TO(<10>)
	mov 	_dw4,1		;unix	[\n,1]
	jmp 	@chk_same
	@@:
	cmp 	_dwDstSys,MYSYS_MAC
	jne 	@f
	mov 	_dw3,$TO(<13>)
	mov 	_dw4,1		;mac	[\r,1]
	jmp 	@chk_same
	@@:
	cmp 	_dwDstSys,MYSYS_DOS
	jne 	@err
	mov 	_dw3,$TO(<13,10>)
	mov 	_dw4,2		;dos 	[\r\n,2]
	;-----------------------------------------------
	@chk_same:
	;检查源和目标格式一致性
	mov 	eax,_dwSrcSys
	cmp 	eax,_dwDstSys
	je		@print				;源格式=目标格式,->@print
	;计算文件流中源标志出现次数
	invoke	_file_stream_count,addr _stMFR,_dw1,_dw2,addr _dw5,addr _dw6
	jc 		@err
	cmp 	_dw5,0
	je		@print
	invoke	_file_stream_seek,addr _stMFR,0,NULL,FILE_BEGIN
	jc 		@err
	jmp 	@alloc
	@print:
	;直接打印
	invoke	_file_stream_print,addr _stMFR,-1		;如果次数为0,直接从头打印全部
	jc 		@err
	invoke	_file_stream_close,addr _stMFR
	mov 	eax,TRUE		;成功返回TRUE
	ret
	@alloc:
	;根据最大索引申请内存
	add 	_dw6,10				;_dw6 = 最大切片长度+10
	invoke	GetProcessHeap
	mov 	_hHeap,eax
	invoke	HeapAlloc,_hHeap,HEAP_NO_SERIALIZE,_dw6
	cmp 	eax,NULL
	je 		@err
	mov 	_lpMem,eax
	@@:
	;用源标志对文件进行切片
	invoke	_file_stream_seek,addr _stMFR,0,NULL,FILE_BEGIN
	jc 		@err
	@@:
	invoke	_file_stream_slice,addr _stMFR,_lpMem,_dw6,_dw1,_dw2,addr _dw5,addr _dw7	;_dw5接收写入长度,_dw7接收当前切片是否以标志结尾
	jc 		@f
	invoke	_prt_str_ex,STD_OUTPUT_HANDLE,_lpMem,_dw5		;打印切片数据
	cmp 	_dw7,FALSE
	je		@b
	invoke	_prt_str_ex,STD_OUTPUT_HANDLE,_dw3,_dw4			;如果当前切片以源标志结尾,则打印目标标志
	jmp 	@b												;循环切片
	@@:
	invoke	_file_stream_close,addr _stMFR
	mov  	eax,TRUE		;成功返回TRUE
	ret
	@err:
	;错误处理
	invoke	_file_stream_close,addr _stMFR
	mov 	eax,FALSE		;失败返回FALSE
	ret
_ConvertFileSysfmt endp
;--------------------------------------------------------------------------------


































































































