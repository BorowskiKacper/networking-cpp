# HFT Feed Handler and Limit Order Book (in progress)
## Most important offline Metrics:
* Throughput: Total Messages Processed / Total Time Taken
* Processsing Time per Message (The Offline Latency): Since I cannot measure network latency from my laptop, I'm measuring Internal processing latency.
* Maximum Latency (The Jitter Test): 99th and 99.9th percentile processing times.
* Cache Misses (The Diagnostic Metric): Mimimize cache misses as much as possible to maximize throughput.

<!-- OFFLINE METRICS_START -->
_Run `20261116T162221Z-fd861735-140da10c` &middot; commit `fd861735+dirty` &middot; Latitude 5320 &middot; 2026-11-16T16:22:21Z_

* Throughput (msgs/sec): 7,724,510
* Total Time (ns): 34,791,174,074
* Total Messages (msgs): 268,744,780
* ns_per_cycle (ns/cycle): 0.554078 (drift over the run: -4.91e-07)

| Histogram | samples | mean | p50 | p90 | p99 | p99.9 | max |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| overall | 268,734,779 | 107.5 ns | 60.9 ns | 205.0 ns | 740.2 ns | 873.2 ns | 234.3 us |

<details><summary>Per message type</summary>

| Histogram | samples | mean | p50 | p90 | p99 | p99.9 | max |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| A | 117,145,568 | 110.7 ns | 65.9 ns | 213.9 ns | 740.2 ns | 882.1 ns | 234.3 us |
| D | 114,360,997 | 101.3 ns | 58.2 ns | 189.5 ns | 722.5 ns | 837.8 ns | 157.5 us |
| U | 21,639,067 | 159.4 ns | 129.1 ns | 260.4 ns | 802.3 ns | 926.4 ns | 145.0 us |
| E | 5,722,824 | 90.5 ns | 41.0 ns | 191.7 ns | 713.7 ns | 855.5 ns | 33.6 us |
| I | 4,024,315 | 9.4 ns | 8.9 ns | 12.2 ns | 13.9 ns | 15.0 ns | 7.7 us |
| X | 2,787,676 | 56.4 ns | 29.4 ns | 118.0 ns | 580.7 ns | 793.4 ns | 58.7 us |
| F | 1,485,888 | 106.7 ns | 63.7 ns | 202.8 ns | 731.4 ns | 891.0 ns | 16.6 us |
| P | 1,218,602 | 12.4 ns | 12.2 ns | 13.9 ns | 15.0 ns | 21.6 ns | 4.0 us |
| L | 215,161 | 8.9 ns | 8.9 ns | 9.4 ns | 10.0 ns | 11.1 ns | 3.5 us |
| C | 99,917 | 64.4 ns | 36.0 ns | 134.6 ns | 598.4 ns | 802.3 ns | 3.8 us |
| Q | 17,836 | 12.3 ns | 12.2 ns | 13.9 ns | 15.0 ns | 22.7 ns | 53.2 ns |
| Y | 8,466 | 8.9 ns | 8.9 ns | 9.4 ns | 10.5 ns | 11.6 ns | 12.2 ns |
| H | 8,419 | 8.9 ns | 8.9 ns | 9.4 ns | 10.5 ns | 13.9 ns | 17.2 ns |
| J | 34 | 12.4 ns | 12.2 ns | 13.9 ns | 13.9 ns | 13.9 ns | 13.9 ns |
| S | 5 | 15.7 us | 17.5 us | 21.1 us | 21.1 us | 21.1 us | 21.2 us |
| K | 3 | 12.6 ns | 12.7 ns | 12.7 ns | 12.7 ns | 12.7 ns | 12.7 ns |
| V | 1 | 12.2 ns | 12.2 ns | 12.2 ns | 12.2 ns | 12.2 ns | 12.2 ns |

</details>
<!-- OFFLINE METRICS_END -->

### Online Metrics:
<!-- ONLINE METRICS_START -->
_Run `20261128T022130Z-1772adb0-148f03e3` &middot; commit `1772adb0+dirty` &middot; Latitude 5320 &middot; 2026-11-28T02:21:30Z_

* Total Time (ns): 221,104,693,165
* MOLDUDP64 Packets sent (packets): 5,746,639
* MOLDUDP64 Packets received (packets): 5,746,639
* MOLDUDP64 Packet Drop Rate: 0.000e+00
* Messages sent (msgs): 268,744,780
* Messages received (msgs): 268,744,780
* Message Drop Rate: 0.000e+00
* Ring full stalls (RX waiting on the parse thread): 0
* Max ring depth (slots): 83
* ns_per_cycle (ns/cycle): 0.554077 (drift over the run: +1.18e-06)

| Histogram | samples | mean | p50 | p90 | p99 | p99.9 | max |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| overall | 268,734,779 | 168.3 ns | 106.9 ns | 334.7 ns | 882.1 ns | 4.1 us | 547.4 us |
| end_to_end | 268,734,779 | 117.0 us | 89.1 us | 257.6 us | 428.9 us | 830.6 us | 2.21 ms |

<details><summary>Per message type</summary>

| Histogram | samples | mean | p50 | p90 | p99 | p99.9 | max |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| A | 117,145,568 | 148.2 ns | 88.1 ns | 285.9 ns | 828.9 ns | 4.0 us | 203.9 us |
| D | 114,360,997 | 183.7 ns | 124.7 ns | 361.3 ns | 908.7 ns | 4.2 us | 547.4 us |
| U | 21,639,067 | 240.8 ns | 193.9 ns | 432.2 ns | 970.7 ns | 4.3 us | 293.1 us |
| E | 5,722,824 | 185.4 ns | 122.5 ns | 387.9 ns | 944.1 ns | 4.2 us | 22.8 us |
| I | 4,024,315 | 10.9 ns | 10.0 ns | 14.4 ns | 16.1 ns | 19.4 ns | 8.3 us |
| X | 2,787,676 | 107.8 ns | 44.3 ns | 262.6 ns | 802.3 ns | 1.1 us | 19.9 us |
| F | 1,485,888 | 142.8 ns | 95.9 ns | 275.9 ns | 811.2 ns | 1.1 us | 41.7 us |
| P | 1,218,602 | 14.2 ns | 14.4 ns | 16.1 ns | 20.5 ns | 34.9 ns | 4.6 us |
| L | 215,161 | 9.7 ns | 9.4 ns | 10.5 ns | 12.2 ns | 17.7 ns | 2.7 us |
| C | 99,917 | 111.5 ns | 46.5 ns | 271.5 ns | 820.0 ns | 1.1 us | 13.7 us |
| Q | 17,836 | 15.1 ns | 15.0 ns | 17.7 ns | 20.5 ns | 38.8 ns | 491.5 ns |
| Y | 8,466 | 9.7 ns | 9.4 ns | 10.5 ns | 13.3 ns | 17.2 ns | 37.1 ns |
| H | 8,419 | 9.9 ns | 9.4 ns | 11.1 ns | 15.5 ns | 51.0 ns | 103.1 ns |
| J | 34 | 13.9 ns | 13.9 ns | 16.1 ns | 18.3 ns | 18.3 ns | 18.3 ns |
| S | 5 | 19.5 us | 16.0 us | 29.9 us | 29.9 us | 29.9 us | 29.9 us |
| K | 3 | 16.6 ns | 16.1 ns | 18.3 ns | 18.3 ns | 18.3 ns | 18.3 ns |
| V | 1 | 12.7 ns | 12.7 ns | 12.7 ns | 12.7 ns | 12.7 ns | 12.7 ns |

</details>
<!-- ONLINE METRICS_END -->


## Running the benchmarks

Every run writes one self-contained JSON document -- build provenance, host description,
the full configuration, the metrics and the raw histogram buckets -- rather than printing
numbers to be parsed back. See [docs/RESULTS.md](docs/RESULTS.md) for the schema, the
`results/` layout, and `tools/report.py`.

```sh
make clean && make offline-release
./build/apps/offline --input=itchmessages/12302019.NASDAQ_ITCH50 --cpu=3
tools/report.py summary "results/**/*.json"
```

The metric blocks above are rendered from those documents by `./update_readme_offline.sh`
and `./update_readme_online.sh`, not typed by hand.

## Naming Convention used
* Files: snake_case (all lowercase with _ (underscores) as separators between words)
* Functions: PascalCase (Each word starts with an uppercase letter)
* Variables: snake_case
* Class: PascalCase

* c++ files: .cc
* header files: .h
* .inc?

* namespace: fh_lob

Order storage can be selected at startup in both `offline` and `receiver`:

```bash
./build/apps/offline --input itchmessages/your-feed --lob.order_storage=pool
./build/apps/offline --input itchmessages/your-feed --lob.order_storage=indexed
```

`pool` (the default) uses a 4-byte reference lookup entry plus reusable live-order
storage. `indexed` stores each order at its reference-number index, eliminating
that lookup dependency. It uses approximately 20 bytes per configured reference
(6.2 GB for 310 million entries), ignores `lob.order_pool_capacity`, and supports
at most `UINT32_MAX` reference slots to retain compact 32-bit queue links.
One LimitOrderBook class stores the CLI selection in a bool and uses runtime
if/else branches for order access, allocation, and deletion. The selected mode is included in the run configuration.

Empty price levels are retained by default. Both `offline` and `receiver` accept
`--lob.recycle_empty_levels=true` to erase empty levels from their price maps and
return their slots to the price-level pool:

```bash
./build/apps/offline --input itchmessages/your-feed --lob.recycle_empty_levels=true
./build/apps/offline --input itchmessages/your-feed --lob.recycle_empty_levels=false
```

With recycling enabled, `lob.price_level_pool_capacity` must cover peak concurrent
levels across all stocks. With recycling disabled, it must cover every distinct
stock-locate/price pair seen during the session. Both settings keep the pool's
preallocated memory reserved. The flag is independent of `lob.order_storage` and
is recorded in each run's configuration.

Run the focused storage correctness checks with `make order-storage-test`.
