;config=console

.386
.model flat,stdcall
.stack 4096


include		windows.inc
include		user32.inc
includelib	user32.lib
include		ole32.inc
includelib	ole32.lib
include		kernel32.inc
includelib	kernel32.lib

include		MyMemory.asm
include 	MyMacros.asm
include		MyCmd.asm
include 	MyString.asm
include 	MyFile.asm

.data
	buf 	byte 	'1234',13,10,'44ww4w'
	q1		qword 	12345678987654321
.const


.code
;--------------------------------------------------------------------------------
_f1 proc c uses ebx ecx edx esi edi,_q1:qword,_args:vararg
	$PFL 	'%q',addr _q1
	ret
_f1 endp
;--------------------------------------------------------------------------------
;

;main主函数
main proc
	local	_stMFR:MY_FILE_READ
	local	_buf[10240]:byte,_dw1,_dw2
	
	; invoke	_mcount,$TZO('wwwwww'),6,$TZO(<'w'>),1,addr _dw1
	; $PNL 	_dw1
	
	;-----------------------------------
	; invoke	_f1,q1
	
	
	;--------------------------------------------------------------------
	; mov 	_stMFR.lpszPath,$TZO('0.txt')
	mov 	_stMFR.lpszPath,$TZO('ansi.txt')
	; mov 	_stMFR.lpszPath,$TZO('F:\System\SysImg\win10\cn_windows_10_consumer_editions_version_1909_updated_jan_2020_x64_dvd_47161f17.iso')
	; mov 	_stMFR.lpszPath,$TZO('F:\SYNC\PROJECT\notepad++\asm\App32\coder\coder.exe')
	mov 	_stMFR.dwBufSize,102400
	
	;------------------------------------------------------------------
	invoke	_fopen,addr _stMFR
	
	;-------------------------------------------------------------------
	; invoke	_fseek,addr _stMFR,-100,NULL,FILE_END
	; invoke	_fget,addr _stMFR,addr _buf,30,addr _dw1
	; $PTVL	_buf
	
	
	;-------------------------------------------------------------------
	; @@:
	; invoke	_flodsb,addr _stMFR
	; jc 		@exit
	; $PNL 	al
	; $PTL	'--------------'
	; invoke	_fseek,addr _stMFR,1,NULL,FILE_CURRENT
	; jnc 	@b
	; $PTL 	'seek error'
	
	;-------------------------------------------------------------------
	; invoke	_findex,addr _stMFR,$TO(<10>),1,addr _dw1
	; $PNL 	_dw1
	
	
	;-------------------------------------------------------------------
	invoke	_fcount,addr _stMFR,$TZO('img'),3,addr _dw1
	$PNL  	_dw1
	
	;-------------------------------------------------------------------
	; @@:
	; invoke	_mem_fill,addr _buf,sizeof _buf-1,0
	; invoke	_fslice,addr _stMFR,addr _buf,sizeof _buf,$TO(<13,10>),2,addr _dw1
	; jc 		@exit
	; $PTVL	_buf
	; jmp		@b
	
	@exit:
	;退出
	$PAUSE
	invoke	ExitProcess,0
main endp

end main ;main作为程序入口函数

;汇编程序结束





































