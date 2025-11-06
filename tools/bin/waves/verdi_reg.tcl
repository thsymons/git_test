###################################
# verdi fsdb dump
###################################

call {$fsdbDumpfile} {"waves.fsdb"}
call {$fsdbDumpvars} {tb_top}
call {$fsdbDumpSVA}
call {$fsdbDumpMDA}

assertion -list -depth all -multiline -permoff tb_top
probe -create -assertions -assertdebug -depth all 

assertion -on -all -strict on

run

