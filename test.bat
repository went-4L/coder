@echo off & cd /d "%~dp0"
REM		/r 		/n	 	/r 		/n 		/r		MAC
REM		/n 		/r 		/n 		/r 		/n		UNIX
REM 	/r/n	/r 		/r/n 	/r 		/r/n	DOS
REM 	/r		/r/n 	/r/n 	/r/n 	/r/n	MAC
REM 	/n		/r/n 	/r/n 	/r/n 	/r/n	UNIX
REM 	/r		/n 		/n 		/n 		/n		MAC
REM 	/n		/r 		/r 		/r 		/r		UNIX
REM 	/r/n	/r 		/r 		/r 		/r		UNIX
coder -r 10 dc -s "97 13 10 98 13 10 99 13 10 100 13 10 101 13 10">0.txt
coder -r 10 dc -s "97 10 98 13 99 13 100 13 101 13">0.txt
pause&exit