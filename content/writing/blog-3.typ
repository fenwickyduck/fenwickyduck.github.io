#import "/typst/post.typ": *
#show: post.with(
  title: "MT26 1/2",
  date: "2026-11-07",
  draft: false,
  subtitle: [],
  description: "",
  toc: true,
)

I might have taken the "semi-regular posts" expectation too far. 

Year 2 has been fun. I've gotten myself involved with new activities and hobbies.

Helping run OxHack 2026 was eye-opening; I met cool people from all around the UK (and some abroad!) and it gave me some insight into what it would be like for me to organise an event in the future. 

I did the QRT maths competition and our team somehow won. Though I couldn't solve it during the competition, I thought Problem B3 (a mix of linear algebra and probability) was nice. When I read the solution, I was very happy to recognise that the kinds of ideas and observations involved were new to me, i.e. I wasn't close to solving it.

I also did the UKIEPC for the first time. Our team didn't do so badly (placed 32nd) which was surprising for us since we basically didn't prepare. One thing I realised was that the problem types are quite different to what I am used to from my experience in informatics olympiads and seeing teams bring in thick stacks of printed code with all sorts of algorithms which I didn't even know existed was mindblowing. I had a really fun time bouncing ideas with my wonderful teammates and hope to compete next year a bit more seriously if time allows it.

I was very anti quant in year 1 but I've decided to give it a fair chance to win me over so I've been doing Optiver's trading academy; that's been quite enlightening so far.

I am _mostly_ enjoying my modules this term, which are models of computation, concurrent programming, machine learning, quantum information and probability. Just a few things: 
- I don't actually know what we are expected to know in our machine learning module. There are *a lot* of derivations and _interpretations_ to the algorithms. I am trying my best to digest everything and hopefully my confusion will be resolved when I look at the past exam questions once I am done with the module. 
- Concurrent programming is a tricky one. The type of thinking is unfamiliar to me. I also find that the problems often leave room for interpretation, which is troublesome for me (though I am trying to overcome this!) as I always misinterpret the problem and solve a completely unintended version of the problem. I do think it's amazing that we are learning with Professor Gavin Lowe's concurrency library though, and I am starting to take a liking to `scala`. 
- I am really enjoying probability for its rigour, though sometimes I get caught off guard with maths concepts that only pure maths and MCS students have learnt. 

I've gotten myself hooked on SET (card game) and cryptic crosswords. When I started SET at the start of term, I was really slow and kept losing by a landslide to my friend J, but I can beat him _somewhat_ consistently now; I did practise a lot so I am proud of my efforts. Also, I am now apparently the cryptic crossword guy as a puzzlemaster in the Invariants. Here is one which I set for _Puzzles and Pizza_ which people thought was quite funny: 

#align(center)[
  Pie, say ... or a commenter's execution? 'Tis mad, a riot! (5)
]

I'll end this post with a maths problem a friend gave me. 

#align(center)[Prove there are no $n times n$ matrices $A$, $B$ s.t. $A B - B A = I$.] 

I had somewhat of a lead on the solution, but I couldn't make it work at the time and eventually asked for the solution... I was so annoyed when I heard it! I will defer the solution so I can keep you curious.

Anyhow, after the fact, I eventually got my lead to work!

Feel free to try the problem before scrolling, I will leave a bit of whitespace to avoid spoiling. 

#v(20em)

(_Proof Sketch_) If $A$ is invertible, then $A B$ and $B A$ are similar as $A^(-1) (A B) A = B A$. Over the complex field, any square matrix is guaranteed to have an eigenvector. Take an arbitrary eigenvector $arrow(v)$ and eigenvalue $lambda$ s.t. $(A B) arrow(v) = lambda arrow(v)$. Then, necessarily, $(B A) arrow(v) = (-1 + lambda) arrow(v)$. Now, notice $A B$ and $B A$ have the same eigenvalues as they are similar, so with this argument, it is possible to generate infinitely many eigenvalues: $lambda$, $-1 + lambda$, $-2 + lambda$, ... This is a contradiction. Therefore, for an invertible $A$, $A B - B A = I$ has no solution. 

Otherwise, let $c$ be an arbitrary constant that is not one of the finitely many eigenvalues of $A$. The key observation is $A B - B A = (A - c I) B - B (A - c I)$. This means that if for a singular $A$, $A B - B A = I$ has a solution then so does $(A - c I) B - B(A - c I) = I$. Now, notice $A$ is singular by assumption and $A - c I$ is invertible by the choice of $c$. Therefore, for a singular $A$, $A B - B A = I$ has no solution. #qed 

I thought this was quite a cool proof. Now, for the grand reveal of the intended solution: 

Just take the trace on both sides! If you tried the problem for a while and couldn't solve it, I bet you are feeling the same underwhelming feeling as I did. I was especially annoyed because I did try taking the trace on both sides, but I somehow thought trace wasn't a linear function... 

This was quite a _long_ blog. Thanks for reading if you made it here, and I will try to post more regularly. 

*P.S.* I just realised that $A B$ and $B A$ always share the same eigenvalues for all matrices $A$ and $B$ (and I literally proved this in my previous blog), so I don't even need to do casework on $A$ being invertible or not...  