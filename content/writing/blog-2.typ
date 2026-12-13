#import "/typst/post.typ": *
#show: post.with(
  title: "beautiful linear algebra problem",
  date: "2026-08-29",
  draft: false,
  subtitle: [Proving the Weinstein-Aronszajn identity: $det(I + A B) = det(I + B A)$],
  description: "",
  toc: true,
)

= Motivation 

Yesterday, in an attempt to prove the Weinstein-Aronszajn identity with a friend, we discovered some beautiful mathematics, so I thought I would write a blog about it.

= Statement 

If $A$ and $B$ are matrices of size $m times n$ and $n times m$ respectively, then
$ det(I_m + A B) = det(I_n + B A). $

= Proof

#lemma[
    Let $A$ and $B$ be of size $n times n$. Then, $det(A B - x I_n) = det(B A - x I_n)$.
] <lemma-1> 

#proof[
    If $A$ is invertible, then $A B - x I_n$ and $B A - x I_n$ are similar because $A^(-1) ( A B - x I_n ) A = B A - x I_n$. Similar matrices have the same determinant. So, the lemma holds in this case. 

    Otherwise, let $f(t) = A - t I_n$ and $g(t) = det( f(t) B - x I_n) - det( B f(t) - x I_n)$. Observe $f$ and $g$ are continuous functions. By the aforementioned argument, $f(t)$ is invertible $=> g(t) = 0$; that's every $t$ except the finitely many eigenvalues of $A$, so $g = 0$. Finally, notice $g(0) = 0$.  
]

#lemma[
    Let $A$ and $B$ be matrices of $m times n$ and $n times m$. Then 
    $ (-x)^(n - m) det(A B - x I_m) = det(B A - x I_n). $
] <lemma-2>

#proof[
    Let $n >= m$ WLOG. Define $hat(A)$ and $hat(B)$ as both $n times n$ matrices s.t. 

    $ hat(A) = mat(A; 0), quad hat(B) = mat(B, 0). $

    Then $hat(A) hat(B) $ and $hat(B) hat(A)$ are both $n times n$ matrices: 

    $ hat(A) hat(B) = mat(A B, 0; 0, 0), quad  hat(B) hat(A) = B A. $

    Using @lemma-1, $det(hat(A) hat(B) - x I_n) = det(hat(B) hat(A) - x I_n)$. 

    Note fdsa LHS $= (-x)^(n - m) det(A B - x I_m)$ and RHS $= det(B A - x I_n).$
] 

Finally, notice the identity is a special case of @lemma-2 when $x = -1$. #qed

= Remark 

Summary of the proof: 

- Observe a property holds for invertible matrices 
- Extend to all square matrices using a continuity argument 
- Generalise to all rectangular matrices

Although there is a much more direct and shorter proof using the Schur complement, going about the proof in this way has really been enlightening.

Specifically, given that the equality statement to be proven is composed of continuous functions, it is possible to extend something that holds for invertible matrices to all square matrices.

Additionally, by padding rectangular matrices in a certain way, it is possible to generalise a result for square matrices to rectangular matrices.


