#!/usr/bin/env python3
import xml.etree.ElementTree as ET
import sys, os
from datetime import datetime

def parse_output_xml(xml_path):
    tree = ET.parse(xml_path)
    root = tree.getroot()
    all_stat = root.find('.//statistics/total/stat')
    passed  = int(all_stat.get('pass', 0))
    failed  = int(all_stat.get('fail', 0))
    skipped = int(all_stat.get('skip', 0))
    total   = passed + failed + skipped
    pass_rate = round((passed / total * 100), 1) if total > 0 else 0
    suites = []
    for stat in root.findall('.//statistics/suite/stat'):
        suite_name = stat.text or ''
        s_pass = int(stat.get('pass', 0))
        s_fail = int(stat.get('fail', 0))
        if '.' in suite_name:
            suites.append({'name': suite_name, 'passed': s_pass, 'failed': s_fail, 'total': s_pass + s_fail})
    tests = []
    tc_num = 1
    for suite in root.findall('.//suite'):
        suite_name = suite.get('name', '') + '.robot'
        for test in suite.findall('test'):
            test_name = test.get('name', '')
            status_el = test.find('status')
            status  = status_el.get('status', 'FAIL') if status_el is not None else 'FAIL'
            elapsed = float(status_el.get('elapsed', '0')) if status_el is not None else 0
            tests.append({'id': f'TC-{tc_num:02d}', 'name': test_name, 'suite': suite_name, 'status': status, 'elapsed': f'{elapsed:.2f}s'})
            tc_num += 1
    return {'total': total, 'passed': passed, 'failed': failed, 'skipped': skipped, 'pass_rate': pass_rate, 'suites': suites, 'tests': tests, 'build_status': 'SUCCESS' if failed == 0 else 'FAILURE', 'generated_at': datetime.now().strftime('%d %b %Y, %I:%M %p')}

def generate_html(data, output_path):
    status_color = '#38a169' if data['build_status'] == 'SUCCESS' else '#e53e3e'
    status_text  = '✅ BUILD SUCCESS' if data['build_status'] == 'SUCCESS' else '❌ BUILD FAILED'
    pass_rate_color = '#38a169' if data['pass_rate'] == 100 else ('#e53e3e' if data['pass_rate'] < 80 else '#d97706')
    test_rows = ''
    for t in data['tests']:
        badge = '<span style="background:#f0fff4;color:#276749;border:1px solid #9ae6b4;padding:3px 12px;border-radius:20px;font-size:11px;font-weight:700;">✅ PASS</span>' if t['status'] == 'PASS' else '<span style="background:#fff5f5;color:#c53030;border:1px solid #feb2b2;padding:3px 12px;border-radius:20px;font-size:11px;font-weight:700;">❌ FAIL</span>'
        test_rows += f'<tr><td>{t["id"]}</td><td style="color:#718096;font-size:13px;">{t["suite"]}</td><td>{t["name"]}</td><td style="text-align:center;">{t["elapsed"]}</td><td>{badge}</td></tr>'
    suite_rows = ''
    for s in data['suites']:
        s_color = '#38a169' if s['failed'] == 0 else '#e53e3e'
        s_bg    = '#f0fff4' if s['failed'] == 0 else '#fff5f5'
        s_rate  = round(s['passed'] / s['total'] * 100) if s['total'] > 0 else 0
        suite_rows += f'<tr><td>{s["name"]}</td><td style="text-align:center;">{s["total"]}</td><td style="text-align:center;color:#38a169;font-weight:600;">{s["passed"]}</td><td style="text-align:center;color:#e53e3e;font-weight:600;">{s["failed"]}</td><td style="text-align:center;"><span style="background:{s_bg};color:{s_color};padding:2px 10px;border-radius:12px;font-size:12px;font-weight:600;">{s_rate}%</span></td></tr>'
    banner_grad = '#276749, #38a169' if data['build_status'] == 'SUCCESS' else '#c53030, #e53e3e'
    banner_msg  = '🏆 Pipeline Completed Successfully!' if data['build_status'] == 'SUCCESS' else '💥 Pipeline Failed — Check Failures Above'
    html = f"""<!DOCTYPE html>
<html lang="en"><head><meta charset="UTF-8"><title>jForum Pipeline Report</title>
<style>
*{{margin:0;padding:0;box-sizing:border-box}}body{{font-family:'Segoe UI',sans-serif;background:#f0f4f8;color:#1a202c}}
.header{{background:linear-gradient(135deg,#1e3a5f,#2b6cb0);color:white;padding:40px 60px;display:flex;justify-content:space-between;align-items:center}}
.header h1{{font-size:28px;font-weight:700}}.header p{{color:rgba(255,255,255,0.75);font-size:14px;margin-top:6px}}
.badge{{background:{status_color};color:white;padding:10px 24px;border-radius:50px;font-size:16px;font-weight:700}}
.content{{max-width:1100px;margin:0 auto;padding:40px 30px}}
.stats{{display:grid;grid-template-columns:repeat(4,1fr);gap:16px;margin-bottom:32px}}
.stat-card{{background:white;border-radius:12px;padding:24px;text-align:center;box-shadow:0 2px 8px rgba(0,0,0,0.06);border:1px solid #e2e8f0}}
.stat-num{{font-size:36px;font-weight:800;display:block}}.stat-label{{font-size:12px;text-transform:uppercase;letter-spacing:1px;color:#718096;margin-top:4px}}
.section{{background:white;border-radius:12px;padding:28px 32px;margin-bottom:24px;box-shadow:0 2px 8px rgba(0,0,0,0.06);border:1px solid #e2e8f0}}
.section-title{{font-size:16px;font-weight:700;margin-bottom:20px;padding-bottom:14px;border-bottom:2px solid #ebf4ff}}
table{{width:100%;border-collapse:collapse;font-size:14px}}thead{{background:#1e3a5f;color:white}}
th{{padding:12px 16px;text-align:left;font-size:11px;letter-spacing:1px;text-transform:uppercase}}
tbody tr{{border-bottom:1px solid #e2e8f0}}tbody tr:hover{{background:#f7fafc}}td{{padding:14px 16px}}td:first-child{{font-weight:600}}
.banner{{background:linear-gradient(135deg,{banner_grad});color:white;border-radius:12px;padding:32px;text-align:center;margin-top:24px}}
.banner h2{{font-size:24px;font-weight:800;margin-bottom:8px}}.banner p{{color:rgba(255,255,255,0.85);font-size:14px}}
.links{{display:flex;gap:12px;justify-content:center;margin-top:20px;flex-wrap:wrap}}
.btn{{background:rgba(255,255,255,0.2);border:2px solid rgba(255,255,255,0.4);color:white;padding:10px 24px;border-radius:8px;text-decoration:none;font-weight:600;font-size:13px}}
.footer{{text-align:center;padding:24px;color:#718096;font-size:12px}}
</style></head><body>
<div class="header"><div><h1>🔧 jForum Pipeline Report</h1><p>Robot Framework + Jenkins · Generated: {data["generated_at"]}</p></div><div class="badge">{status_text}</div></div>
<div class="content">
<div class="stats">
<div class="stat-card"><span class="stat-num" style="color:#3182ce;">{data["total"]}</span><span class="stat-label">Total Tests</span></div>
<div class="stat-card"><span class="stat-num" style="color:#38a169;">{data["passed"]}</span><span class="stat-label">Passed</span></div>
<div class="stat-card"><span class="stat-num" style="color:#e53e3e;">{data["failed"]}</span><span class="stat-label">Failed</span></div>
<div class="stat-card"><span class="stat-num" style="color:{pass_rate_color};">{data["pass_rate"]}%</span><span class="stat-label">Pass Rate</span></div>
</div>
<div class="section"><div class="section-title">📦 Suite-wise Results</div>
<table><thead><tr><th>Suite</th><th style="text-align:center">Total</th><th style="text-align:center">Passed</th><th style="text-align:center">Failed</th><th style="text-align:center">Pass Rate</th></tr></thead><tbody>{suite_rows}</tbody></table></div>
<div class="section"><div class="section-title">🧪 Individual Test Results</div>
<table><thead><tr><th>ID</th><th>Suite</th><th>Test Case</th><th style="text-align:center">Duration</th><th>Result</th></tr></thead><tbody>{test_rows}</tbody></table></div>
<div class="banner"><h2>{banner_msg}</h2><p>{data["passed"]}/{data["total"]} tests passed · Pass rate: {data["pass_rate"]}%</p>
<div class="links"><a class="btn" href="report.html">📊 Robot Report</a><a class="btn" href="log.html">📋 Detailed Log</a><a class="btn" href="http://localhost:8085/job/jForum-Functional-Tests/">🔧 Jenkins</a></div></div>
</div>
<div class="footer">jForum · Robot Framework + SeleniumLibrary + Jenkins · {data["passed"]}/{data["total"]} Passed</div>
</body></html>"""
    with open(output_path, 'w') as f:
        f.write(html)
    print(f"✅ Report generated: {output_path}")
    print(f"   Total:{data['total']} Passed:{data['passed']} Failed:{data['failed']} Rate:{data['pass_rate']}%")

if __name__ == '__main__':
    if len(sys.argv) != 3:
        print("Usage: python3 generate_report.py <output.xml> <output.html>")
        sys.exit(1)
    if not os.path.exists(sys.argv[1]):
        print(f"❌ File nahi mila: {sys.argv[1]}")
        sys.exit(1)
    generate_html(parse_output_xml(sys.argv[1]), sys.argv[2])
