package test

import "core:fmt"
print :: fmt.println

main :: proc() {
    print(sum_of_quadratics([]int{2, 3, 4}))
    // OUTPUT:
    // 29
}

// simple, 'first way I thought of' solution
// Average Time in Debug Build:      53 ns
// Average Time in Optimized Build:  21 ns
sum_of_quadratics :: proc "contextless" (l: []int) -> int {
    total := 0
    for val in l {
        total += (val * val)
    }
    return total
}

/*
This is a slice behind the scenes:

Raw_Slice :: struct {
	data: rawptr,
	len:  int,
}

That's why what gets sent over is a pointer and a length. (Thats' what a slice is.)

Rewritten Assembly (Intel Syntax with sub rsp)
NOTE: This is so much easier to understand! Good grief.

test.sum_of_quadratics:
    sub     rsp, 72                      ; Reserve 72 bytes of stack space

    mov     QWORD PTR [rsp+0], rsi       ; Store length
    mov     QWORD PTR [rsp+8], rdi       ; Store array pointer
    mov     rax, QWORD PTR [rsp+0]       ; Load length
    mov     rcx, QWORD PTR [rsp+8]       ; Load pointer
    mov     QWORD PTR [rsp+56], rcx      ; Redundant copy of pointer
    mov     QWORD PTR [rsp+64], rax      ; Redundant copy of length
    mov     QWORD PTR [rsp+24], 0        ; total = 0
    mov     QWORD PTR [rsp+32], rax      ; Save length again
    mov     QWORD PTR [rsp+40], -1       ; index = -1

.LBB9_2:                                 ; Loop start
    mov     rax, QWORD PTR [rsp+40]      ; Load index
    add     rax, 1                       ; index++
    mov     QWORD PTR [rsp+40], rax      ; Save index
    cmp     rax, QWORD PTR [rsp+32]      ; Compare index vs length
    jge     .LBB9_4                      ; If index >= length, exit

    mov     rax, QWORD PTR [rsp+8]       ; Load array pointer
    mov     rcx, QWORD PTR [rsp+40]      ; Load index
    mov     rax, QWORD PTR [rax + rcx*8] ; Load l[i]
    mov     QWORD PTR [rsp+16], rax      ; Save value
    mov     rax, QWORD PTR [rsp+16]      ; Load value
    imul    rax, QWORD PTR [rsp+16]      ; Square it
    add     rax, QWORD PTR [rsp+24]      ; Add to total
    mov     QWORD PTR [rsp+24], rax      ; Save total
    jmp     .LBB9_2                      ; Repeat loop

.LBB9_4:                                 ; Loop end
    mov     rax, QWORD PTR [rsp+24]      ; Load final total
    add     rsp, 72                      ; Restore stack
    ret                                  ; Return

*/
