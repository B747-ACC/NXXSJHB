#!/usr/bin/env python3
"""
设备端自动冒烟测试（使用 HarmonyOS 自带 uitest，不需要卸载应用或清空数据）。

前置条件：
  1. 手机已连接，hdc 可用；
  2. 应用已安装（当前工程用调试包）；
  3. 屏幕分辨率按当前设备 nova 16（1152x2520）编写；
  4. 首次使用“保存至图库”时，系统可能要求确认一次照片权限。

运行：
  python tests/device_ui_smoke.py

注意：脚本会 force-stop 并重新启动应用，但不会 uninstall，也不会清除应用数据。
"""

import argparse
import json
import re
import subprocess
import sys
import tempfile
import time
from dataclasses import dataclass
from pathlib import Path
from typing import Callable, List, Optional

DEFAULT_HDC = r"E:\DevEco Studio\sdk\default\openharmony\toolchains\hdc.exe"
BUNDLE = "com.example.nxxsjhcampushub"
ABILITY = "EntryAbility"
SCREEN_W = 1152
SCREEN_H = 2520
REMOTE_LAYOUT = "/data/local/tmp/nxxsjh_ui_smoke.json"
LOCAL_LAYOUT = Path(tempfile.gettempdir()) / "nxxsjh_ui_smoke.json"


@dataclass
class Node:
    type: str
    text: str
    bounds: tuple
    visible: bool

    @property
    def x1(self):
        return self.bounds[0]

    @property
    def y1(self):
        return self.bounds[1]

    @property
    def x2(self):
        return self.bounds[2]

    @property
    def y2(self):
        return self.bounds[3]

    @property
    def cx(self):
        return (self.bounds[0] + self.bounds[2]) // 2

    @property
    def cy(self):
        return (self.bounds[1] + self.bounds[3]) // 2


class UiDriver:
    def __init__(self, hdc: str):
        self.hdc = hdc

    def shell(self, command: str, timeout: int = 20) -> str:
        result = subprocess.run(
            [self.hdc, "shell", command],
            capture_output=True,
            text=True,
            encoding="utf-8",
            errors="replace",
            timeout=timeout,
        )
        if result.returncode != 0:
            raise RuntimeError(f"hdc shell failed ({result.returncode}): {command}\n{result.stdout}\n{result.stderr}")
        return result.stdout

    def hdc_command(self, args: List[str], timeout: int = 20) -> str:
        result = subprocess.run(
            [self.hdc] + args,
            capture_output=True,
            text=True,
            encoding="utf-8",
            errors="replace",
            timeout=timeout,
        )
        if result.returncode != 0:
            raise RuntimeError(f"hdc failed ({result.returncode}): {' '.join(args)}\n{result.stdout}\n{result.stderr}")
        return result.stdout

    def launch(self) -> None:
        self.shell(f"aa force-stop {BUNDLE}")
        self.shell(f"aa start -a {ABILITY} -b {BUNDLE}")
        self.wait_for(lambda nodes: self.count(nodes, "日历") >= 1 and self.count(nodes, "洗涤") >= 1, 8)

    def dump(self) -> List[Node]:
        if LOCAL_LAYOUT.exists():
            LOCAL_LAYOUT.unlink()
        self.shell(f"uitest dumpLayout -p {REMOTE_LAYOUT}")
        self.hdc_command(["file", "recv", REMOTE_LAYOUT, str(LOCAL_LAYOUT)])
        data = json.loads(LOCAL_LAYOUT.read_text(encoding="utf-8"))
        nodes: List[Node] = []

        def walk(node: dict) -> None:
            attrs = node.get("attributes", {})
            text = (attrs.get("text") or attrs.get("originalText") or "").strip()
            bounds_text = attrs.get("bounds", "")
            match = re.match(r"\[(-?\d+),(-?\d+)\]\[(-?\d+),(-?\d+)\]", bounds_text)
            if not match:
                return
            bounds = tuple(int(x) for x in match.groups())
            visible = attrs.get("visible", "true") == "true"
            if text and visible:
                nodes.append(Node(attrs.get("type", ""), text, bounds, visible))
            for child in node.get("children", []):
                walk(child)

        walk(data)
        return nodes

    @staticmethod
    def on_screen(node: Node) -> bool:
        return (0 <= node.cx <= SCREEN_W and 0 <= node.cy <= SCREEN_H
                and node.x2 > 0 and node.y2 > 0 and node.x1 < SCREEN_W and node.y1 < SCREEN_H)

    @staticmethod
    def count(nodes: List[Node], text: str) -> int:
        return sum(1 for node in nodes if node.text == text and UiDriver.on_screen(node))

    @staticmethod
    def count_text(nodes: List[Node], text: str) -> int:
        # 栏目标题按钮是 Text，机位卡片的“展开”是 Button；折叠测试只数 Text。
        return sum(1 for node in nodes
                   if node.text == text and node.type == "Text" and UiDriver.on_screen(node))

    def find(self, nodes: List[Node], text: str, y_min: Optional[int] = None,
             y_max: Optional[int] = None, node_type: Optional[str] = None) -> List[Node]:
        result = []
        for node in nodes:
            if node.text != text or not self.on_screen(node):
                continue
            if node_type is not None and node.type != node_type:
                continue
            if y_min is not None and node.y1 < y_min:
                continue
            if y_max is not None and node.y2 > y_max:
                continue
            result.append(node)
        result.sort(key=lambda node: (node.y1, node.x1))
        return result

    def assert_text(self, nodes: List[Node], text: str, y_min: Optional[int] = None) -> None:
        if not self.find(nodes, text, y_min=y_min):
            raise AssertionError(f"未找到可见文本: {text}")

    def tap(self, node: Node) -> None:
        self.shell(f"uitest uiInput click {node.cx} {node.cy}")
        time.sleep(0.8)

    def tap_text(self, nodes: List[Node], text: str, index: int = 0,
                 y_min: Optional[int] = None, y_max: Optional[int] = None,
                 node_type: Optional[str] = None) -> None:
        candidates = self.find(nodes, text, y_min=y_min, y_max=y_max, node_type=node_type)
        if len(candidates) <= index:
            raise AssertionError(f"没有足够的可见文本可点击: {text} (index={index}, found={len(candidates)})")
        self.tap(candidates[index])

    def swipe_up(self, times: int = 1) -> None:
        for _ in range(times):
            self.shell("uitest uiInput swipe 576 2000 576 600 600")
            time.sleep(0.9)

    def wait_for(self, predicate: Callable[[List[Node]], bool], timeout: float = 6) -> List[Node]:
        deadline = time.time() + timeout
        last = []
        while time.time() < deadline:
            last = self.dump()
            if predicate(last):
                return last
            time.sleep(0.4)
        raise AssertionError("等待界面状态超时")


def check_tabs(driver: UiDriver) -> None:
    nodes = driver.wait_for(lambda ns: driver.count(ns, "洗涤") >= 1, 8)
    labels = [node.text for node in nodes if node.y1 >= 2236 and node.text in
              ("日历", "门户", "选课", "洗涤", "官网", "我的")]
    labels.sort(key=lambda text: [node for node in nodes if node.text == text and node.y1 >= 2236][0].x1)
    expected = ["日历", "门户", "选课", "洗涤", "官网", "我的"]
    if labels != expected:
        raise AssertionError(f"底部页签不符合预期: {labels}")
    print("PASS 底部 6 个页签顺序正确")


def check_wash_folding(driver: UiDriver) -> None:
    nodes = driver.dump()
    driver.tap_text(nodes, "洗涤", y_min=2200)
    nodes = driver.wait_for(lambda ns: driver.count(ns, "洗澡") >= 1 and driver.count(ns, "洗衣") >= 1, 5)
    if driver.count_text(nodes, "收起") != 2:
        raise AssertionError("默认应同时展开洗澡、洗衣，当前没有看到两个“收起”")
    print("PASS 洗涤页默认展开两个栏目")

    driver.tap_text(nodes, "收起", index=0, node_type="Text")
    nodes = driver.wait_for(lambda ns: driver.count_text(ns, "收起") == 1 and driver.count_text(ns, "展开") == 1, 4)
    if "打开乐校通（支付宝）" in [n.text for n in nodes if driver.on_screen(n)]:
        raise AssertionError("洗澡收起后正文仍然可见")
    print("PASS 洗澡可单独收起，正文隐藏，洗衣保持展开")

    driver.tap_text(nodes, "收起", index=0, node_type="Text")
    nodes = driver.wait_for(lambda ns: driver.count_text(ns, "展开") == 2 and driver.count_text(ns, "收起") == 0, 4)
    if "打开胖乖生活官方小程序" in [n.text for n in nodes if driver.on_screen(n)]:
        raise AssertionError("洗衣收起后正文仍然可见")
    print("PASS 洗衣也可收起，两个栏目可同时折叠")

    driver.tap_text(nodes, "展开", index=0, node_type="Text")
    nodes = driver.wait_for(lambda ns: driver.count_text(ns, "收起") == 1 and driver.count_text(ns, "展开") == 1, 4)
    driver.assert_text(nodes, "打开乐校通（支付宝）")
    print("PASS 展开洗澡不影响折叠中的洗衣")

    driver.tap_text(nodes, "展开", index=0, node_type="Text")
    nodes = driver.wait_for(lambda ns: driver.count_text(ns, "收起") == 2 and driver.count_text(ns, "展开") == 0, 4)
    driver.assert_text(nodes, "打开胖乖生活官方小程序")
    print("PASS 洗衣可重新展开，恢复两个栏目")


def check_psc(driver: UiDriver, save_qr: bool) -> None:
    nodes = driver.dump()
    driver.tap_text(nodes, "官网", y_min=2200)
    nodes = driver.wait_for(lambda ns: driver.count(ns, "官网") >= 1, 5)

    for _ in range(5):
        if driver.find(nodes, "普通话准考证号查询"):
            break
        driver.swipe_up(1)
        nodes = driver.dump()
    driver.tap_text(nodes, "普通话准考证号查询")
    nodes = driver.wait_for(lambda ns: driver.count(ns, "四步图文指引") >= 1 and
                            driver.count(ns, "点击二维码可放大、保存到相册") >= 1, 5)

    driver.tap_text(nodes, "点击二维码可放大、保存到相册")
    nodes = driver.wait_for(lambda ns: driver.count(ns, "保存至图库") >= 1 and
                            driver.count(ns, "扫码关注公众号") >= 1, 5)
    print("PASS 普通话准考证号指引入口、跳转和二维码放大弹窗")

    if save_qr:
        driver.tap_text(nodes, "保存至图库")
        nodes = driver.wait_for(lambda ns: driver.count(ns, "二维码已保存到相册") >= 1, 6)
        print("PASS 二维码通过 SaveButton 保存到相册")

    driver.shell("uitest uiInput keyEvent Back")
    time.sleep(0.8)
    driver.shell("uitest uiInput keyEvent Back")
    nodes = driver.wait_for(lambda ns: driver.count(ns, "官网") >= 1 and
                            driver.count(ns, "普通话准考证号查询") >= 1, 5)
    print("PASS 系统返回先关闭二维码弹窗，再回到官网列表")


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--hdc", default=DEFAULT_HDC)
    parser.add_argument("--skip-save", action="store_true", help="不测试保存到相册，避免首次系统授权弹窗")
    args = parser.parse_args()
    if not Path(args.hdc).exists():
        print(f"找不到 hdc: {args.hdc}", file=sys.stderr)
        return 2

    driver = UiDriver(args.hdc)
    try:
        driver.launch()
        check_tabs(driver)
        check_wash_folding(driver)
        check_psc(driver, save_qr=not args.skip_save)
        print("ALL UI SMOKE TESTS PASSED")
        return 0
    except Exception as exc:
        print(f"FAIL: {exc}", file=sys.stderr)
        try:
            print("当前 UI 文本: " + ", ".join(n.text for n in driver.dump() if driver.on_screen(n))[:2000])
        except Exception:
            pass
        return 1


if __name__ == "__main__":
    sys.exit(main())
