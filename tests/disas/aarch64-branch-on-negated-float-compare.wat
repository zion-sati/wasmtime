;;! target = "aarch64"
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
;;       stp     x29, x30, [sp, #-0x10]!
;;       mov     x29, sp
;;       fcmp    d0, d1
;;       b.le    #0x1c
;;   10: mov     w2, #2
;;       ldp     x29, x30, [sp], #0x10
;;       ret
;;   1c: mov     w2, #1
;;   20: ldp     x29, x30, [sp], #0x10
;;   24: ret
;;
;; wasm[0]::function[1]:
;;       stp     x29, x30, [sp, #-0x10]!
;;       mov     x29, sp
;;       fcmp    s0, s1
;;       b.ne    #0x5c
;;   50: mov     w2, #2
;;       ldp     x29, x30, [sp], #0x10
;;       ret
;;   5c: mov     w2, #1
;;   60: ldp     x29, x30, [sp], #0x10
;;   64: ret
