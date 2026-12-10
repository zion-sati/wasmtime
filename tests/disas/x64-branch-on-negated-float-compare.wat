;;! target = "x86_64"
;;! test = "compile"

;; Branching on the negation of a float comparison branches on the
;; complemented condition, which includes the unordered (NaN) case, rather
;; than materializing the comparison and testing it.

(module
  (func (export "eqz_f64_gt") (param f64 f64) (result i32)
    (if (i32.eqz (f64.gt (local.get 0) (local.get 1)))
      (then (return (i32.const 1))))
    (i32.const 2))
  (func (export "eqz_f32_eq") (param f32 f32) (result i32)
    (if (i32.eqz (f32.eq (local.get 0) (local.get 1)))
      (then (return (i32.const 1))))
    (i32.const 2)))
;; wasm[0]::function[0]:
;;       pushq   %rbp
;;       movq    %rsp, %rbp
;;       ucomisd %xmm1, %xmm0
;;       jbe     0x18
;;    e: movl    $2, %eax
;;       movq    %rbp, %rsp
;;       popq    %rbp
;;       retq
;;   18: movl    $1, %eax
;;   1d: movq    %rbp, %rsp
;;   20: popq    %rbp
;;   21: retq
;;
;; wasm[0]::function[1]:
;;       pushq   %rbp
;;       movq    %rsp, %rbp
;;       ucomiss %xmm1, %xmm0
;;       jp      0x5d
;;       jne     0x5d
;;   53: movl    $2, %eax
;;       movq    %rbp, %rsp
;;       popq    %rbp
;;       retq
;;   5d: movl    $1, %eax
;;   62: movq    %rbp, %rsp
;;   65: popq    %rbp
;;   66: retq
