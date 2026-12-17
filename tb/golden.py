"""Golden model motor_core, ditulis dari spesifikasi. Menghasilkan vectors.txt."""
import random

PERIOD, RAMP_TICKS, DEAD_TICKS = 100, 4, 10
IDLE, RAMP, RUN, BRAKE, DEADTIME = range(5)


class MotorCore:
    def __init__(self):
        self.reset()

    def reset(self):
        self.state = IDLE
        self.timer = self.duty = self.dir = 0
        self.cnt = self.thr = 0

    def clock(self, rst_n, run, dir_req, speed):
        """Satu tepi naik clock. Semua nilai baru dihitung dari nilai lama."""
        if not rst_n:
            self.reset()
            return
        s, duty, d = self.state, self.duty, self.dir
        tgt = min(speed, 100) if run else 0
        stop = (not run) or (dir_req != d)

        nxt = s
        if s == IDLE and tgt != 0:
            nxt = DEADTIME if dir_req != d else RAMP
        elif s == RAMP:
            nxt = BRAKE if stop else RUN if duty == tgt else RAMP
        elif s == RUN:
            if stop:
                nxt = BRAKE
            elif duty != tgt:
                nxt = RAMP
            elif duty == 0:
                nxt = IDLE
        elif s == BRAKE:
            if not stop:
                nxt = RAMP
            elif duty == 0:
                nxt = DEADTIME if dir_req != d else IDLE
        elif s == DEADTIME and self.timer == DEAD_TICKS - 1:
            nxt = IDLE
            self.dir = dir_req

        # PWM: duty baru dipakai mulai periode berikutnya
        if self.cnt == PERIOD - 1:
            self.cnt, self.thr = 0, duty * (PERIOD // 100)
        else:
            self.cnt += 1

        step = self.timer == RAMP_TICKS - 1
        if nxt == s and step:
            if s == RAMP and duty < tgt:
                self.duty += 1
            elif s == RAMP and duty > tgt:
                self.duty -= 1
            elif s == BRAKE and duty:
                self.duty -= 1

        if nxt != s:
            self.timer = 0
        elif s == DEADTIME:
            self.timer += 1
        elif s in (RAMP, BRAKE):
            self.timer = 0 if step else self.timer + 1
        self.state = nxt

    def outputs(self):
        return int(self.cnt < self.thr), self.dir, self.duty, self.state


def stimulus():
    """(jumlah clock, rst_n, run, dir_req, speed)"""
    yield 3, 0, 0, 0, 0
    # skenario terarah: memancing setiap transisi
    for n, run, d, spd in [
        (20, 0, 0, 0), (600, 1, 0, 60), (600, 1, 0, 90), (600, 1, 0, 30),
        (900, 1, 0, 127), (1200, 1, 1, 100), (900, 0, 1, 100),
        (300, 1, 0, 80), (600, 1, 0, 80), (40, 0, 0, 80), (600, 1, 0, 80),
        (900, 1, 0, 0), (100, 1, 0, 50), (900, 1, 1, 50), (600, 0, 1, 50),
    ]:
        yield n, 1, run, d, spd
    # skenario acak (seed tetap supaya bisa diulang)
    r = random.Random(2026)
    for _ in range(300):
        yield (r.randint(1, 250), 1, int(r.random() < 0.75),
               int(r.random() < 0.3), r.choice([0, 1, 25, 50, 99, 100, 127, r.randint(0, 127)]))
    yield 3, 0, 1, 1, 50
    yield 500, 1, 1, 0, 40


if __name__ == "__main__":
    m, total = MotorCore(), 0
    with open("vectors.txt", "w") as f:
        for n, rst_n, run, d, spd in stimulus():
            for _ in range(n):
                m.clock(rst_n, run, d, spd)
                f.write("%d %d %d %d %d %d %d %d\n" % (rst_n, run, d, spd, *m.outputs()))
                total += 1
    print(f"vectors.txt dibuat: {total} clock")
