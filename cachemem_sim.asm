;===============================================================================
; SEMESTER PROJECT - CACHE MEMORY SIMULATOR
; Computer Organization & Assembly Language
;===============================================================================

INCLUDE Irvine32.inc

;===============================================================================
; CONSTANTS - Using EQU
;===============================================================================
CACHE_SIZE          EQU 64
BLOCK_SIZE          EQU 8
NUM_BLOCKS          EQU 8
MEMORY_SIZE         EQU 256
NUM_SETS_TWO_WAY    EQU 4
MAX_ACCESSES        EQU 100

CACHE_DIRECT        EQU 1
CACHE_FULLY         EQU 2
CACHE_TWO_WAY       EQU 3

;===============================================================================
; DATA SEGMENT
;===============================================================================
.data

; Cache Type Variables
selected_type       dd CACHE_DIRECT
cache_type_str      db "Cache Type: ",0
direct_str          db "Direct Mapped",0
fully_str           db "Fully Associative (LRU)",0
way_two_str         db "2-Way Set Associative (LRU)",0

; Cache Storage
cache_valid         db NUM_BLOCKS dup(0)
cache_tag           dd NUM_BLOCKS dup(-1)
cache_data          db NUM_BLOCKS * BLOCK_SIZE dup(0)
cache_lru           dd NUM_BLOCKS dup(0)
way_valid           db NUM_BLOCKS dup(0)
way_tag             dd NUM_BLOCKS dup(-1)
way_lru             dd NUM_SETS_TWO_WAY dup(0)

; Memory Access Variables
memory_address      dd 0
num_accesses        dd 0
access_history      dd MAX_ACCESSES dup(0)
access_pattern      dd 0

; Cache Operation Variables
hit_count           dd 0
miss_count          dd 0
is_hit              db 0
cache_index         dd 0
cache_set           dd 0
address_tag         dd 0
block_offset        dd 0
way_hit             dd 0

; Performance Analysis Variables
hit_rate            real8 0.0
miss_rate           real8 0.0
total_accesses      dd 0
execution_cycles    dd 0
memory_usage        dd 0
instruction_count   dd 0
seq_hits            dd 0
seq_misses          dd 0
rand_hits           dd 0
rand_misses         dd 0
local_hits          dd 0
local_misses        dd 0

; UI Strings
top_border          db "================================================================================",0
mid_border          db "--------------------------------------------------------------------------------",0
bottom_border       db "================================================================================",0
title_line          db "                             CACHE MEMORY SIMULATOR                             ",0

main_menu           db "                              M A I N   M E N U                                  ",0
menu1               db "                          [1] Interactive Mode                                   ",0
menu2               db "                          [2] Test Pattern Mode                                  ",0
menu3               db "                          [3] Change Cache Type                                  ",0
menu4               db "                          [4] View Statistics                                    ",0
menu5               db "                          [5] Exit Program                                       ",0
menu_prompt         db "                          Enter your choice (1-5): ",0

cache_menu_title    db "                          CACHE TYPE SELECTION                                   ",0
cache_opt1          db "                          [1] Direct Mapped Cache                                ",0
cache_opt2          db "                          [2] Fully Associative Cache                            ",0
cache_opt3          db "                          [3] 2-Way Set Associative Cache                        ",0
cache_prompt        db "                          Select cache type (1-3): ",0

interactive_title   db "                          INTERACTIVE MODE                                       ",0
address_prompt      db "                          Enter address (0-255, -1 to exit): ",0
hit_msg             db "                          [HIT]  Address ",0
miss_msg            db "                          [MISS] Address ",0
invalid_msg         db "                          INVALID ADDRESS! Use 0-255                             ",0

cache_title         db "                          CACHE STATE                                            ",0
direct_header       db "   Block | Valid |    Tag    |  LRU                                              ",0
direct_sep          db "   ------+-------+-----------+-------                                            ",0

stats_title         db "                          PERFORMANCE STATISTICS                                 ",0
stats_config        db "  Cache Configuration:                                                           ",0
stats_size          db "    * Total Cache Size:  ",0
stats_block         db "    * Block Size:        ",0
stats_blocks        db "    * Number of Blocks:  ",0
stats_accesses      db "  Access Statistics:                                                             ",0
stats_total         db "    * Total Accesses:    ",0
stats_hits          db "    * Cache Hits:        ",0
stats_misses        db "    * Cache Misses:      ",0
stats_hit_rate      db "    * Hit Rate:          ",0
stats_miss_rate     db "    * Miss Rate:         ",0
stats_performance   db "  Performance Metrics:                                                           ",0
stats_cycles        db "    * Estimated Cycles: ",0
stats_memory        db "    * Memory Usage:      ",0
stats_instr         db "    * Instruction Count: ",0
bytes_str           db " bytes",0
percent_str         db "%",0

test_title          db "                          TEST PATTERN MODE                                      ",0
test_running        db "  Running test patterns...                                                       ",0
test_seq            db "  Pattern 1: Sequential Access - ",0
test_rand           db "  Pattern 2: Random Access - ",0
test_local          db "  Pattern 3: Localized Access - ",0
hits_str            db " hits, ",0
misses_str          db " misses",0

analysis_title      db "                          ANALYSIS AND EVALUATION                                ",0
analysis_opt1       db "  1. Temporal locality improves hit rate significantly                          ",0
analysis_opt2       db "  2. Fully associative gives best hit rate but higher cost                      ",0
analysis_opt3       db "  3. 2-way associative balances performance and cost                            ",0
analysis_opt4       db "  4. Larger block size reduces conflict misses                                  ",0
analysis_opt5       db "  5. Sequential patterns have lower hit rates                                   ",0

press_any_key       db "                          Press any key to continue...                          ",0
empty_line          db "                                                                                ",0
space_str           db " ",0
hundred             dd 100

;===============================================================================
; CODE SEGMENT
;===============================================================================
.code

;===============================================================================  
; UTILITY PROCEDURES
;===============================================================================

DisplayHeader proc
    call Clrscr
    call Crlf
    mov edx, offset top_border
    call WriteString
    call Crlf
    mov edx, offset title_line
    call WriteString
    call Crlf
    call WriteString
    call Crlf
    mov edx, offset top_border
    call WriteString
    call Crlf
    ret
DisplayHeader endp

DisplaySeparator proc
    mov edx, offset mid_border
    call WriteString
    call Crlf
    ret
DisplaySeparator endp

WaitForKey proc
    call Crlf
    mov edx, offset bottom_border
    call WriteString
    call Crlf
    mov edx, offset press_any_key
    call WriteString
    call Crlf
    mov edx, offset bottom_border
    call WriteString
    call Crlf
    call ReadChar
    ret
WaitForKey endp

;===============================================================================
; MODULE 1: MEMORY ACCESS GENERATOR
;===============================================================================

GetUserAddress proc
    mov edx, offset address_prompt
    call WriteString
    call ReadInt
    mov memory_address, eax
    ret
GetUserAddress endp

GenerateRandomAddress proc
    mov eax, MEMORY_SIZE
    call RandomRange
    mov memory_address, eax
    ret
GenerateRandomAddress endp

ValidateAddress proc
    cmp memory_address, 0
    jl invalid
    cmp memory_address, MEMORY_SIZE-1
    jg invalid
    mov al, 1
    ret
invalid:
    mov al, 0
    ret
ValidateAddress endp

RecordAccess proc
    push esi
    mov esi, num_accesses
    mov eax, memory_address
    mov access_history[esi*4], eax
    inc num_accesses
    inc total_accesses
    pop esi
    ret
RecordAccess endp

;===============================================================================
; MODULE 2: CACHE STRUCTURE & STORAGE
;===============================================================================

InitializeCache proc
    push ecx
    push esi
    
    mov hit_count, 0
    mov miss_count, 0
    mov num_accesses, 0
    mov total_accesses, 0
    
    mov ecx, NUM_BLOCKS
    mov esi, 0

init_loop:
    mov cache_valid[esi], 0
    mov cache_tag[esi*4], -1
    mov cache_lru[esi*4], 0
    inc esi
    loop init_loop
    
    pop esi
    pop ecx
    ret
InitializeCache endp

LoadIntoCache proc
    mov cache_valid[ebx], 1
    mov cache_tag[ebx*4], ecx
    ret
LoadIntoCache endp

;===============================================================================
; MODULE 3: HIT/MISS DETECTION LOGIC
;===============================================================================

CheckCacheHit proc
    push eax
    push ebx
    push ecx
    push edx
    push esi
    
    ; Calculate block number and cache index
    mov eax, memory_address
    mov ebx, BLOCK_SIZE
    xor edx, edx
    div ebx
    mov block_offset, edx
    
    mov ebx, NUM_BLOCKS
    xor edx, edx
    div ebx
    mov cache_index, edx
    mov address_tag, eax
    
    ; Check if in cache
    mov esi, cache_index
    mov al, cache_valid[esi]
    cmp al, 0
    je cache_miss
    
    mov eax, cache_tag[esi*4]
    cmp eax, address_tag
    jne cache_miss
    
    ; CACHE HIT
    mov is_hit, 1
    inc hit_count
    jmp hit_done
    
cache_miss:
    ; CACHE MISS
    mov is_hit, 0
    inc miss_count
    
    ; Load into cache
    mov ebx, cache_index
    mov ecx, address_tag
    call LoadIntoCache
    
hit_done:
    pop esi
    pop edx
    pop ecx
    pop ebx
    pop eax
    ret
CheckCacheHit endp

DisplayResult proc
    cmp is_hit, 1
    je show_hit
    
    mov edx, offset miss_msg
    call WriteString
    mov eax, memory_address
    call WriteDec
    call Crlf
    ret
    
show_hit:
    mov edx, offset hit_msg
    call WriteString
    mov eax, memory_address
    call WriteDec
    call Crlf
    ret
DisplayResult endp

;===============================================================================
; MODULE 4: STATISTICS & ANALYSIS
;===============================================================================

CalculateRates proc
    finit
    
    mov eax, total_accesses
    cmp eax, 0
    je zero_rates
    
    fild hit_count
    fild total_accesses
    fdivp
    fild hundred
    fmulp
    fstp hit_rate
    
    fld hundred
    fld hit_rate
    fsubp
    fstp miss_rate
    jmp done_rates
    
zero_rates:
    fldz
    fstp hit_rate
    fldz
    fstp miss_rate
    
done_rates:
    ret
CalculateRates endp

DisplayCacheState proc
    call Crlf
    mov edx, offset mid_border
    call WriteString
    call Crlf
    
    mov edx, offset cache_title
    call WriteString
    call Crlf
    
    mov edx, offset direct_header
    call WriteString
    call Crlf
    mov edx, offset direct_sep
    call WriteString
    call Crlf
    
    mov ecx, NUM_BLOCKS
    mov esi, 0
    
disp_loop:
    mov eax, esi
    call WriteDec
    
    mov edx, offset space_str
    call WriteString
    
    movzx eax, cache_valid[esi]
    call WriteDec
    
    mov edx, offset space_str
    call WriteString
    
    mov eax, cache_tag[esi*4]
    call WriteDec
    
    mov edx, offset space_str
    call WriteString
    
    mov eax, cache_lru[esi*4]
    call WriteDec
    call Crlf
    
    inc esi
    loop disp_loop
    
    ret
DisplayCacheState endp

DisplayStatistics proc
    call CalculateRates
    
    call Crlf
    mov edx, offset stats_title
    call WriteString
    call Crlf
    mov edx, offset mid_border
    call WriteString
    call Crlf
    
    mov edx, offset stats_config
    call WriteString
    call Crlf
    
    mov edx, offset stats_size
    call WriteString
    mov eax, CACHE_SIZE
    call WriteDec
    mov edx, offset bytes_str
    call WriteString
    call Crlf
    
    mov edx, offset stats_block
    call WriteString
    mov eax, BLOCK_SIZE
    call WriteDec
    mov edx, offset bytes_str
    call WriteString
    call Crlf
    
    mov edx, offset stats_blocks
    call WriteString
    mov eax, NUM_BLOCKS
    call WriteDec
    call Crlf
    
    mov edx, offset stats_accesses
    call WriteString
    call Crlf
    
    mov edx, offset stats_total
    call WriteString
    mov eax, total_accesses
    call WriteDec
    call Crlf
    
    mov edx, offset stats_hits
    call WriteString
    mov eax, hit_count
    call WriteDec
    call Crlf
    
    mov edx, offset stats_misses
    call WriteString
    mov eax, miss_count
    call WriteDec
    call Crlf
    
    mov edx, offset stats_hit_rate
    call WriteString
    fld hit_rate
    call WriteFloat
    mov edx, offset percent_str
    call WriteString
    call Crlf
    
    mov edx, offset stats_miss_rate
    call WriteString
    fld miss_rate
    call WriteFloat
    mov edx, offset percent_str
    call WriteString
    call Crlf
    
    mov edx, offset stats_performance
    call WriteString
    call Crlf
    
    mov eax, execution_cycles
    mov edx, offset stats_cycles
    call WriteString
    call WriteDec
    call Crlf
    
    mov edx, offset stats_memory
    call WriteString
    mov eax, CACHE_SIZE
    add eax, 100
    call WriteDec
    mov edx, offset bytes_str
    call WriteString
    call Crlf
    
    ret
DisplayStatistics endp

RunTestPatterns proc
    pushad
    
    call Crlf
    mov edx, offset test_title
    call WriteString
    call Crlf
    mov edx, offset mid_border
    call WriteString
    call Crlf
    
    mov edx, offset test_running
    call WriteString
    call Crlf
    
    call InitializeCache
    
    ; Test 1: Sequential
    mov ecx, 20
    mov ebx, 0
test_seq_loop:
    mov memory_address, ebx
    call CheckCacheHit
    add ebx, 8
    loop test_seq_loop
    
    mov edx, offset test_seq
    call WriteString
    mov eax, hit_count
    call WriteDec
    mov edx, offset hits_str
    call WriteString
    mov eax, miss_count
    call WriteDec
    call Crlf
    
    call InitializeCache
    
    ; Test 2: Random
    mov ecx, 20
test_rand_loop:
    call GenerateRandomAddress
    call CheckCacheHit
    loop test_rand_loop
    
    mov edx, offset test_rand
    call WriteString
    mov eax, hit_count
    call WriteDec
    mov edx, offset hits_str
    call WriteString
    mov eax, miss_count
    call WriteDec
    call Crlf
    
    call InitializeCache
    
    ; Test 3: Localized
    mov ecx, 20
test_local_loop:
    mov eax, 20
    call RandomRange
    cmp eax, 16
    jg local_other
    mov memory_address, 42
    jmp local_do_check
local_other:
    call GenerateRandomAddress
local_do_check:
    call CheckCacheHit
    loop test_local_loop
    
    mov edx, offset test_local
    call WriteString
    mov eax, hit_count
    call WriteDec
    mov edx, offset hits_str
    call WriteString
    mov eax, miss_count
    call WriteDec
    call Crlf
    
    popad
    ret
RunTestPatterns endp

DisplayAnalysis proc
    call Crlf
    mov edx, offset analysis_title
    call WriteString
    call Crlf
    mov edx, offset mid_border
    call WriteString
    call Crlf
    
    mov edx, offset analysis_opt1
    call WriteString
    call Crlf
    mov edx, offset analysis_opt2
    call WriteString
    call Crlf
    mov edx, offset analysis_opt3
    call WriteString
    call Crlf
    mov edx, offset analysis_opt4
    call WriteString
    call Crlf
    mov edx, offset analysis_opt5
    call WriteString
    call Crlf
    
    ret
DisplayAnalysis endp

;===============================================================================
; MAIN PROCEDURE
;===============================================================================

main proc
    call Randomize
    mov selected_type, CACHE_DIRECT
    call InitializeCache

main_menu_loop:
    call DisplayHeader
    
    mov edx, offset main_menu
    call WriteString
    call Crlf
    call DisplaySeparator
    
    mov edx, offset menu1
    call WriteString
    call Crlf
    mov edx, offset menu2
    call WriteString
    call Crlf
    mov edx, offset menu3
    call WriteString
    call Crlf
    mov edx, offset menu4
    call WriteString
    call Crlf
    mov edx, offset menu5
    call WriteString
    call Crlf
    call DisplaySeparator
    
    mov edx, offset menu_prompt
    call WriteString
    call ReadInt
    
    cmp eax, 1
    je do_interactive
    cmp eax, 2
    je do_testpattern
    cmp eax, 3
    je do_changetype
    cmp eax, 4
    je do_stats
    cmp eax, 5
    je do_exit
    jmp main_menu_loop
    
do_interactive:
    call InteractiveMode
    jmp main_menu_loop
    
do_testpattern:
    call TestPatternMode
    jmp main_menu_loop
    
do_changetype:
    call ChangeCacheType
    jmp main_menu_loop
    
do_stats:
    call DisplayHeader
    call DisplayStatistics
    call DisplayAnalysis
    call WaitForKey
    jmp main_menu_loop
    
do_exit:
    call DisplayHeader
    mov edx, offset bottom_border
    call WriteString
    call Crlf
    mov edx, offset empty_line
    call WriteString
    call Crlf
    mov edx, offset title_line
    call WriteString
    call Crlf
    call Crlf
    exit
    
main endp

;===============================================================================
; ADDITIONAL PROCEDURES
;===============================================================================

ChangeCacheType proc
    call DisplayHeader
    
    mov edx, offset cache_menu_title
    call WriteString
    call Crlf
    call DisplaySeparator
    
    mov edx, offset cache_opt1
    call WriteString
    call Crlf
    mov edx, offset cache_opt2
    call WriteString
    call Crlf
    mov edx, offset cache_opt3
    call WriteString
    call Crlf
    
    call DisplaySeparator
    
    mov edx, offset cache_prompt
    call WriteString
    call ReadInt
    mov selected_type, eax
    
    cmp selected_type, 1
    jl invalid_type
    cmp selected_type, 3
    jg invalid_type
    jmp valid_type
    
invalid_type:
    mov selected_type, CACHE_DIRECT
    
valid_type:
    call InitializeCache
    ret
ChangeCacheType endp

InteractiveMode proc
interactive_loop:
    call DisplayHeader
    call DisplaySeparator
    
    mov edx, offset interactive_title
    call WriteString
    call Crlf
    call DisplaySeparator
    
    call GetUserAddress
    
    cmp memory_address, -1
    je exit_interactive
    
    call ValidateAddress
    cmp al, 1
    jne invalid_address
    
    call RecordAccess
    call CheckCacheHit
    call DisplayResult
    
    mov eax, num_accesses
    mov ebx, 5
    xor edx, edx
    div ebx
    cmp edx, 0
    jne skip_display
    call DisplayCacheState
    
skip_display:
    jmp interactive_loop
    
invalid_address:
    mov edx, offset invalid_msg
    call WriteString
    call Crlf
    call WaitForKey
    jmp interactive_loop
    
exit_interactive:
    ret
InteractiveMode endp

TestPatternMode proc
    call DisplayHeader
    call RunTestPatterns
    call DisplayAnalysis
    call DisplayStatistics
    call WaitForKey
    ret
TestPatternMode endp

END main