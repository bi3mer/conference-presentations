---
marp: true
theme: default
paginate: true
class: gaia
---

# Intro to JavaScript

Colan Biemer

---

## Assumptions

- Only prereq is CS100 (Solving Business Problems with Information Technology)
- This lecture could be the first time a student ever sees real code (besides HTML and CSS)

---

## Outline

1. Brief History Behind JavaScript
2. Node.js
3. Basic Statements & Data Types
4. Displaying Output & Formatted Strings
5. Questions

---

# 1. Brief History Behind JavaScript

---

## Start of 1995

- The web was HTML and images
- Dynamic behavior impossible except for server side rendering

---

## What Is Server Side Rendering?

- Browser asks server for a page (e.g. user clicked login)
- Server builds new HTML based on the request (e.g. password field was empty → shows "Login failed, please enter a password")
- Browser reloads with new HTML page

---

## End of 1995

- Sun ships Java Applets — Java code that runs inside the page via a separate browser plugin you had to install
- Netscape ships JavaScript — lightweight, built into the page, no plugin needed

---

## Java Applets

[![Java Applets video](https://img.youtube.com/vi/ZqGSg4b_cZA/hqdefault.jpg)](https://youtu.be/ZqGSg4b_cZA?t=302)

---

## Why Did Applets Die Out?

- Slow
- Security risks
- Compatibility issues from the browser wars

---

## JavaScript

- Made by Brendan Eich, Netscape, May 1995.
- Due to time constraints, he built it in ten days.

---

## Main Features

- Dynamically typed
- Interpreted language
- Runs in the browser (client) and can read and modify the document object model (DOM)
- No easy way to run JS outside of the browser

---

# 2. Node.js

---

## What Is Node.js?

- Node.js (Ryan Dahl, 2009) lets JS run outside the browser

<br/>

```bash
node script.js
```

---

## Live Demo

```bash
$ node
> console.log("hello from the REPL")
```

```bash
$ node hello.js
```

---

# 3. Basic Statements & Data Types

---

## Data Types

- number
- boolean (`true` or `false`)
- array - `[1,2,3,....]`
- string (e.g. `"hi"`)
- object - `{ key: value, ... }`
- `null` / `undefined`

---

## Statements: Assignment

<!-- prettier-ignore -->
```js
let a;          // mutable variable declaration
a = true;       // variable assignment

let b = 1;      // mutable declaration + assignment

const c = "Hi"; // immutable assignment
```

---

## Statements vs. Expressions

<!-- prettier-ignore -->
```js
let a = 1; // statement — a complete instruction
1 + 1;     // expression — produces a value, not a full instruction
```

---

## Dynamic Typing

```js
let x = 5;
x = "now I'm a string";
```

---

## `null` vs `undefined`?

Both mean "no value" for different reasons.

- `undefined` - never assigned.
- `null` - assigned on purpose.

<!-- prettier-ignore -->
```js
let a;        // undefined
let b = null; // null
```

---

# 4. Displaying Output & Formatted Strings

---

## `console.log()`

```js
console.log("Hello, Bentley!");
```

---

## Two Ways to Build a String

```js
// concatenation
console.log("Hello, " + name + "!");

// template literal
console.log(`Hello, ${name}!`);
```

---

## Next Time

- Operators
- Functions — basic, arrow, anonymous
- Getting user input with `prompt()`

---

# Questions?

---

## What Is C10k?

Can one server handle ten thousand concurrent connections?

Named by Dan Kegel, 1999. The "C" is _concurrent_ — it's a benchmark, not a bug.

- One thread per connection, ~1MB of stack each - ~10GB before any work
- The scheduler thrashes context-switching between them
- Almost all of them are just blocked on a socket, doing nothing

**The fix:** stop mapping connections to threads. One event loop asks the OS which sockets are ready (`epoll`, `kqueue`) and handles only those. Idle connections cost a file descriptor.

---

## What Was CGI?

Common Gateway Interface. Spec, 1993, National Center for Supercomputing Applications (NCSA).

- Server gets request - spawns process (Perl, C, shell script) - process prints HTML to stdout - server ships it back
- New process per request - spawn cost every time
- No shared memory between requests - reconnect to DB each time
- Paved the way for PHP and other server-side rendering approaches

---

## Why Were Java Applets Slow?

- Each applet started its own JVM — a full runtime spin-up, not just running some code
- The whole `.class`/`.jar` had to download before anything could run — no incremental execution
- Ran in a separate plugin process, bridged into the page — constant overhead crossing that boundary

---

## What Were the Security Risks?

- The plugin ran with access to the machine, not just the sandboxed page — a much bigger attack surface
- Years of CVEs — remote code execution, sandbox escapes
- Browsers started blocking Java by default in the 2010s; Chrome dropped plugin support entirely in 2015

---

## What Were the Browser Wars?

- Netscape vs. Internet Explorer, mid-to-late 1990s — each pushed incompatible extensions to win developers
- Microsoft shipped its own version of Java in IE that broke compatibility with Sun's
- Sun sued Microsoft over it, 1997 — dragged on for years with no fix
- Result: no single Java applet worked reliably across every browser

---

## What Is the DOM?

The page, as objects your code can touch.

- Browser parses HTML - tree of nodes
- Every tag is an object with properties
- Change the object - the page changes

---

## What Is ECMAScript?

- Netscape handed JS to Ecma International, 1996, to standardize it
- "JavaScript" was Sun's trademark, so the spec was renamed ECMAScript
- Still, generally, we just say JavaScript

---

## Static vs Dynamically Typed

- **Statically typed** (Java, C, TypeScript) - types fixed and checked before the program runs
- **Dynamically typed** (JavaScript, Python) - types checked at runtime; a variable can hold any type
- **Gradually typed** (TypeScript, Python w/ type hints) - optional static checks layered on top, erased at runtime

---

## Why Semicolons If Not Required?

JS has **ASI** (Automatic Semicolon Insertion) — engine guesses line ends for you. If the guess is wrong, the code breaks. Make your code explicit, and you can avoid a ton of pain.

---

## `let` vs `var`?

```js
if (true) {
  var a = 1;
  let b = 2;
}
console.log(a); // 1 - var leaks out of the block
console.log(b); // ReferenceError - let scoped to the block
```

- `var` — function-scoped, hoisted + initialized as `undefined`
- `let` — block-scoped, hoisted but not initialized (**temporal dead zone** until declaration line)
- `var` redeclare same name no error; `let` redeclare same scope → error
- Modern default: `let` (and `const`) — `var` mostly legacy code now

---

## Why `===` Instead of `==`?

`==` coerces types before comparing. `===` checks type + value, no coercion.

<!-- prettier-ignore -->
```js
0 == "0";  // true  - "0" coerced to number
0 === "0"; // false - different types, no coercion
```

- `==` rules for coercion are long, surprising, easy to get wrong
- `===` predictable — same type required, matches what you'd expect
- Default to `===`; use `==` only when you deliberately want coercion

---

## Why Is `typeof null` `"object"`?

- Bug from 1995, kept forever.
- Early JS used type tags for values; object's tag was `0`
- `null` was the NULL pointer (`0x00`) — same tag as object, by accident
- Fixing it would break too much existing code, so it's frozen into the spec

```js
typeof null; // "object"
value === null; // correct way to check for null
```

---

## Why Is `typeof [1, 2, 3]` `"object"`?

- Array is an object with numeric keys (`"0"`, `"1"`, ...) plus a `length` property

```js
typeof [1, 2, 3]; // "object"
Array.isArray([1, 2, 3]); // true — correct way to check for array
```
