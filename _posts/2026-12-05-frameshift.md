---
layout: post
title: "Frameshift"
description: "The PS3 hypervisor has a built-in profiler. You tell it where to write its results, and after the first page it stops checking whether that memory is still yours."
date: 2026-12-05
image: /assets/img/og_frameshift.png
---

If you own a PS3 and you have ever installed HEN on it, you have already done the hard part of hacking the console. You can run unsigned code, patch the kernel, install whatever software you like.

However, the hypervisor is still closed to you.

lv1 sits under the kernel and owns the memory map, the storage permissions, the key ladder, and the isolated SPU hardware holding the console's root secrets. The kernel asks lv1 for things and never reaches inside. For twenty years the only routes in have run through a soldering iron.

This one runs through a hypercall and four bytes.

lv1 has a built-in profiler. You tell it where to write its results, and after the first page it stops checking whether that memory still belongs to you.

Why does the hypervisor expose a profiler to anyone who asks? How do you get from "writes somewhere it shouldn't" to "writes four bytes I choose, at an address I choose"? And why does it fail a third of the time?

[GitHub](https://github.com/sagemono/Frameshift)
[Disclosure](https://www.psdevwiki.com/ps3/Vulnerabilities#LV1_PPE_periodic_tracer_writes_across_page_boundaries)

## The machine underneath

The PS3 runs three privilege levels: user code at the top, the GameOS kernel in the middle, and the hypervisor underneath both. Sony calls the kernel lv2 and the hypervisor lv1, and this post uses those names. lv1 boots first, keeps running for as long as the console is on, and treats lv2 as a guest it does not trust.

### Hypercalls

In the traditional sense of a hypervisor, lv2 (the guest) does not touch hardware directly. Every privileged thing it does, mapping memory, reading the drive, talking to the RSX, starting an SPU, is a request it passes down. It loads a call number and arguments into registers, executes `sc 1`, and the CPU traps into lv1, which does the work and returns a result code.

lv1's call table has 256 slots, and most of them point at one shared stub that returns "not implemented". The numbers that do something come to 151 on a retail console, once lv1 has taken 19 of them back at boot. A retail lv2 issues 96. That leaves about 55 calls that lv1 will answer and that nothing on the console ever makes, getting proportionally less exercise than the handful that run every second of every boot.

It is also the whole software attack surface. There is no file format lv1 parses for you, no shared structure to race it on, and no way to jump into it. There is a call number, some arguments, and whatever lv1 decides to do with them.

### Two kinds of address

lv1 and lv2 do not use the same addresses for the same memory.

lv2 asks for memory and gets back what Sony's code calls an LPAR (logical partition) address, a position inside the partition lv1 has handed it. lv1 does its own work in real addresses, which are positions in the physical RAM of the machine. Translating one to the other is lv1's job, and it keeps the mapping to itself. A guest holding an LPAR address knows where something sits in its own partition and nothing about where it sits in the machine.

The distinction matters twice later. It is why a measurement that looked perfectly consistent turned out to be answering a different question than the one being asked, and it is what makes the bug reach memory lv2 was never given.

### Who owns which page

lv1 tracks memory at page granularity, and for every page it knows which partition it belongs to. The hardware page table, the HTAB, is what the CPU actually walks, and lv1 owns it: a guest can ask for an entry to be inserted or removed through a hypercall, and lv1 checks the request against what that partition owns before it touches anything.

That check is the reason a profiler that writes to an address you chose is supposed to be harmless. You name a buffer, lv1 confirms the pages are yours, and from then on every write goes somewhere you already had. "Whether that memory is still yours" is a real question with a real answer that lv1 is capable of looking up, which is what makes it interesting that it stops asking.

### What lv1 is guarding

Three things, roughly, and they are why the hypervisor is the last wall rather than one more fence.

It owns the memory map, so lv2 cannot see or touch another partition or lv1 itself. It owns storage permissions, so the flash regions holding the boot chain are not writable by the kernel no matter what the kernel wants. And it gates the key ladder and the isolated SPUs, the hardware that holds the console's per-unit root secrets and will only decrypt things on behalf of code that has already satisfied it.

Getting code running in lv1 puts you on the far side of the first two and at the door of the third.

<figure>
  <img src="{{ '/assets/img/frameshift_layers.svg' | relative_url }}" alt="Three stacked bands. The top band is lv2, holding the whole device stack: network, USB, HID, audio, file system, storage, ATA/ATAPI, ethernet, RSX and AV. The bottom band is the silicon. Between them lv1 holds only three things: the south bridge driver, the low level RSX driver, and syscon.">
  <figcaption>What is left for lv1 to hold is small, and none of it is reachable. Everything in the top band is already yours on HEN. lv1 keeps the three drivers that sit directly on the hardware the keys live behind.</figcaption>
</figure>

## The wall

HEN and CFW both live in the middle ring. A CFW console does run a patched lv1, but the patch arrives as a firmware update: the hypervisor is edited inside a PUP, and installing that PUP writes the patched copy to flash. Getting a console to accept it needs a route in first, so CFW is the result of getting into lv1 rather than a way of doing it.

Three answers come up when people ask how to get in, and only two of them are routes:

| route | what it needs | where it stops |
|---|---|---|
| [BadHTAB](https://github.com/aomsin2526/BadHTAB) | a Pi Pico soldered to the RAM resistors | 5 to 10% success, obsolete |
| [BadWDSD](https://github.com/aomsin2526/BadWDSD) | an RP2040 soldered to four more pads | about 100%, and it installs qCFW, but you are soldering |
| the hcall 114 window | lv1 already patched | something lv1 access gives you, not a way to get it |

## The bug I was not looking for

I was investigating five other potential bugs. A deep dive of the lv1 [decompilation](https://github.com/sagemono/lv0pen) I was working on: a page index overflow in the RSX IOMMU path, a storage permission bypass, a UAF on an SPE outlet, a length underflow in the wireless firmware path, and a DMA write in the network stack. I was hopeful the network bug would work, imagine pwning your system with a single UDP packet.

I disproved the network one sadly. I tried driving the IOMMU one all the way to its dereference and could not confuse it into writing anything useful. I never got to the other three.

Five leads, one disproof and one dead end. What they left behind instead was a hypervisor I could read: an allocator whose behaviour I could look up rather than infer from the outside, one probe at a time.

With the leads spent, the thing to do was work the surface you can actually reach, since a compromised userspace is easy to get and the hypercall paths are what a compromised kernel can talk to. Reading all 256 registered handlers was sort of intimidating, and that is where the tracer turned up: not on anybody's list, in code that had nothing to do with the five bugs I started with.

## The profiler

PS3 developers "got" a performance profiler, and the hypervisor implements it. You start it with hypercall 241, an undocumented function:

```
lv1_start_ppe_periodic_tracer(thread, buffer, size, flags, tag)
```

Sony did document a profiler, and it is not this one. Developers got `libperf`, a library over the Cell performance monitor hardware that hands lv1's error codes straight back to the caller. The periodic tracer is a separate facility with its own three hypercalls, and I have not found it named in any SDK document I have. It is likely left over from lv1 in the early days.

lv1 builds one tracer for the whole machine at boot, on the boot thread, and runs a timer against it from then on. Every period that timer marks each hardware thread that has a buffer waiting, interrupting the other threads to do it, and each marked thread writes one record describing where it was when the timer caught it. Starting the tracer does not start any of that; it points machinery that is already running at your memory.

The period defaults to the timebase clock over 1000, about a thousand samples a second, and lv1 refuses to go below the clock over 500,000. Where your buffer sits, how big the ring is, and a 32-bit `tag` stamped into every record are all yours.

Your buffer address is an LPAR address, so lv1 translates it to a real address before writing there. It does that once, when the tracer starts. After that it keeps a raw pointer and advances it. This is the advance, disassembled out of the shipped 4.93 hypervisor. `r30` is the buffer object and `r31` points at the settings inside it:

{% disasm select=2f6df0 caption="The advance, disassembled out of the shipped 4.93 hypervisor. The highlighted line is the whole bug." %}
2f6dd4  ld      r9,136(r30)   ; the record count
2f6dd8  ld      r11,144(r30)  ; the record size
2f6ddc  addi    r9,r9,1       ; one more record
2f6de0  ld      r0,128(r30)   ; the offset into the page
2f6de4  std     r9,136(r30)   ; the new count, stored
2f6de8  add     r0,r0,r11     ; the offset, plus one record
2f6dec  mulld   r9,r9,r11     ; count times record size
2f6df0  std     r0,128(r30)   ; stored, with nothing tested

2f6df4  ld      r11,24(r31)   ; the ring size
2f6df8  divdu   r0,r9,r11
2f6dfc  mulld   r0,r0,r11
2f6e00  subf.   r7,r0,r9      ; records written times record size, mod the ring
2f6e04  beq-    0x2f6ec4      ; zero: back to the start, look the address up

2f6e08  ld      r9,168(r30)   ; where the buffer begins
2f6e0c  ld      r11,176(r30)  ; the page size
2f6e10  add     r7,r7,r9
2f6e14  divdu   r0,r7,r11
2f6e18  mulld   r0,r0,r11
2f6e1c  subf.   r6,r0,r7      ; the running position, mod the page
2f6e20  beq-    0x2f6e6c      ; zero: look the address up
                              ; otherwise, nothing
{% enddisasm %}

The offset advances at `2f6df0` with nothing tested in front of it. The real page address lives in a different field, and lv1 only rewrites it behind one of those two branches. A record size that divides the page evenly makes the second branch fire at every page, and nothing goes wrong. A size that does not divide the page steps over the boundary without ever landing on it, and lv1 carries on writing through a pointer that stopped being valid several records ago.

How far it carries on depends on arithmetic you control, because `flags` chooses the record size:

| record size | re-translates after | total reach |
|---|---|---|
| 28 bytes | 1024 records | 28,672 bytes, seven pages |
| 40 bytes | 512 records | 20,480 bytes, five pages |
| 44 bytes | 1024 records | 45,056 bytes, eleven pages |

28 is the one the working version uses, and the reason is an alignment problem that needs the target before it makes any sense.

lv1 checks ownership nowhere on that walk. A record beginning near the end of your page finishes inside the page above it, which belongs to someone else.

<figure>
  <img src="{{ '/assets/img/frameshift_straddle.svg' | relative_url }}" alt="A row of 40-byte trace records tiling memory. A page boundary falls inside one record rather than between two, so that record's head is written in the caller's own page and its tail in the page above it">
  <figcaption>A 40-byte stride does not divide a 4096-byte page, so sooner or later the boundary falls inside a record instead of between two. lv1 re-reads the address only when <code>(m_start + count * rs % ring) % page == 0</code>. With <code>rs = 40</code> and <code>page = 4096</code> that is first true at record 512, five pages away.</figcaption>
</figure>

The name comes from biology. A frameshift mutation is an insertion whose length is not a multiple of three, so the reading frame slips and the codons after it decode to nonsense. The stride here does not divide the page, the write slips out of its frame, and the frame is a page frame.

That is the theory. Here is what the console did, in two runs, because the first one proved less than I wanted it to.

I asked lv1 for a segment, started a tracer near the top of one of its pages with a marker value I would recognise, and dumped the memory after it. The marker was there. Not once, and not scattered: on a grid, every 40 bytes, running out of the page the tracer was pointed at and into the next one. That run was built to be safe, though. The ring was sized so the walk ended inside a second page that was also mine, so what it demonstrated was that the walk crosses a page boundary without re-translating, not that it leaves memory you own.

Leaving memory you own needed a different setup, and it came later. The aim picks as its buffer the highest block I am holding below wherever I am trying to write, which makes every page between the two provably not mine, because a nearer one would have been chosen instead. The records land there anyway.

A stride of exactly 40 bytes rules out most innocent explanations. Memory does not accidentally fill with your constant at your record spacing, starting where your buffer ends.

### So why did this take so long to notice?

My own scanner told me the stride was broken, and I believed it for longer than I should have.

My marker was `0x1337BEEF_CAFEBABE` and my tag was `0xCAFEBABE`. Every record therefore contained the tag at one offset and the low half of the marker, which is the same four bytes, at another. A 32-bit scan found both and reported two hits per record, four bytes apart, which looks exactly like a grid that does not line up.

The grid was perfect. My search pattern was a substring of my other search pattern. Do not pick a marker that ends in the value you are also searching for. (lol)

## Four bytes

A record is 40 bytes and almost none of it is yours. I measured the layout by planting a known value and dumping where it landed, which I recommend over trusting the field names:

| offset | field | comes from | yours? |
|---|---|---|---|
| +0 | tag | your hypercall argument | yes, 32 bits |
| +4 | timebase | the CPU clock at sample time | no |
| +8 | kind | the address that was interrupted | sort of, if you control where you spin |
| +16 to +28 | four register words | a fixed register save block | no |
| +32 | status | the link register | it arrives, then lv1 overwrites it |

Two of those rows are optional, which matters later: the sixteen bytes of register words are one flag, the status qword is another, and a third flag asks for performance counters, which append after whatever else you took.

I got this table wrong the first time. An earlier version of my notes had the four words at +16 coming from my live registers, which would have been four times the primitive :(. lv1 reads them out of a fixed save block, so they come back as the same constant every run.

The counters are the field group the working version does use. On retail they are RSX counters rather than CPU ones, and the kernel cannot program them: the hypercall that would do it rejects both paths as out of range, and the performance monitor hypercalls are unregistered at boot because the facility is switched off for guests. So they are constants too. That turns out to be useful rather than disappointing, for a reason that needs the heap first.

The status field is the interesting loss. A planted link register does arrive at the target. lv1 then overwrites it with 1, 2 or 3 depending on the thread and the MSR state, and nothing inside the exploit can tell you which one you got.

That leaves `tag`: four bytes, at an address of my choosing.

## Finding something worth hitting

I first started by looking at how lv1 talks to the guest before digging deep into certain subsystems highlighted in the audit, on the theory that the places it accepts guest data are the places it keeps guest data.

The obvious thing to want is a function pointer in lv1's own code, and it is impossible here. The write only reaches upward, into the page above mine, and lv1's own image sits below anything a guest gets handed. I checked this three ways before believing it, which in hindsight was two ways too many, I was pretty desperate to find anything.

So the target has to be something lv1 allocates above me, on demand, while I watch. That means its object heap.

The decompilation is what made this tractable, and it has nothing to do with the bug. I could read the allocator instead of inferring it from outside, one probe at a time:

- Asking lv1 for memory allocates four separate objects behind the scenes, in a fixed order, plus the pages themselves.
- When the heap runs out of room it grows by exactly one 16 KB block.
- Those blocks come off a last-in-first-out free list, so lv1 hands out the block it most recently took back.

Before any of that was true, my notes said something close to the opposite.

I had written down that lv1's page pool only ever handed out fresh memory going upward and never reused anything it took back. That would make grooming almost pointless, because nothing you free ever comes back to you. So, it was worth going over the code in more depth than lazily skimming over it for this reason.

It reuses immediately. lv1 calls the thing a `buddy_allocator`, and freeing a block puts it straight back at the front of the list it will be handed out from next, which is what makes the grooming below possible at all.

I believed the wrong thing because my probes agreed with it. I asked lv1 for memory repeatedly and wrote down the addresses, and they climbed steadily, run after run, exactly as a pool that never reuses anything would make them climb. The allocation call hands back an LPAR address. The allocator does its work in real addresses. I was watching one number and reasoning about the other, and because the two are related they produced a tidy, consistent, meaningless pattern.

A probe that answers consistently is not the same as a probe that answers your question.

## Arranging the heap

This is heap grooming or heap feng shui: arranging an allocator's state before triggering a bug, so the thing you corrupt is the thing you wanted.

lv1's heap works the way most allocators do. It owns regions of memory and cuts small objects out of them. When the current region has no room left for the next object, it takes another one from the page pool. Those regions are always 16 KB. Everything below is about which 16 KB block becomes the next one.

**Anchors.** Twelve 16 KB blocks, asked for at the start and held for the whole run, which every address in the groom is measured against. Freeing one puts a free-list node inside it, and a trace record landing on that node takes the console down, so I hold all twelve.

**The target block.** The tracer gets planted in the top anchor, and the target is the block 16 KB above it, because that is the next block lv1's heap takes when it grows. Aiming there is also what keeps the run survivable: the thing I am about to smash is a region lv1 has just carved for itself, and nothing of mine is sitting on a free list where a record could land on it.

**Draws.** A draw is the event everything else is waiting for: lv1's heap runs out of room in the region it is cutting from, and takes a fresh one. Causing a draw means burning that room down first.

The cheap way to burn it is a zero-byte allocation, which lv1 happily accepts. It builds all four internal objects and takes no pages, because you asked for no memory. Before that, every unit of pressure cost a page, and the page budget was the cap on the whole technique. I still do not know why asking a hypervisor for zero bytes is allowed to do that much work.

<figure>
  <img src="{{ '/assets/img/frameshift_groom.svg' | relative_url }}" alt="Two sixteen kilobyte blocks side by side, lower address on the left. The left block is the highest one the attacker holds and it holds the tracer's buffer. The right block is the one lv1's heap takes when it next grows. A dashed line shows the record walk crossing the boundary between them and ending twenty bytes into the right block.">
  <figcaption>The arrangement everything above exists to produce. The write only reaches upward, so the buffer goes in the highest block I hold and the target is whatever lv1 puts directly above it. Twenty bytes into a fresh region is the low half of the first object's vtable pointer, which is what the tag is aimed at.</figcaption>
</figure>

That is the version that ships, and it is not the version the arithmetic below was built for. The older one's numbers are where the shape of the problem shows, so they are the ones below.

The earlier groom freed every other anchor, so every block I held had a hole directly above it, and then raced to cause a draw before ordinary allocations ate the holes. The count of allocations before they were gone was the window, and three numbers out of the source bounded it:

```
heap used per allocation                about 416 bytes
allocations one 16 KB block survives    about 39
allocations before my holes are eaten   about 24

P(win) = P(it grows in time) x P(the right object triggers the growth)
       = 24/39 x about 0.7
       = about 0.43
```


<figure>
  <img src="{{ '/assets/img/frameshift_window.svg' | relative_url }}" alt="A bar showing the room left in lv1's current 16 KB region, from zero to the thirty-nine allocations a fresh one holds. The first twenty-four are the winning range, where the heap draws a fresh region while the attacker's freed blocks are still available.">
  <figcaption>The race the earlier groom was running. The heap only takes a fresh 16 KB region when the current one runs out, so a region that was nearly full when I arrived drew while my holes were still open, and a nearly empty one did not. 24 in 39 is where the 43% came from.</figcaption>
</figure>

Hardware said 40% on that build, which is about as close as that model could reach.

The second term wants explaining, because 0.7 looks invented next to the one-in-four you would guess from four objects. They do not have an equal chance of being the one that triggers the growth. lv1 serves a request out of the room left in the current region only when that room is at least the request plus 32 bytes, so the largest of the four falls off the end first: a 200-byte memory region needs 232 bytes free where an 80-byte page store needs 112. The big one is usually what forces the draw, and the big one is the one I want. That is the single piece of this that arranged itself without being asked.

Then size-0 draws arrived and the holes stopped being needed. A size-0 draw takes no pages, so it eats no holes, which took the first term to about one and left the race with nothing to race against. The window came out, the holes came out, and what is left is the second term.

The part of this I can check does the same thing every time: the tracer writes exactly as many records as the ring has room for, not one more and not one fewer, on every cycle of every attempt I logged.

Two things I used to keep in that list do not belong there. Blocks landing adjacent on every boot was measured in LPAR addresses, which say nothing about the real adjacency this depends on. And nothing else ever allocating inside my own blocks was only true of my allocations, not of lv1's. The wrong triggers are concurrent allocations by other threads, and their rate moves with whatever else the console is doing.

## Aiming

The groom puts a fresh lv1 region directly above my own block, so the word I want is at a known distance: 0x14 bytes past the end of my 16 KB. Landing four bytes exactly there is arithmetic.

I aimed at the wrong field first, and the way that failed is the reason the working version looks like it does.

A record's last eight bytes are the status field and they arrive from the link register, which I can set. Eight bytes beats four, so that is where I aimed. With 40-byte records the chosen qword sits at `m_start + 40k + 32`, and hitting a particular address means solving for the starting offset. Two conditions hold at once:

- `off` has to put the record grid in the right place, which pins it to one value modulo the record size
- `off` has to be a multiple of 128, because lv1 rejects any buffer that is not aligned to a cache line

Both can only hold where the offset is a multiple of the greatest common divisor of the two, and `gcd(128, 40)` is 8. So that version reached 8-aligned addresses and nothing else.

Then the status field came back as 1, 2 or 3, and the aim went with it. What is left is the tag: four bytes, at the front of the record.

Moving to the tag changes the arithmetic, because the record size is not a constant. It is sixteen bytes of tag, timebase and kind, plus sixteen more if you ask for the register words, plus four per counter, plus eight for the status qword. Drop the status and the whole register block and ask for three counters instead, and a record is 28 bytes. And `gcd(128, 28)` is 4.

That buys the target. 0x14 is four past a multiple of eight, so the 40-byte configuration could not have reached the vtable pointer at all, whatever field I aimed with. Giving up a field I could not use bought the alignment that makes the target legal.

Solving for the offset is a loop that counts down rather than up:

```c
for (s64 m = (s64)((ANCH_SIZE - 128) / 128); m >= 0; m--) {
    u64 off = (u64)m * 128;
    if (off > AIM_DELTA || ((AIM_DELTA - off) % REC_SIZE) != 0) continue;
    u64 k = (AIM_DELTA - off) / REC_SIZE;
    if ((k + 1) * REC_SIZE > ANCH_SIZE) continue;
```

Counting down finds the largest starting offset rather than the smallest, so the walk begins as late as possible inside my own block and crosses as little of the hypervisor as possible before arriving. For a 16 KB block it settles on an offset of 15,872 bytes and record 19. Records 0 to 17 land in memory I own, record 18 straddles the boundary, and record 19 lands on the target.

Then the ring size. lv1 takes a flag that stops the tracer when the ring is full, and it tests that before writing rather than after. Size the ring to exactly `k+1` records and the target is the last one that fits: lv1 writes it, finds the ring full, and refuses to write again. Twenty records, 560 bytes, nothing after the target. That turns a spray into a single write.

Get the buffer alignment wrong and lv1 rejects the call with `LV1_STATUS(2, -23)`, which decodes as `TRACE_UNALIGNED` against argument 2. Argument 2 is the ring size. The value lv1 is actually unhappy about is argument 1, the buffer address. I went at the size first, because that is what the error names. Thanks for that.

One thing I cannot size away. The tag is the first four bytes of a 28-byte record, so the write runs from the target forward across the 24 bytes after it, and the record before it ends exactly where the target begins, so that one reaches backward into the same block. I am not placing four bytes. I am dragging two records across the thing I am aiming at and keeping the four I need out of the middle. What the other bytes land on decides whether this works.

## Why it fails a third of the time

Code execution needs lv1 to make a virtual function call on the object I corrupted. Exactly one object type does that.

The one that works is a memory region. Releasing one runs this:

```cpp
if (accessible(t_partition) || ...) return destroy(held);
```

`accessible()` is pure virtual, so that line calls through the object's vtable pointer, which is the word I overwrote, and nothing is checked in front of it.

Every other candidate has only a virtual destructor, and the sole path to it runs through a release function that starts by checking a reference count:

```cpp
u32 old = atomic_add(&m_count, -4);
if ((old & ~3) != 4) return;
```

That count lives eight bytes into the object. My record has the tag I control at the front and the CPU clock four bytes behind it, and the vtable pointer I am aiming at is eight bytes wide. Aiming the tag at the low half of that pointer puts the clock on the reference count four bytes later and fills it with garbage, which destroys the check the call depends on.

This is also where the record before the target gets paid for. It ends exactly where the target begins, so its last four bytes land on the first four bytes of the same pointer, which is the half I am not aiming at. Those four bytes are the highest-numbered counter I asked for, and that is why asking for counters at all turns out to matter. A sweep over which ones to request settled it: at the top of the mask they read zero on every sample, so the high half of the pointer I am assembling comes out zero and the tag is the entire address. Pick the wrong ones and the top counter comes back as `0x00010000`, the high half is nonsense, and lv1 dispatches through a pointer into nowhere. So the field that saves the pointer is the one I had written off as useless twice while reading the record layout.

<figure>
  <img src="{{ '/assets/img/frameshift_record.svg' | relative_url }}" alt="A 28-byte trace record drawn underneath the object header it is written over, aligned byte for byte. The record's tag covers the low half of the object's vtable pointer. The timebase four bytes later covers the object's reference count.">
  <figcaption>The tag is the record's first four bytes, so the aim lands on <code>vtable + 4</code>. The timebase follows it, on the reference count, and no combination of record fields moves the two apart.</figcaption>
</figure>

| object type | still makes the call afterwards? |
|---|---|
| a memory region | yes, nothing in front of it |
| the page store | no, the smashed count stops it |
| a tracer buffer | no, same |
| a callback node | no, same |
| the page array | it has no vtable at all |

I cannot aim around this. The tag sits at record offset 0 and the clock at offset 4, adjacent, for every combination of fields I can request. No configuration overwrites one without the other.

It also explains something I could not account for at the time. A missed run rarely crashed the console at the moment of the write. It crashed later, or never. Same mechanism, read backwards: the check stopping the exploit from working also stops lv1 noticing the corruption.

Which object ends up in that slot is decided before my code runs. lv1 carves the first object out of a fresh region according to whichever request arrives first, and that depends on the state its size caches were left in by everything the console did earlier in the boot. I cannot see that state and I have no call that reports it.

So the rate is mostly a property of the allocator's history, sampled once per attempt, rather than of anything in my code. Grooming did move it once: a 48-draw warmup against no warmup came out 30% against 9% on the same build in the same batch, which is why the release ships the warmup. After that it settled at two thirds per launch and nothing I tried moved it further, and the next section is that list.

## The payload

The vtable I point lv1 at is one I build myself, written into kernel memory with ordinary stores long before any of this starts. What the tag carries is not the vtable, it is the low half of the pointer to it, and the high half is the zero that the previous record delivered. A kernel page's real address is workable from the outside because lv2's image sits at a fixed real address on a given firmware, so the base plus the page offset is the number the tag needs.

The first thing my code does is repair the object it was dispatched from. It is running inside a virtual call made through a pointer I corrupted, on an object lv1 is in the middle of releasing, and its opening move is to put that object back the way it was so the release can finish normally. The hypervisor carries on and never learns anything happened.

Installing peek and poke needs one write rather than a table edit, because lv1's plumbing already routes two unused hypercall numbers to stub bodies that return "not implemented":

```
slot 182  ->  generic dispatcher  ->  stub body at 0x309E48
slot 183  ->  generic dispatcher  ->  stub body at 0x309E5C
```

Overwrite those two stubs and the hypercalls work. [Sony wired the routing for me](https://www.youtube.com/watch?v=CXFdxGz7tk0).

### So why does everyone use different hypercall numbers for this?

Ask around for the lv1 peek and poke hypercall numbers and you get two answers. BadHTAB, BadWDSD and PS3HEN use 34 through 38. CFW and cobra use 182 and 183. Both sets are lv1 hypercalls, and neither group is wrong.

lv1 has two dispatch layers with two calling conventions, and the stock stubs demonstrate it by failing in each layer's own style. Call 34 and you get -20 back in `r3`, from the shared unimplemented stub the primary table points its unused numbers at. Call 182 and you get -20 at `r3+0xC0`, because 182 is routed to a second-level dispatcher, and that layer hands its handlers a context struct and expects the result written into a field of it rather than into a register. Which layer a number lands on is a property of the number, not of how large it is.

So the numbers differ because the layers differ, and a tool built for one convention reads garbage from the other. Install both. Each is a few instructions, and homebrew then [works whichever convention it was written against](https://youtu.be/5PmHRSeA2c8&t=517).

Worth saying that most homebrew does not call either one directly. It calls syscalls, 6 and 7 for lv2 peek and poke and 8 and 9 for lv1, and those are a third layer that CFW and HEN install themselves. 8 and 9 are only as good as whatever is behind them, which on a plain HEN console is nothing.

## The numbers

Before any of these figures were worth quoting I had to fix how they were collected, which is the more useful half of this section.

Every launch used to write its log to the same two filenames, so launch twelve overwrote launch eleven's evidence. A launch that hangs the console writes nothing at all, so a whole batch came down to what I remembered about the ones that did not come back. I was producing percentages out of recall. Oops.

The fix is small. At startup, before the exploit touches anything, read a counter file, add one, write it back, and name this launch's logs after the number you just took, so a launch claims its number before it can die.

A gap in the numbering stopped being a lost run and became a run that died between claiming a number and writing a result, which is exactly the outcome that was invisible before. Every batch measured after that counts its deaths, because the counter survives them.

The table below is not one of those batches. The released package writes nothing to disk and prints nothing: the outcome comes out of the system buzzer, a jingle for a win and silence for anything else. So these are operator-reported runs of the shipped build, which is why there is no death rate in them.

| what | figure | sample |
|---|---|---|
| wins per launch | 66% | 59 launches |
| sessions that won on the first launch | 72.5% | 40 sessions |
| sessions that won by the third | 92.5% | 40 sessions |
| sessions that won at all | 97.5% | 40 sessions |
| wins that hand the console back cleanly | 74% | 39 wins |
| sessions that ended with the console frozen | 27.5% | 40 sessions |

Every figure above is a count of hardware runs on retail HEN at 4.93. A launch is one run of the package; a session is however many launches it took before one won, with a power cycle between each. The 59 launches are the ones whose attempt counts the operator recorded, all of which eventually won, so 66% is measured on a sample that stops at the first win. The estimator for that design gives 65.5%, so the conditioning costs well under a point, but it is there. Earlier numbers in this project came from single ten-launch runs and did not survive a larger sample, so they are not here, and figures from other packages are not pooled with these.

A launch ends one of three ways. It wins, and lv1 peek and poke are live until you reboot. It misses harmlessly, and you try again. Or it takes the console down, which means a hang you power out of. The hang is lv1 spinning in its own allocation-failure loop, which is also what a YLOD is on this machine: the console is not damaged, it is stuck, and the power button is the way out.

<figure>
  <img src="{{ '/assets/img/frameshift_outcomes.svg' | relative_url }}" alt="A bar chart of how many sessions were won on each launch, out of thirty-nine: twenty-nine on the first launch, four on the second, four on the third, none on the fourth and two on the fifth.">
  <figcaption>Three launches is the practical answer. Twenty-nine of forty sessions were done on the first and thirty-seven had won by the third. The tail is real though: two sessions needed five.</figcaption>
</figure>

I spent a long time looking for the cause of the third outcome and did not find one. What I did find is that it is not what I assumed. I had the reserve being drained by misses specifically; it is drained by the total number of draws a launch makes, win or miss, and raising the size-0 count to 100 made lv1's fatal path stop firing altogether, which the release ships. Stripping the reserve deliberately did not kill a single console in twenty runs. And when I split the deaths by where in the run they happened, they came out flat across every interval, five and seven and six, which is what no single dominant mechanism looks like.

One piece of it is real: lv1's out-of-memory path donates a region and returns success, so a run carries on looking healthy while draining the reserve it just spent.

What I cannot do is clean up after a miss. Repairing the heap state a miss leaves behind needs a write into hypervisor memory, and a write into hypervisor memory is the thing a win gives you. The only tool that could fix a failure is the one you get by not failing.

There is no version of this where a miss is free.

## The ideas that did not survive

This is the section I most want to read in someone else's writeup and most rarely find. Three groups of work that was done properly and came to nothing, so nobody has to spend the time again.

<details markdown="1">
<summary>Four heap repairs that all worked and all made things worse</summary>

A miss leaves lv1's free lists in a state I would rather it did not, so I wrote code to put them back. Four versions of it, each more careful than the last.

All four worked. I verified the free lists closed properly at every block size from 16 KB up to 128 KB, which is the check I would have asked for if someone else had written it.

All four made the exploit worse. Repairing costs win rate, 62% against 35%, which is a large enough gap that it is not noise.

What settled it is the arithmetic. What matters is launches spent per clean success, so you multiply the chance of winning by the chance of the win handing the console back usable. Without repairs that is 62% of 71%. With them it is 35% of 86%. The repair buys you a cleaner win and charges more launches for it than it saves, so the working version was the wrong trade.

Two of the four wrote into the allocator's own bookkeeping, and six runs in a row put the bench console into a YLOD with nothing logged on the way out. Both were reverted.

</details>

<details markdown="1">
<summary>Making it deterministic, which worked and still did not help</summary>

The coin flip is which object lands in the slot, so the obvious goal is to stop it being a coin flip.

Deterministic placement is possible and I have it on hardware, on a DEX console in debug mode: force lv1 to reclaim at a moment I choose, and the block comes back where I want it, every time, with a real win to show for it. It is 100% there and it is not 100% on retail, or on the same DEX box running the XMB, which is a hint about where the variation actually lives.

It does not help anyway, because something else arrives first. Each allocation builds four objects, and one of the companions reaches the slot ahead of the one I need. Placement is solved and occupancy is not.

So I went after occupancy. lv1's allocator keeps small per-size caches, and the idea was to pin the relevant size class full, on the theory that a stocked cache would serve my object from the right place.

It does the opposite, and the arithmetic says so before any console is involved. Each allocation takes from that class four times while the matching free puts back about 1.75 times, so pinning the cache feeds a drain. Running it does not prevent the bad occupant, it guarantees it. The console agreed when I tried it.

</details>

<details markdown="1">
<summary>Three oracles, so nobody else spends the time</summary>

If I cannot control which object takes the slot, the next best thing is to know, before committing, whether this attempt is going to be one of the good ones. I went looking for an oracle three times.

**Timing.** There is a real signal here: allocation timings do differ with heap state. It does not discriminate the case I need, and the property I am trying to read is fixed for the whole boot, so a slow measurement tells me about a console I can no longer change.

**The tracer's own record counter.** Hypercall 242, `lv1_stop_ppe_periodic_tracer`, reports how many records were written and whether the ring wrapped, which reads like placement information until you look at what it actually is: a clock and a status flag, neither of which says anything about what lv1 allocated.

**A genuine read.** Hypercall 158, `lv1_insert_htab_entry`, reflects memory back at you through the eviction it reports. The read itself works: six out of six on fidelity. Two things stop it being an oracle for this. Those six were measured on a bench console that already had an lv1 poke available to set the read up with, and the version that arms itself using nothing but hypercalls placed nothing in eight boots. And the read needs a private address space, which lv1 will not give you without a 256 KB page table attached, which is about 64 of the roughly 86 pool pages the groom needs. The write primitive needs no address space at all. So the oracle pays a cost the exploit does not, out of the same pocket.

</details>

## How old is this

Old enough that the console it shipped on did not exist yet.

I pulled lv1 out of 63 images: every retail release from 4.30 to 4.93 and a spread back to 1.02, debug and tool firmware back to DECR 0.91, and the pre-release ebootroms that updated the evaluation boards and development consoles before any of that. 58 of them have the tracer. I found and read the advance in 57, and not one of the 57 gets it right. The earliest is a DEH-R ebootrom whose boot loader is dated 5 March 2006, eight months before the console went on sale, and it is already wrong there.

The feature itself is older than that, and it is possible to say when it landed almost to the day. lv1 carries its own names for its hypercalls. The interface is called GOPI, the dispatcher panics with `invalid GOPI number` on a number it has no handler for, and some builds ship the whole name table in the clear. Four of them do, and they are dated:

| build | date | GOPI calls | what changed |
|---|---|---|---|
| ebootrom 080.004 | 3 February 2006 | 33 | |
| a devkit ebootrom pair | 3 February 2006 | 33 | same names as 080.004 |
| SDK 0.8.0a | 10 February 2006 | 36 | the three tracer calls |
| ebootrom 081.003 | 5 March 2006 | 37 | `gopi_storage_read` |

The pair dated 3 February is a development image that shipped separately from the released 080.004, and the two have identical name tables. That is what makes the date worth trusting, rather than a file timestamp someone could have touched.

So the tracer was added in a single week in February 2006, and the three names that appear are:

```
gopi_start_ppu_periodic_tracer
gopi_stop_ppu_periodic_tracer
gopi_set_ppu_periodic_tracer_frequency
```

Those are Sony's names for the three calls, in a different order from the numbers: 240 sets the frequency, 241 starts, 242 stops. Note `ppu` where the public header writes `ppe`.

The 10 February build is the earliest image with the tracer, and it is the one image in the set I could not settle. It is stripped, its buffer object is laid out differently from every later one, and I never found the advance in it. So I cannot tell you whether the bug shipped in the same week as the feature or arrived in the month after it. What I can tell you is that across every image where I did find the advance, it has never once been correct. Whoever wrote it advanced the offset before checking it, on whichever day that was, and nobody looked again for twenty years.

Retail 4.93 still ships the `invalid GOPI number` string, so the name outlived everything else in this story. As for what it stands for, the oldest lv1 I have answers most of it. A January 2005 build, from a year before any of the above, prefixes all eighty of its hypercalls `goi_` rather than `gopi_`, and registers them through a function called `prepare_guest_os_interfaces()`. That build shipped unstripped, so those are Sony's own symbol names rather than anybody's reconstruction: a guest OS interface. The P is still a guess.

Two details matter if you want to aim this at an older console. The tracer object grew a quadword twice, so the field holding the offset sits at +0x70, +0x78 or +0x80 depending on the era, and an aim computed for one is wrong for the others. And retail and debug lv1 are often the same binary, though not always: CEX and DEX are byte-identical at 2.00, 3.00 and 4.70, while DECR 2.00 differs from both and CEX 1.02 differs from DEX 1.00. Check the pair you care about rather than assuming it.

lv1's code also stopped changing. The last time Sony changed an instruction in the hypervisor was 4.55, built on 28 January 2014, and 4.55 through 4.93 are one binary, all twenty-two of them. What differs between those releases is version strings, build stamps and the digests over them.

So from 4.55 up, reading the advance in 4.93 is reading it in all twenty-two, at the same address and the same offset in the same object. Below 4.55 the code is genuinely different and the offset moves. And nothing here says the tracer can be started on every one of the 57, or that the straddle is exploitable once it is, because that depends on what else is in lv1's heap, which depends on which lv2 is doing the asking and on the console. The defect is in the code in all 57. The exploit I measured, I measured on retail HEN at 4.93.

## What this does not get you

It is gone when you reboot. Nothing is written to storage and nothing survives a power cycle. That is deliberate, not by design, because RAM is... volatile. 

It needs kernel code execution before it can start, because hypercalls have to come from somewhere. That means HEN. On CFW there is no reason to run this at all: a CFW console is running a patched lv1 that already answers 182 and 183, so the thing this costs you a third of your launches to install is already there. This is not a way into a stock console, it is a way out of the kernel on the one setup that does not already have one.

It does not replace a modchip. BadWDSD works close to every time and installs qCFW. This works about two thirds of the time on retail and leaves nothing behind. If you want a permanently modified console, learn to solder. It's a good life skill to have.
 
It does not break the isolated SPU chain by itself (on minver consoles from 3.60-3.65 at least, stay tuned). It gets you to the door of the thing that holds the console's root secrets, and the door is still shut.

And it is a write primitive with collateral. Misses take consoles down. That belongs in the release notes as much as it belongs here, and anyone who repacks this should carry it forward.

## Running it yourself

The [release](https://github.com/sagemono/Frameshift/releases/) builds under a current GCC with no Sony SDK anywhere in the path. The installable package is 7,600 bytes (or however GitHub will count it), of which about 4,500 is format overhead that will not come out: the signed executable wrapper, the metadata file the XMB reads, and the package container itself. I thought I would add a little demoscene charm to it by shrinking it as much as possible. I have been attemping to write some interesting [demos](https://www.youtube.com/watch?v=LrxaBPNnG2Q) for the PS3 so the two cross paths here. Modern software optimization is no longer a concept so it would be a good practice to bring to the table, especially with a novel release like this.

Run it on a console with HEN installed. It reports through the syscon buzzer, because the build has no console and writes no files: a jingle means lv1 peek and poke are installed, silence means try again, and a console that stops responding means power it off and try again.

## Stay tuned

For more 1337 hax.

## Tunes

- [Renard - Sweet Moonlight](https://www.youtube.com/watch?v=Niw5kBT3rAU)
- [Venetian Snares - Vache](https://www.youtube.com/watch?v=lmxHCYbjnUo)
- [Renard - Go to the Party](https://www.youtube.com/watch?v=XWv9CqOLaA0)
- [Aphex Twin - Mt Saint Michel + Saint Michaels Mount](https://www.youtube.com/watch?v=6kN4zRfnHm8)
- [Ruby My Dear - Windowz8](https://www.youtube.com/watch?v=Pz7qeRTxeNg)
- [AFX - Boxenergy4remix1](https://www.youtube.com/watch?v=Tgj-LRaJRBI)
- [steinvord - Iyff Acid](https://www.youtube.com/watch?v=7TVbVAZjBSo)
- [Jackal Queenston - The Zone](https://www.youtube.com/watch?v=VuC4X6ncBR8)

I would link more, but I am not trying to make this a playlist :^) 