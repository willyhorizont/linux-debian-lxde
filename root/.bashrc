# \[\e[1;96m\]\u = user #CCFF00 (Slot 11).
# \[\e[1;94m\]@ = @ #00ADD8 (Slot 9).
# \[\e[1;95m\]\h = hostname #FF1493 (Slot 10).
# \[\e[1;94m\]@ = @ #00ADD8 (Slot 9).
# \[\e[1;96m\][\$PROMPT_TIME] = [timestamp] #CCFF00 (Slot 11).
# \[\e[1;94m\]: = : #00ADD8 (Slot 9).
# \[\e[1;95m\]\w/ = dir #FF1493 (Slot 10) + Suffix /.
# \n\[\e[1;94m\]\$ atau \# = Newline and $ or # #00ADD8 (Slot 9).
# \[\e[0m\]  = last space and command #CCFF00 (Reset to default).

PROMPT_COMMAND='PROMPT_TIME=$(date "+%a-%d-%b-%Y|%I:%M:%S%p")'
PS1="\[\e[1;96m\]\u\[\e[1;94m\]@\[\e[1;95m\]\h\[\e[1;94m\]@\[\e[1;96m\][\$PROMPT_TIME]\[\e[1;94m\]:\[\e[1;95m\]\w/\[\e[0m\]\n\[\e[1;94m\]#\[\e[0m\] "
