<div align="center">

# RAM UFS Tweak

**Kernel-Level Storage I/O, Memory & ART Runtime Optimization**

<p>
  <img src="https://img.shields.io/badge/Android-12%2B-3DDC84?style=for-the-badge&logo=android&logoColor=white" alt="Android 12+" />
  <img src="https://img.shields.io/badge/Kernel-4.14%2B-FCC624?style=for-the-badge&logo=linux&logoColor=black" alt="Kernel 4.14+" />
  <img src="https://img.shields.io/badge/Magisk-26%2B-00AF9C?style=for-the-badge&logo=magisk&logoColor=white" alt="Magisk 26+" />
  <img src="https://img.shields.io/badge/ZRAM-Recommended-4B8BBE?style=for-the-badge" alt="ZRAM Recommended" />
</p>

<p>
  <a href="https://github.com/sanndyrmdhn/RAM_UFS/releases">
    <img src="https://img.shields.io/github/v/release/sanndyrmdhn/RAM_UFS?style=flat-square&label=Latest%20Release&color=blue" alt="Latest Release" />
  </a>
  <a href="https://github.com/sanndyrmdhn/RAM_UFS/releases">
    <img src="https://img.shields.io/github/downloads/sanndyrmdhn/RAM_UFS/total?style=flat-square&label=Downloads&color=success" alt="Downloads" />
  </a>
  <img src="https://img.shields.io/github/last-commit/sanndyrmdhn/RAM_UFS?style=flat-square&label=Last%20Update&color=informational" alt="Last Commit" />
  <img src="https://img.shields.io/github/stars/sanndyrmdhn/RAM_UFS?style=flat-square&color=yellow" alt="Stars" />
</p>

</div>

---

### What You Get After Installing

This module runs automatically after boot to make daily multitasking feel snappier, keep more apps open in the background, and cut down micro-stutters caused by storage/RAM spikes:

| Benefit | What It Actually Does |
| :--- | :--- |
| **Faster App Loading & Snappier UI** | Switches the storage scheduler to `deadline` (prioritizing reads over writes), increases read-ahead to **512 KB**, disables unnecessary I/O stats/entropy overhead, and tightens read expiry to **250 ms**. |
| **Smoother Storage Writes (Less Lag Spikes)** | Extends writeback intervals to **15 seconds** and caps dirty pages at **20%** (foreground) / **5%** (background) so large file writes don't freeze the system. |
| **Better RAM Retention & ZRAM Efficiency** | Lowers swappiness to **30** (keeps data in real RAM longer), halves VFS cache pressure to **50**, sets page cluster to **0** (avoids wasted CPU on ZRAM prefetching), and reserves a **64 MB** free buffer. |
| **Apps Stay Alive Longer (Tuned LMK)** | Low Memory Killer waits until thrashing crosses **50%**, free swap drops under **10%**, or PSI memory stall passes **50 ms** before killing background apps—and cleans up within **100 ms** when needed. |
| **Fewer Garbage Collection Stutters** | Tunes the Dalvik/ART heap (**16 MB** start, **256 MB** soft limit, **512 MB** max) with GC triggering at **60%** utilization to free **4–16 MB** per cycle, reducing pause frequency without memory bloat. |

---

### Compatibility & Installation

- **Android:** 12.0+ | **Kernel:** 4.14+ | **Root:** Magisk 26+ *(untested on KernelSU / APatch)* | **ZRAM:** Enabled (recommended)

1. Download the latest ZIP from the [**Releases page**](https://github.com/sanndyrmdhn/RAM_UFS/releases).
2. Flash the module in **Magisk Manager**.
3. Reboot your device.

> [!NOTE]
> Tested on Xiaomi/Redmi devices running **HyperOS**; may work on other ROMs with minor adjustments.
```[cite: 1]

---
