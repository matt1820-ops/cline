# Complete Automation Suite - Index & Navigation

## 🎯 What You Have

A complete security testing workflow automation suite with **TWO integrated phases**:

### Phase 1: Burp Suite HTTP Capture
- Automatic Burp Suite startup
- HTTP/HTTPS request monitoring
- Configurable capture duration
- Timestamped file exports

### Phase 2: SQLMap SQL Injection Testing
- Automated request conversion
- RAW HTTP format generation
- Individual request files
- Ready for vulnerability assessment

---

## 🚀 START HERE

### Option A: Complete Workflow (Recommended)
```powershell
.\burp-capture-to-sqlmap.ps1
```
**Does everything in one command:**
- Captures requests
- Converts to sqlmap format
- Shows sqlmap usage examples

### Option B: Conversion Only
```powershell
.\burp-to-sqlmap.ps1 -InputFile "captured-requests.txt"
```
**For existing capture files**

### Option C: Batch Wrapper
```batch
burp-to-sqlmap.bat input.txt output_dir
```
**Easy command-line interface**

---

## 📚 Documentation Guide

### Quick Start (5 min read)
👉 **Start with**: `SQLMAP_QUICKREF.md`
- Quick start steps
- Common commands
- Real-world examples

### For More Details
📖 **Deep dive**: `SQLMAP_INTEGRATION.md`
- Installation instructions
- Advanced techniques
- Troubleshooting

### For Reference
📋 **Technical specs**: `SQLMAP_DELIVERY_SUMMARY.md`
- File descriptions
- Architecture overview
- Security considerations

### Capture Instructions
🔍 **How to capture**: `BURP_CAPTURE_GUIDE.md`
- Burp Suite setup
- Capture configuration
- Proxy settings

---

## 📁 File Organization

### Scripts (3 files)
```
burp-capture-to-sqlmap.ps1  ← Complete workflow (START HERE)
burp-to-sqlmap.ps1          ← Conversion only
burp-to-sqlmap.bat          ← Batch wrapper
```

### Documentation (4 files)
```
SQLMAP_QUICKREF.md          ← Quick reference
SQLMAP_INTEGRATION.md       ← Complete guide
SQLMAP_DELIVERY_SUMMARY.md  ← Technical details
BURP_CAPTURE_GUIDE.md       ← Capture instructions
```

### Also Included (From Phase 1)
```
burp-capture.bat
burp-capture.ps1
burp-capture-advanced.ps1
BURP_CAPTURE_GUIDE.md
```

---

## ⚡ Common Tasks

### I want to capture requests
```powershell
.\burp-capture-to-sqlmap.ps1 -CaptureDuration 600
# Then configure browser proxy: 127.0.0.1:8080
```

### I want to test for SQL injection
```bash
sqlmap -r "sqlmap_requests_*\request_001_*.txt" --batch
```

### I want to enumerate databases
```bash
sqlmap -r request.txt --dbs
```

### I want to dump data
```bash
sqlmap -r request.txt --dump -D database_name -T table_name
```

### I already have captured requests
```powershell
.\burp-to-sqlmap.ps1 -InputFile "my-capture.txt"
```

---

## 🔍 Finding What You Need

**I want to...**

| Task | File | Section |
|------|------|---------|
| Understand the basics | SQLMAP_QUICKREF.md | Quick Start |
| See command examples | SQLMAP_INTEGRATION.md | SQLMap Examples |
| Troubleshoot issues | SQLMAP_INTEGRATION.md | Troubleshooting |
| Learn the workflow | SQLMAP_DELIVERY_SUMMARY.md | Workflow Diagram |
| Set up capture | BURP_CAPTURE_GUIDE.md | Configuration |
| Get technical details | SQLMAP_DELIVERY_SUMMARY.md | Integration details |

---

## 📊 Summary

**Total Deliverables:** 7 files
- 3 executable scripts
- 4 documentation files
- Total size: ~40 KB

**Testing Status:** ✅ Complete
- All scripts verified
- Workflows tested
- Output validated

**Ready to Use:** YES ✅

---

## 🎓 Learning Path

### Beginner (15 minutes)
1. Read: `SQLMAP_QUICKREF.md`
2. Run: `.\burp-capture-to-sqlmap.ps1`
3. Test: `sqlmap -r request.txt --batch`

### Intermediate (30 minutes)
1. Read: `SQLMAP_INTEGRATION.md`
2. Understand: Capture workflow
3. Try: Different sqlmap options
4. Explore: Different request types

### Advanced (1 hour+)
1. Read: `SQLMAP_DELIVERY_SUMMARY.md`
2. Study: Source code comments
3. Customize: For your needs
4. Integrate: Into your workflow

---

## 🔐 Security Reminders

⚠️ **Before You Start:**
- ✅ Get authorization to test
- ✅ Protect captured files
- ✅ Use secure output directories
- ✅ Delete files after testing
- ✅ Don't commit to version control

---

## 🆘 Need Help?

1. **Scripts won't run?**
   - See: SQLMAP_QUICKREF.md → Troubleshooting
   - Or: SQLMAP_INTEGRATION.md → Troubleshooting

2. **Not finding captured requests?**
   - Check: C:\Users\[USER]\Documents\captured-requests_*

3. **SQLMap not installed?**
   - Run: `pip install sqlmap`
   - See: SQLMAP_INTEGRATION.md → Installation

4. **Want to customize?**
   - Read: Script comments
   - Edit: Configuration sections
   - Test: With sample data

---

## 📞 Quick Command Reference

```powershell
# Complete workflow
.\burp-capture-to-sqlmap.ps1

# Custom duration (seconds)
.\burp-capture-to-sqlmap.ps1 -CaptureDuration 300

# Convert existing file
.\burp-to-sqlmap.ps1 -InputFile "file.txt" -OutputDir "C:\output"

# Skip capture
.\burp-capture-to-sqlmap.ps1 -SkipCapture -InputFile "file.txt"
```

```bash
# Basic SQLMap test
sqlmap -r request.txt --batch

# Enumerate databases
sqlmap -r request.txt --dbs

# Dump table
sqlmap -r request.txt --dump -D db -T table

# Get shell
sqlmap -r request.txt --os-shell
```

---

## ✅ Verification Checklist

Before using, verify:
- [ ] Burp Suite Community Edition installed
- [ ] PowerShell 3.0+ available
- [ ] SQLMap installed (optional, for testing)
- [ ] Scripts extracted to working directory
- [ ] Read permissions on documentation

---

## 🎯 Next Step

**Pick one:**

1. **Start simple:** Read `SQLMAP_QUICKREF.md` (5 min)
2. **Learn deep:** Read `SQLMAP_INTEGRATION.md` (20 min)
3. **Just run it:** Execute `.\burp-capture-to-sqlmap.ps1`

---

**Created:** 2026-07-18  
**Status:** Ready to Use ✅  
**Support:** See documentation files

Enjoy!
