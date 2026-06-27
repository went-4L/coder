;config=Console link_res
	
.386 					
.model flat,stdcall		
.stack 10240

include		windows.inc
include		user32.inc
includelib	user32.lib
include		kernel32.inc
includelib	kernel32.lib

include		MYASM32.inc

;自定义
ACT_PRINT				equ 0
ACT_CONVERT_CODE		equ	1
ACT_CONVERT_SYSFMT		equ	2
ACT_URL_ENCODE			equ 3
ACT_URL_ENCODE_ALL		equ 4
ACT_URL_DECODE			equ 5
ACT_BASE64_ENCODE		equ 6
ACT_BASE64_DECODE		equ 7
ACT_RADIX_ENCODE		equ 8
ACT_RADIX_DECODE		equ 9
ACT_QR_OUT_IMG			equ	10
ACT_QR_OUT_STR			equ	11
ACT_QR_OUT_CON			equ	12

BUF_SIZE			equ	3072	;文件读取缓冲数组 3072

;自定义宏和函数

.data?
	hHeap		dword 	?
.const
	szHelpMsg	byte																	 	ENDL,
						'编码解码工具 (Written By went.)',									ENDL,
						'  V3.0.1 2024/06/13',												ENDL,
						'  http://www.bathome.net/thread-57518-1-1.html',					ENDL,
																							ENDL,
	                    'coder.exe 用法:',													ENDL,
																							ENDL,
						'  显示帮助   /?',													ENDL,
																							ENDL,
	                    '  转换工具   -c       <auto|cp1> <cp2> -<s|f>         [ ... ]',	ENDL,
	                    '             -convert <auto|cp1> <cp2> -<string|file> [ ... ]',	ENDL,
																							ENDL
				byte	'  查看编码   -s       -a        <gc|gh|gi>            -<s|f>          [ ... ]',		ENDL,
						'             -show    -action   <get{coder|hash|info}> -<string|file> [ ... ]',		ENDL,
																												ENDL,
						'  进制工具   -r       <2...36>  <dc|ec>            -<s|f|n>           [ ... ]',		ENDL,
	                    '             -radix   <2...36>  <decode|encode>    -<string|file|num> [ ... ]',		ENDL,
																												ENDL,
	                    '  url工具    -u       -a        <dc|ec|eca>        -<s|f>             [ ... ]',		ENDL,
	                    '             -url     -action   <decode|encode>    -<string|file>     [ ... ]',		ENDL,
																												ENDL,
	                    '  base64工具 -bs64    -a        <dc|ec>            -<s|f>             [ ... ]',		ENDL
	            byte    '             -base64  -action   <decode|encode>    -<string|file>     [ ... ]',		ENDL,
																												ENDL,
	                    '  二维码工具 -qr      -a        <ec>               -<s>               [ ... ]',		ENDL
	            byte    '             -qrcode  -action   <encode>           -<string>          [ ... ]',		ENDL,
																												ENDL,
						'  备注:',													ENDL,
						'        1. [ ... ] 可选值 [<字符串|文件路径>|管道]',		ENDL,
						'        2. cp1,cp2 可选值 参见例子1',						ENDL,
						'        3. 大多数情况下,unicode编码即UTF-16_LE编码',		ENDL,
																					ENDL
				byte	'  例子:',													ENDL,
																					ENDL,
	                    '  coder -s -a gc -f "0.txt" ',								ENDL,
	                    '         查看文件编码',									ENDL,
						'         [ DOS | UNIX | MAC | ANSI | UTF-8 | UTF-8_BOM | UTF-16_BE | UTF-16_LE ]',		ENDL,
																											ENDL,
						'  coder -s -a gh -f "coder.exe"',							ENDL,
						'         获取文件哈希值(MD5,SHA1,SHA256,SHA512,CRC32)',	ENDL,
																					ENDL,
						'  coder -s -a gi -f "coder.exe"',							ENDL,
						'         获取文件信息(size,time,attr,path)',				ENDL,
																					ENDL
				byte    '  coder -c ansi utf-8 -s "你好,世界!" ',					ENDL,
	                    '         字符串编码转换 ansi -> utf8 [浣犲ソ,涓栫晫!]',	ENDL,
																					ENDL,
						'  coder -c utf-8 ansi -f "utf8.txt"',						ENDL,
						'         文件编码转换 utf8 -> ansi',						ENDL,
						'         要生成文件请使用重定向符号 ">" ,参见16进制编解码的例子',			ENDL,
																					ENDL,
						'  coder -c auto ansi -f "1.txt"',							ENDL
				byte		'         文件编码转换,源编码自动识别 -> ansi',			ENDL,
																					ENDL,
						'  coder -r 16 ec -n 36:51uoct',							ENDL,
						'         36进制数字转16进制 51uoct -> 1234abcd',			ENDL,
																					ENDL,
						'  coder -r 10 ec -n 16:1234abcd',							ENDL,
						'         16进制数字转10进制 1234abcd -> 305441741',		ENDL,
																					ENDL,
						'  coder -r 2 ec -n 305441741',								ENDL,
						'         10进制数字转2进制 305441741 -> 10010001101001010101111001101',	ENDL,
																					ENDL
				byte	'  coder -r 16 ec -f "1.exe">"0.hex"',						ENDL,
						'         文件16进制编码',									ENDL,
																					ENDL,
						'  coder -r 16 dc -f "0.hex">"1.exe"',						ENDL,
						'         文件16进制解码',									ENDL,
																					ENDL,
						'  coder -u -a dc -s "%73%64%2F%E4%BD%A0%E5%A5%BD%21%2F%31%32%33"',			ENDL,
						'         字符串URL解码 [sd/你好!/123]',					ENDL,
																					ENDL
				byte	'  coder -bs64 -a ec -f "3.png" >"base64.txt"',				ENDL,
						'          文件base64编码,保存到base64.txt',				ENDL,
																					ENDL,
						'  coder -bs64 -a dc -f "base64.txt" >"4.png"',				ENDL,
						'          文件base64解码,生成4.png',						ENDL,
																					ENDL,
						'  coder -qr ec out-con -s "https://www.baidu.com"',		ENDL,
						'          字符串生成文本二维码,显示在控制台',				ENDL,
																					ENDL
				byte	'  coder -qr ec out-str -s "https://www.baidu.com" > "qr.txt"',		ENDL,
						'          字符串生成文本二维码',							ENDL,
																					ENDL,
						'  coder -qr ec out-img -s "https://www.baidu.com" > "qr.png"',		ENDL,
						'          字符串生成图片二维码',							ENDL,
																					ENDL,
						'  使用管道输入,例子:',										ENDL,
																					ENDL,
						'  for %i in (*.png) do ( echo %i| coder -bs64 -a ec -f >"%i.txt" )',		ENDL,
						'       对当前路径下所有png文件base64进行编码,生成txt',		ENDL,			ENDL,0
;代码段开始
.code
include	coder_fun.asm
;--------------------------------------------------
;main主函数
main proc
		local 	_dwRet,_lpPathMem,_lpInputMem,_lpResultMem
		local	_hFile,_dwRead,_dwAction,_hConInput
		local	_dw1,_dw2,_dw3,_dw4,_dw5,_qw1:qword
	@heap:
		;创建堆
		invoke	HeapCreate,HEAP_NO_SERIALIZE,BUF_SIZE * 3,0	
		mov 	hHeap,eax		
		cmp 	eax,NULL
		je 		@err
	@mem:
		;申请内存
		invoke	HeapAlloc,hHeap,HEAP_ZERO_MEMORY,BUF_SIZE
		mov 	_lpPathMem,eax
		cmp 	eax,NULL
		je 		@err
		invoke	HeapAlloc,hHeap,HEAP_ZERO_MEMORY,BUF_SIZE*10
		mov 	_lpInputMem,eax
		cmp 	eax,NULL
		je 		@err
		invoke	HeapAlloc,hHeap,HEAP_ZERO_MEMORY,BUF_SIZE
		mov 	_lpResultMem,eax
		cmp 	eax,NULL
		je 		@err
		jmp 	@init
	@init:
		mov		_dw1,0
		mov		_dw2,0
		mov		_dwRet,0
		mov		_dwAction,-1
		;检查是否有管道输入
		invoke	GetStdHandle,STD_INPUT_HANDLE
		mov		_hConInput,eax
		invoke	GetFileSize,_hConInput,NULL
		mov 	ebx,0
		cmp 	eax,-1
		je 		@argc		;管道没有数据,jmp @argc
		;获取管道输入数据到 _lpInputMem
		mov 	_dwRead,0
		@@:
		invoke	ReadFile,_hConInput,_lpResultMem,BUF_SIZE,addr _dw1,0 ;dw1 = 管道输入字节数量
		cmp 	eax,TRUE
		jne		@f
		cmp 	_dw1,0
		je 		@f
		mov 	ecx,_dw1
		mov 	esi,_lpResultMem
		mov 	edi,_lpInputMem
		add 	edi,_dwRead
		rep		movsb				;拷贝读取的数据到_lpInputMem
		mov 	byte ptr [edi],0
		mov 	ecx,_dw1		
		add 	_dwRead,ecx			;读取的字节计数
		jmp 	@b					;继续读取
		@@:
		cmp 	_dwRead,2
		jle 	@p1			;管道数据>2,去除回车换行符和两端引号
		mov		esi,_lpInputMem
		mov 	ebx,_dwRead
		;去除回车换行符
		cmp 	byte ptr [esi + ebx - 2],13
		jne 	@f
		cmp 	byte ptr [esi + ebx - 1],10
		jne 	@f
		mov 	byte ptr [esi + ebx - 2],0
		sub 	ebx,3
		@@:
		;去除两端引号
		cmp 	byte ptr [esi],'"'
		jne 	@p1
		cmp 	byte ptr [esi + ebx],'"'
		jne 	@p1
		inc		_lpInputMem
		mov 	byte ptr [esi + ebx],0
		@p1:
		;设置管道参数个数为1
		mov		ebx,1
		@argc:
		;获取参数个数
		invoke	_cmd_get_argc
		cmp 	eax,1
		je		@help
		push 	eax
		invoke	_cmd_get_argv,1,_lpResultMem,BUF_SIZE
		invoke	_str_cmpi,_lpResultMem,$TZO('/?')
		cmp 	eax,0
		jne		@f
		@help:
		$PTV	szHelpMsg
		jmp 	@exit		;参数为0或只有一个参数 /? 显示帮助信息
		@@:
		pop 	eax
		add		eax,ebx
		cmp 	eax,6
		je 		@f
		dec 	eax
		$PF		<'需要5个参数,找到%d个',ENDL>,eax
		mov		_dwRet,-1
		jmp		@exit		;参数不为6则错误
		@@:
		;非管道输入,获取最后一个参数到 _inputBuf
		cmp 	ebx,0
		jne 	@f
		invoke	_cmd_get_argv,5,_lpInputMem,BUF_SIZE
		@@:
		;获取第一个参数
		invoke	_cmd_get_argv,1,_lpPathMem,BUF_SIZE
		;----------------------------------------------------------------------------------------------------------------------
		@show:
		;显示 -s
		invoke	_str_equi,_lpPathMem,2,$TZO('-show'),$TZO('-s')
		cmp 	eax,TRUE
		jne 	@convert
		invoke	_cmd_get_argv,2,_lpPathMem,BUF_SIZE
		invoke	_str_equi,_lpPathMem,2,$TZO('-action'),$TZO('-a')
		cmp 	eax,TRUE
		jne 	@unknown
		@show_gc:
		;查看编码 -s -a gc
		invoke	_cmd_get_argv,3,_lpPathMem,BUF_SIZE
		invoke	_str_equi,_lpPathMem,2,$TZO('getcoder'),$TZO('gc')
		cmp 	eax,TRUE
		jne		@show_gh
		;查看文件编码 -s -a gc -file
		invoke	_cmd_get_argv,4,_lpPathMem,BUF_SIZE
		invoke	_str_equi,_lpPathMem,2,$TZO('-file'),$TZO('-f')
		cmp 	eax,TRUE
		jne 	@show_gc_s
		invoke	_file_get_coder,_lpInputMem,addr _dw1		;dw1 = 文件编码
		jc 		@err
		invoke	_file_get_sysfmt,_lpInputMem,addr _dw2		;dw2 = 文件系统格式
		jc 		@err
		invoke	_show_coder,_dw1,_dw2
		jmp 	@exit
		@show_gc_s:
		;查看字符串编码	-s -a gc -s
		invoke	_str_equi,_lpPathMem,2,$TZO('-string'),$TZO('-s')
		cmp 	eax,TRUE
		jne 	@unknown
		invoke	_str_get_coder,_lpInputMem
		mov 	ebx,eax								;ebx = 字符串编码
		invoke	_str_get_sysfmt,_lpInputMem			;eax = 字符串系统格式
		invoke	_show_coder,ebx,eax	
		jmp		@exit
		@show_gh:
		;查看hash	-s -a gh
		invoke	_str_equi,_lpPathMem,2,$TZO('gethash'),$TZO('gh')
		cmp 	eax,TRUE
		jne 	@show_gi
		@show_gh_f:
		;获取文件hash -s -a gh -f
		invoke	_cmd_get_argv,4,_lpPathMem,BUF_SIZE
		invoke	_str_equi,_lpPathMem,2,$TZO('-file'),$TZO('-f')
		cmp 	eax,TRUE
		jne 	@show_gh_s
		invoke	_ShowFileHash,_lpInputMem
		cmp 	eax,TRUE
		jne 	@err
		jmp 	@exit
		@show_gh_s:
		;获取字符串hash -s -a gh -s
		invoke	_str_equi,_lpPathMem,2,$TZO('-string'),$TZO('-s')
		cmp 	eax,TRUE
		jne 	@unknown
		invoke	_ShowStrHash,_lpInputMem	;获取并显示字符串hash值
		cmp 	eax,TRUE
		jne		@err
		jmp		@exit
		@show_gi:
		;查看信息	-s -a gi
		invoke	_str_equi,_lpPathMem,2,$TZO('getinfo'),$TZO('gi')
		cmp 	eax,TRUE
		jne 	@unknown
		@show_gi_f:
		;获取文件信息 -s -a gi -f
		invoke	_cmd_get_argv,4,_lpPathMem,BUF_SIZE
		invoke	_str_equi,_lpPathMem,2,$TZO('-file'),$TZO('-f')
		cmp 	eax,TRUE
		jne 	@unknown
		invoke	_ShowFileInfo,_lpInputMem
		cmp 	eax,TRUE
		jne 	@err
		jmp 	@exit
		;----------------------------------------------------------------------------------------------------------------------
		;编码转换 -c
		@convert:
		invoke	_str_equi,_lpPathMem,2,$TZO('-convert'),$TZO('-c')
		cmp 	eax,TRUE
		jne 	@radix
		mov 	_dw1,MYCP_ERROR
		mov 	_dw2,MYSYS_ERROR						
		mov 	_dw3,MYCP_ERROR
		mov 	_dw4,MYCP_ERROR			;初始化编码和系统格式
		mov 	_dw5,FALSE				;_dw5 = 处理文件 ? 1 : 0
; $PFL 	'%d,%d,%d,%d',_dw1,_dw2,_dw3,_dw4
		;读取源编码 -convert cp1
		@conv_src:
		invoke	_cmd_get_argv,2,_lpPathMem,BUF_SIZE			;_lpPathMem保存(auto|cp1)
		@auto:
		invoke	_cmd_get_argv,4,_lpResultMem,BUF_SIZE		;_lpResultMem保存(-f|-s)
		invoke	_str_cmpi,_lpPathMem,$TZO('auto')			;自动读取源编码
		cmp 	eax,0
		jne		@manual
		invoke	_str_equi,_lpResultMem,2,$TZO('-s'),$TZO('-string')	;自动读取字符串源编码
		cmp 	eax,TRUE
		jne		@f
		invoke	_str_get_coder,_lpPathMem
		mov 	_dw1,eax								;_dw1 = 源编码数字
		invoke	_str_get_sysfmt,_lpPathMem
		mov 	_dw2,eax								;_dw2 = 源系统格式
		jmp 	@conv_dst
		@@:	
		invoke	_str_equi,_lpResultMem,2,$TZO('-f'),$TZO('-file')	;自动读取文件源编码
		cmp 	eax,TRUE
		jne		@f
		invoke	_file_get_coder,_lpInputMem,addr _dw1	;_dw1 = 源编码数字
		jc 		@err
		invoke	_file_get_sysfmt,_lpInputMem,addr _dw2	;_dw2 = 源系统格式
		jc 		@err
		mov 	_dw5,TRUE								;_dw5 = TRUE
		jmp 	@conv_dst
		@@:
		push 	_lpResultMem
		pop 	_lpPathMem
		jmp 	@unknown
		@manual:													;手动设置源编码
		invoke	_ParseCodeNum,_lpPathMem,addr _dw1,addr _dw2		;_dw1=源编码数字,_dw2=源系统格式
		cmp 	eax,TRUE
		jne 	@unknown
		invoke	_str_equi,_lpResultMem,2,$TZO('-f'),$TZO('-file')	
		mov 	_dw5,eax											;_dw5保存当前处理的是否是文件
; $PFL	'%d,%d,%d,%d',_dw1,_dw2,_dw3,_dw4
		@conv_dst:													;手动设置目标编码
		;读取目标编码 -convert cp1 cp2
		invoke	_cmd_get_argv,3,_lpPathMem,BUF_SIZE
		invoke	_ParseCodeNum,_lpPathMem,addr _dw3,addr _dw4		;_dw3=目标编码数字,_dw4=目标系统格式
		cmp		eax,TRUE
		jne		@unknown
		;根据目标类型确定源类型	
; $PFL	'%d,%d,%d,%d,%d',_dw1,_dw2,_dw3,_dw4,_dw5
		@cp_cp:					
		;_dw3不为MYCP_ERROR,编码->编码
		cmp 	_dw3,MYCP_ERROR	
		je		@fmt_fmt
		invoke	_num_equ,_dw1,5,MYCP_ACP,MYCP_UTF8,MYCP_UTF8_BOM,MYCP_UTF16_LE,MYCP_UTF16_BE		
		cmp 	eax,TRUE
		jne		@f				;_dw1不是支持的编码数字 -> @e_conv
		cmp 	_dw5,FALSE
		je		@cp_s_cp		;_dw5为FALSE,字符串,编码->编码
		jmp 	@cp_f_cp		;_dw5为TRUE,文件,编码->编码
		@fmt_fmt:				
		;_dw3为MYSYS_ERROR,格式->格式
		invoke	_num_equ,_dw2,3,MYSYS_DOS,MYSYS_UNIX,MYSYS_MAC
		cmp 	eax,TRUE
		jne		@f				;_dw2不是支持的系统格式 -> @e_conv
		cmp 	_dw5,FALSE
		je		@fmt_s_fmt		;_dw5为FALSE,字符串,格式->格式
		jmp 	@fmt_f_fmt		;_dw5为TRUE,文件,格式->格式
		;----------------------------------------------------
		@cp_s_cp:
		; $PFL 	'字符串编码%d->字符串编码%d',_dw1,_dw3
		invoke	_str_len,_lpInputMem
		invoke	_str_conv,_lpInputMem,_dw1,eax,_lpResultMem,_dw3,BUF_SIZE,NULL
		; $PNL 	eax
		invoke	_prt_str_ex,STD_OUTPUT_HANDLE,_lpResultMem,eax
		jmp 	@exit
		@cp_f_cp:
		; $PFL 	'文件编码%d->文件编码%d',_dw1,_dw3
		mov 	ebx,ACT_CONVERT_CODE
		mov 	eax,_dw1
		cmp 	eax,_dw3
		jne 	@f
		mov 	ebx,ACT_PRINT			;如果源编码和目标编码相同,直接打印
		@@:
		invoke	_HandleFile,_lpInputMem,BUF_SIZE,ebx,_dw1,_dw3
		cmp 	eax,TRUE
		jne 	@err
		jmp 	@exit
		@fmt_s_fmt:
		; $PFL 	'字符串格式%d->字符串格式%d',_dw2,_dw4
		invoke	_str_len,_lpInputMem
		mov 	ebx,eax
		invoke	_mem_conv_sysfmt,_lpInputMem,ebx,_dw2,_lpResultMem,BUF_SIZE,_dw4,addr _dw5
		invoke	_prt_str_ex,STD_OUTPUT_HANDLE,_lpResultMem,_dw5
		jmp 	@exit
		@fmt_f_fmt:
		; $PFL 	'文件格式%d->文件格式%d',_dw2,_dw4
		invoke	_ConvertFileSysfmt,_lpInputMem,_dw2,_dw4
		cmp 	eax,TRUE
		jne 	@err
		jmp 	@exit
		;----------------------------------------------------
		@e_conv:
		mov 	ebx,$TZO(<'不支持的编码转换组合',ENDL>)
		invoke	_str_len,ebx
		invoke	_prt_str_ex,STD_ERROR_HANDLE,ebx,eax
		mov 	_dwRet,1
		jmp 	@exit
		;----------------------------------------------------------------------------------------------------------------------
		;进制工具	-radix
		@radix:
		invoke	_str_equi,_lpPathMem,2,$TZO('-radix'),$TZO('-r')
		cmp 	eax,TRUE
		jne 	@url
		@radix_r:
		;读取进制
		invoke	_cmd_get_argv,2,_lpPathMem,BUF_SIZE
		invoke	_conv_atoi,_lpPathMem,addr _dw1,sizeof _dw1,10		;_dw1保存输入的进制数字[2-37]
		cmp 	_dw1,2
		jl 		@unknown
		cmp 	_dw1,37
		jg		@unknown
		@@:
		;radix解码 -radix dc
		invoke	_cmd_get_argv,3,_lpPathMem,BUF_SIZE
		invoke	_str_equi,_lpPathMem,2,$TZO('decode'),$TZO('dc')
		cmp 	eax,TRUE
		jne 	@f
		mov		_dwAction,ACT_RADIX_DECODE
		jmp 	@radix_s
		@@:
		;radix编码 -radix ec
		invoke	_str_equi,_lpPathMem,2,$TZO('encode'),$TZO('ec')
		cmp 	eax,TRUE
		jne 	@unknown
		mov		_dwAction,ACT_RADIX_ENCODE
		@radix_s:
		;处理字符串
		invoke	_cmd_get_argv,4,_lpPathMem,BUF_SIZE
		invoke	_str_equi,_lpPathMem,2,$TZO('-string'),$TZO('-s')
		cmp 	eax,TRUE
		jne 	@radix_f
		;进制解码字符串 -radix dc -s
		mov 	eax,_dwAction
		cmp 	eax,ACT_RADIX_DECODE	 	
		jne 	@f
		invoke	_str_len,_lpInputMem
		mov 	ebx,eax
		invoke	_conv_radix_to_data,_lpInputMem,ebx,_lpResultMem,BUF_SIZE,_dw1
		$PTA	_lpResultMem
		jmp 	@exit
		@@:
		;进制编码字符串 -radix ec -s
		invoke	_str_len,_lpInputMem
		mov 	ebx,eax
		invoke	_conv_data_to_radix,_lpInputMem,ebx,_lpResultMem,BUF_SIZE,_dw1
		$PTA	_lpResultMem
		jmp		@exit
		@radix_f:
		;处理文件
		invoke	_str_equi,_lpPathMem,2,$TZO('-file'),$TZO('-f')
		cmp 	eax,TRUE
		jne		@radix_n
		;进制编解码文件 -radix <ec|dc> -f
		invoke	_HandleFile,_lpInputMem,BUF_SIZE,_dwAction,_dw1,NULL
		jmp		@exit
		@radix_n:
		;处理数字 -radix <ec|dc> -num 16:1234ABCD
		invoke	_str_equi,_lpPathMem,2,$TZO('-num'),$TZO('-n')
		cmp 	eax,TRUE
		jne		@unknown
		invoke	_conv_atoi,_lpInputMem,addr _dw2,sizeof _dw2,10			;输入数字进制读取到_dw2
		add 	_lpInputMem,eax										;指针偏移到输入冒号处
		mov 	ebx,_lpInputMem
		cmp 	byte ptr [ebx],':'
		je		@chk_r
		cmp 	byte ptr [ebx],' '
		je		@ten
		cmp 	byte ptr [ebx],13
		je		@ten
		cmp 	byte ptr [ebx],10
		je		@ten
		cmp 	byte ptr [ebx],9
		je		@ten
		cmp 	byte ptr [ebx],0
		je		@ten
		sub 	ebx,eax
		$PF 	<'错误的输入数字 %s',ENDL>,ebx
		mov 	_dwRet,1
		jmp 	@exit												;不是冒号,空格,回车,换行,制表符,0	显示错误,退出
		@ten:						
		mov 	_dw2,10
		sub 	_lpInputMem,eax										;是空格,回车,换行,制表符			输入进制设置为10,_lpInputMem指向参数开头
		jmp 	@f
		@chk_r:
		cmp 	_dw2,2
		jl		@err_r
		cmp 	_dw2,36
		jg		@err_r
		inc 	_lpInputMem				
		jmp 	@f 													;是冒号,并且进制在[2-36]			_lpInputMem指向参数开头,判断编解码
		@err_r:
		sub 	ebx,eax
		$PF 	<'错误的输入进制 %s',ENDL>,ebx
		mov 	eax,1												;是冒号,进制不在[2-36]				显示错误,退出
		jmp 	@exit
		@@:
		;进制解码数字 -radix dc -n
		mov 	eax,_dwAction
		cmp 	eax,ACT_RADIX_DECODE	 	
		jne 	@f
		invoke	_conv_atoi,_lpInputMem,addr _qw1,sizeof _qw1,_dw1 		;以输出进制_dw1读取输入数字到_qw1
		invoke	_conv_itoa,addr _qw1,sizeof _qw1,_lpResultMem,_dw2,TRUE,TRUE
		$PTA 	_lpResultMem											;以输入进制_dw2输出_qw1
		jmp 	@exit
		@@:
		;进制编码数字 -radix ec -n
		invoke	_conv_atoi,_lpInputMem,addr _qw1,sizeof _qw1,_dw2 		;以输入进制_dw2读取输入数字到_qw1
		invoke	_conv_itoa,addr _qw1,sizeof _qw1,_lpResultMem,_dw1,TRUE,TRUE
		$PTA	_lpResultMem											;以输出进制_dw1输出_qw1
		jmp		@exit
		;----------------------------------------------------------------------------------------------------------------------
		;URL编解码	-url
		@url:
		invoke	_str_equi,_lpPathMem,2,$TZO('-url'),$TZO('-u')
		cmp 	eax,TRUE
		jne 	@base64
		;获取编码还是解码
		invoke	_cmd_get_argv,2,_lpPathMem,BUF_SIZE
		invoke	_str_equi,_lpPathMem,2,$TZO('-action'),$TZO('-a')
		cmp 	eax,TRUE
		jne 	@unknown
		;URL解码 -url -a dc
		invoke	_cmd_get_argv,3,_lpPathMem,BUF_SIZE
		invoke	_str_equi,_lpPathMem,2,$TZO('decode'),$TZO('dc')
		cmp 	eax,TRUE
		jne 	@f
		mov		_dwAction,ACT_URL_DECODE
		jmp 	@url_s
		@@:
		;URL编码 -url -a ec
		mov 	_dw1,FALSE							;_dw1保存全编码标志,默认为FALSE
		invoke	_str_equi,_lpPathMem,2,$TZO('encode'),$TZO('ec')
		cmp 	eax,TRUE
		jne 	@f
		mov		_dwAction,ACT_URL_ENCODE
		jmp 	@url_s
		@@:
		;URL全编码 -url -a eca
		invoke	_str_equi,_lpPathMem,2,$TZO('encodeall'),$TZO('eca')
		cmp 	eax,TRUE
		jne 	@f
		mov 	_dw1,TRUE							;全编码标志TRUE
		mov		_dwAction,ACT_URL_ENCODE_ALL
		jmp 	@url_s
		@url_s:
		;处理字符串
		invoke	_cmd_get_argv,4,_lpPathMem,BUF_SIZE
		invoke	_str_equi,_lpPathMem,2,$TZO('-string'),$TZO('-s')
		cmp 	eax,TRUE
		jne 	@url_f
		;url字符串解码 -url -a dc -s
		mov 	eax,_dwAction
		cmp 	eax,ACT_URL_DECODE	 	
		jne 	@f
		invoke	_str_url_decode,_lpInputMem,_lpResultMem,BUF_SIZE
		$PTA	_lpResultMem
		jmp 	@exit
		@@:
		;url字符串编码 -url -a ec -s
		invoke	_str_url_encode,_lpInputMem,_lpResultMem,BUF_SIZE,_dw1
		$PTA	_lpResultMem
		jmp		@exit
		@url_f:
		;处理文件
		invoke	_str_equi,_lpPathMem,2,$TZO('-file'),$TZO('-f')
		cmp 	eax,TRUE
		jne		@unknown
		;url文件编解码 -url -a ec|dc -f
		invoke	_HandleFile,_lpInputMem,BUF_SIZE,_dwAction,NULL,NULL
		jmp		@exit
		;----------------------------------------------------------------------------------------------------------------------
		;Base64编解码 -base64
		@base64:
		invoke	_str_equi,_lpPathMem,2,$TZO('-base64'),$TZO('-bs64')
		cmp 	eax,TRUE
		jne		@qr
		;获取编码还是解码
		invoke	_cmd_get_argv,2,_lpPathMem,BUF_SIZE
		invoke	_str_equi,_lpPathMem,2,$TZO('-action'),$TZO('-a')
		cmp 	eax,TRUE
		jne 	@unknown
		;base64解码 -base64 -a dc
		invoke	_cmd_get_argv,3,_lpPathMem,BUF_SIZE
		invoke	_str_equi,_lpPathMem,2,$TZO('decode'),$TZO('dc')
		cmp 	eax,TRUE
		jne 	@f
		mov		_dwAction,ACT_BASE64_DECODE
		jmp 	@base64_s
		@@:
		;base64编码 -base64 -a ec
		invoke	_str_equi,_lpPathMem,2,$TZO('encode'),$TZO('ec')
		cmp 	eax,TRUE
		jne 	@unknown
		mov	_dwAction,ACT_BASE64_ENCODE
		@base64_s:
		;处理字符串	-base64 -a xx -s
		invoke	_cmd_get_argv,4,_lpPathMem,BUF_SIZE
		invoke	_str_equi,_lpPathMem,2,$TZO('-string'),$TZO('-s')
		cmp 	eax,TRUE
		jne 	@base64_f
		invoke	_str_len,_lpInputMem
		mov		ebx,eax				;ebx保存字符串长度
		mov 	eax,_dwAction
		;base64字符串解码	-base64 -a dc -s
		cmp 	eax,ACT_BASE64_DECODE
		jne 	@f
		invoke	_str_bs64_decode,_lpInputMem,ebx,_lpResultMem,BUF_SIZE
		$PTA	_lpResultMem
		jmp		@exit
		@@:
		;base64字符串编码	-base64 -a ec -s
		invoke	_str_bs64_encode,_lpInputMem,ebx,_lpResultMem,BUF_SIZE
		$PTA	_lpResultMem
		jmp		@exit
		@base64_f:
		;处理文件
		invoke	_str_equi,_lpPathMem,2,$TZO('-file'),$TZO('-f')
		cmp 	eax,TRUE
		jne 	@unknown
		;base64文件编解码	-base64 -a ec|dc -f
		invoke	_HandleFile,_lpInputMem,BUF_SIZE,_dwAction,NULL,NULL
		jmp		@exit
		;----------------------------------------------------------------------------------------------------------------------
		;qr编解码 -qr
		@qr:
		invoke	_str_equi,_lpPathMem,1,$TZO('-qr')
		cmp 	eax,TRUE
		jne		@unknown
		;获取编码还是解码
		;qr编码 -qr ec
		invoke	_cmd_get_argv,2,_lpPathMem,BUF_SIZE
		invoke	_str_equi,_lpPathMem,2,$TZO('encode'),$TZO('ec')
		cmp 	eax,TRUE
		jne 	@unknown
		@qr_out_str:
		;输出文本	-qr ec out-str
		invoke	_cmd_get_argv,3,_lpPathMem,BUF_SIZE
		invoke	_str_cmpi,_lpPathMem,$TZO('out-str')
		cmp 	eax,0
		jne 	@qr_out_img
		mov 	_dwAction,ACT_QR_OUT_STR
		jmp 	@qr_s
		@qr_out_img:
		;输出图片	-qr ec out-img
		invoke	_str_cmpi,_lpPathMem,$TZO('out-img')
		cmp 	eax,0
		jne 	@qr_out_con
		mov 	_dwAction,ACT_QR_OUT_IMG
		jmp 	@qr_s
		@qr_out_con:
		;输出图片	-qr ec out-img
		invoke	_str_cmpi,_lpPathMem,$TZO('out-con')
		cmp 	eax,0
		jne 	@unknown
		mov 	_dwAction,ACT_QR_OUT_CON
		@qr_s:
		;处理字符串	-qr ec xxx -s
		invoke	_cmd_get_argv,4,_lpPathMem,BUF_SIZE
		invoke	_str_equi,_lpPathMem,2,$TZO('-string'),$TZO('-s')
		cmp 	eax,TRUE
		jne		@qr_f
		cmp 	_dwAction,ACT_QR_OUT_STR		;输出字符串
		jne 	@f
		invoke	_qr_str_to_buf,_lpInputMem,TRUE,NULL,0,NULL,NULL
		add 	eax,10
		mov 	_dw1,eax										;_dw1 = buffer所需长度
		invoke	HeapAlloc,hHeap,HEAP_NO_SERIALIZE or HEAP_ZERO_MEMORY,eax
		mov 	_dw2,eax										;_dw2 = 内存指针
		invoke	_qr_str_to_buf,_lpInputMem,TRUE,_dw2,_dw1,$TZO('  '),$TZO('██')
		$PTA	_dw2											;打印
		invoke	HeapFree,hHeap,HEAP_NO_SERIALIZE,_dw2
		jmp 	@exit
		@@:										
		cmp 	_dwAction,ACT_QR_OUT_IMG		;输出图片
		jne 	@f
		invoke	GetTempPath,BUF_SIZE,_lpPathMem
		invoke	_str_cat,_lpPathMem,$TZO('#7465_coder#.png')
		invoke	_qr_str_to_file,_lpInputMem,512,10,_lpPathMem,TRUE
		cmp 	eax,TRUE
		jne		@err
		invoke	_file_print,_lpPathMem,2048
		; invoke	DeleteFile,_lpPathMem
		mov 	eax,TRUE
		jmp 	@exit
		@@:										
		cmp 	_dwAction,ACT_QR_OUT_CON		;输出控制台
		jne 	@exit
		invoke	_qr_str_to_buf,_lpInputMem,TRUE,NULL,0,NULL,NULL
		add 	eax,10
		mov 	_dw1,eax										;_dw1 = buffer所需长度
		invoke	HeapAlloc,hHeap,HEAP_NO_SERIALIZE or HEAP_ZERO_MEMORY,eax
		mov 	_dw2,eax										;_dw2 = 内存指针
		invoke	_qr_str_to_buf,_lpInputMem,TRUE,_dw2,_dw1,$TZO('  '),$TZO('■')
		$PTA	_dw2											;打印
		invoke	HeapFree,hHeap,HEAP_NO_SERIALIZE,_dw2
		jmp 	@exit
		@qr_f:
		;处理文件
		jmp 	@unknown
	;----------------------------------------------------------------------------------------------------------------------
	@unknown:
	;未知选项处理
	invoke	_conv_sprintf,_lpResultMem,$TZO(<'未知选项: %s',ENDL>),_lpPathMem
	invoke	_prt_str_ex,STD_ERROR_HANDLE,_lpResultMem,eax
	mov		_dwRet,-1
	jmp 	@exit
	@err:
	;错误处理
	call 	GetLastError
	$PFL 	'错误代码: %d',eax
	mov 	_dwRet,eax
	jmp 	@exit
	@exit:
	;退出程序,释放内存
	invoke	HeapFree,hHeap,HEAP_NO_SERIALIZE,_lpPathMem
	invoke	HeapFree,hHeap,HEAP_NO_SERIALIZE,_lpInputMem
	invoke	HeapFree,hHeap,HEAP_NO_SERIALIZE,_lpResultMem
	invoke	HeapDestroy,hHeap
	invoke	ExitProcess,_dwRet
main endp

end main ;main作为程序入口函数

;汇编程序结束





























