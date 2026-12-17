> Source: talk "Intro to Cats-Effect" (Gavin Bisesi, thoughtbot), https://www.youtube.com/watch?v=83pXEdCpY4A
> **The talk uses Cats Effect 2.** `ContextShift`, `Blocker` and `Timer` no longer exist in CE3. Replacements are marked with **CE3**,
> source: https://typelevel.org/cats-effect/docs/migration-guide

### Cats Effect is a "Functional Side Effect Library"
- programming with "pure functions"
- aka programming with *Referential Transparency*
- *Referential Transparency* = "Any expression can be replaced by its definition (or its result) without changing the meaning" -> names describe the outcome exactly
- Referential Transparency keeps large codebases clean
  - devs can read and understand (without knowing the rest of the codebase)
  - change existing code without breaking it
  - ...

### Combinators
- composable building block functions that modify some input in a reusable way
- map, filter

### IO[A] values 
- description of a computation - (does not run immediately)
- (type parameterised on A)
- 1. eventually produces a value of A
- 2. or Fail with a Throwable
- 3. or Never complete
- **CE3:** or be Canceled (third case of `Outcome`)

### typeclasses
- describe capabilities of a type `F[_]`, e.g. `Monad` = can be sequenced, `Concurrent` = can fork fibers
- allows more generic code and multi-library compatibility

### IO vs Future 
**Actions:**
- IO is a value that describes how to perform an action (possibly asynchronous)
- Future is a handle to the result of an already-running action (possibly asynchronous)
**Speed:**
- IO is optimized for throughput
- Future is optimized for fairness
- **CE3:** IO also has fairness: the runtime inserts an automatic yield into long-running fibers (https://typelevel.org/cats-effect/docs/concepts)
**Cancellation:**
- Future is not cancellable - once constructed, it can't be stopped
	- bc. only handles the running action
	- Wasted resources
- IO[A] can be concurrently forked, and then joined or canceled

### IO Execution
- Can describe both concurrency and parallelism
- Uses N:M green-threading -> Cheap: thousands of concurrent Fibers are not a problem
- Nonblocking asynchronous execution
	- Run as few as 1 thread

### IO Concurrency
Both low-level **Fibers** and high-level combinators
- Forking: `io.start`, **Fiber**
- Cancellation (low level): `Fiber#cancel`
- Cancellation (high level):
	- `IO.race(first, second)` - concurrently execute, return the winner (`IO[Either[A, B]]`) and cancel the loser
	- `io.timeout(duration)` - fails with TimeoutException if not complete within duration
	- `io.timeoutTo(duration, fallbackIO)` - Execute fallbackIO if io is not complete within duration
- Nonblocking asynchronous sleep: `IO.sleep(duration)` (CE2: `Timer[IO].sleep`)
- Concurrent execution: start, listOfIO.parSequence, (ioA, ioB).parTupled

### IO vs Future - Concurrency
- IO has concurrency via explicit combinators - "Hey I want to run these 2 concurrently"
- Future has concurrency depending on where you invoke functions

#relevant concurrent running not transparent with Futures
![[Pasted image 20261216113109.png]]
https://youtu.be/83pXEdCpY4A?t=880

#relevant Example Problem with Referential Transparency with Futures -> this is not transparent, because it depends where it is called how this behaves
![[Pasted image 20261216113722.png]]
https://youtu.be/83pXEdCpY4A?t=906

4 examples - 2 sequential, 2 concurrent
![[Pasted image 20261216115307.png]]

### Syntax meaning
- `<-` Syntactic Sugar. Compiler transforms to a chain of `flatMap` calls, the last one is a `map`. Right side: the effect, left side: the name of its result. Describes sequential execution
- `jobOne.start` returns an IO of the Fiber/ handle to the Fiber
- `j1Fiber.join` returns an Outcome
	- CE3: `IO[Outcome[IO, Throwable, A]]` (`Succeeded` / `Errored` / `Canceled`), `joinWithNever` unwraps to `IO[A]`
	- CE2 (slide from the video): `join` returned `IO[A]` directly
	- Source: https://github.com/typelevel/cats-effect/blob/series/3.x/kernel/shared/src/main/scala/cats/effect/kernel/Fiber.scala
- Fiber example: started one after another, then run concurrently. `start` returns immediately, `join` waits
	- duration ≈ max(jobOne, jobTwo) instead of the sum
	- manual fibers can leak: if jobOne fails, jobTwo keeps running. `parTupled` cancels the other job

### Resource Management
`Resource[IO, A]` describes the ability to initialize and release a resource
• Similar to try/finally, but composable and referentially transparent
• catch/finally aren't transparent - they don't talk about return values.
• Allows tracking resource lifetime at the type level
• Function accepting a `Resource[IO, A]` parameter will acquire and
release internally
• Function accepting A reuses the live value
• Allows guaranteed finalization
• Whether the function given to use completes, fails, or is cancelled, the
Resource is closed. Will not leak.

### A tour of cats-effect (CE2, see **CE3** for the current names)
• Utilities around Thread pools, controlling where and when things execute
• ContextShift - A "pure" counterpart to ExecutionContext
	- **CE3:** removed. `IO.cede` to yield, `evalOn(ec)` to run on another pool
• Blocker - Used together with ContextShift to handle thread-blocking
work.
	- **CE3:** removed. `IO.blocking(...)` or `IO.interruptible(...)`
• Timer - Get the time, delay execution until a time
	- **CE3:** replaced by `Clock` (time) and `Temporal` (sleep), in practice `IO.sleep`, `IO.realTime`
• Concurrency primitives
• Semaphore - Has N permits, can acquire or release permits as needed.
Acquire blocks until permits are available (blocks only the fiber, not the thread)
• Ref - Lock-free concurrency-safe mutable shared memory
• Deferred - A pure promise. Can complete with a value or get the
completed value. Get blocks until complete (only the fiber, not the thread).
• IOApp - Whole "pure" applications

### Thread Pool Management

**Best Practices** 
> different kind of work should be in different thread pools
1. Computation Pool 
	- 1 Thread per Core - avoid blocking at all costs
	- Work-Stealing = every thread has its own queue, an idle thread steals work from the others	
	- CE3: `WorkStealingThreadPool`, reason why *scheduling* fibers is efficient
	- Fibers are cheap because they are small heap objects (~150 bytes) and not OS threads (https://typelevel.org/cats-effect/docs/concepts)
	- blocked thread = lost core
2. Event Dispatcher - avoid work at all costs
	- only waits for events (network data, timers), hands work to Computation pool
	- should notify immediately (highest prio) -> 1 or few threads
3. Blocking IO
	- unbounded = no max thread count, otherwise blocking calls queue up (risk of deadlock)
	- caching = idle threads are reused, removed after some idle time (like `Executors.newCachedThreadPool()`)
	- CE3: `IO.blocking(...)` moves a call to this pool

Source: Daniel Spiewak, "Thread Pools", https://gist.github.com/djspiewak/46b543800958cf61af6efa8e072bfd5c

**Execution Context** 
- = the interface to a specific Thread Pool; 1 EC per pool
- ContextShift is a "pure" variant of ExecutionContext (CE2 only)
- Threads are expensive: each has its own stack, ~1 MB by default (depends on JVM and OS) -> (re)use few threads
- Executioncontext.global - Scala standard thread pool (ForkJoinPool, parallelism = number of cores)
	- can be used as Computation Pool, but is not a pure one, see below
	- **CE3:** IO does not use it, `IOApp` brings its own pool
- Why does the Computation pool threads not block the threads of Event Dispatcher pool?
	- OS assigns computation time slots - rotates the threads
	- Computation pool has 1 thread per CPU core -> can leverage all CPU cores most of the time, when no other thread needs CPU
	- Event Dispatcher sleeps most of the time
	- linux roughly prioritizes threads that slept for some time/ don't take much computation effort

**ExecutionContext.global**
- is not ideal - designed for mixed: cpu + blocking-io work in a single pool
- optimal for neither
- global only creates more threads than cpu cores if the blocking call is wrapped in `scala.concurrent.blocking { ... }` -> cpu bound work suffers in performance from context switching
- without `blocking { ... }` (or if the limit is reached) no new thread is created -> the blocked thread occupies one of the few pool threads, the pool can starve. The CPU core itself is idle
- Source: https://docs.scala-lang.org/overviews/core/futures.html

### Blocking Threads
blocking threads should be avoided
- the pool thread is doing no work, waiting for a result while it could be computing something else
- reduces throughput for concurrent work

example
![[Pasted image 20261217111232.png]]

### Migrating/ Converting from Future to IO
- Future -> IO: `IO.fromFuture(IO(createFuture()))`. The Future must be created *inside* the `IO(...)`, otherwise it is already running
- IO -> Future: `io.unsafeToFuture()` (needs an `IORuntime`)

#relevant 
Cats Effect vs. Futures - ExecutionContext:
Bei Futures musst du überall einen ExecutionContext mitgeben, auch bei jedem map. In Cats Effect 3 kümmert sich die Runtime darum, und nur für blockierende Aufrufe sagst du es ausdrücklich mit IO.blocking. Das ist ein Vergleichspunkt für „Code-Umfang“.

## Q & A

1. What is IO[A]
	- A datatype for - a description of a program that interacts with the world outside of the **pure** functional programming app
	- ends with **a value of type A**/ **a Throwable**/ **canceled**, or never ends
2. What returns `jobOne.start`/ `j1Fiber.join`?
	- `jobOne.start` returns an IO of the Fiber /handle to the Fiber
	- `j1Fiber.join` returns an Outcome
