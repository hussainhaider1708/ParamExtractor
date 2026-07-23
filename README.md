# Param Extractor

Param Extractor is a lightweight Bash-based cybersecurity reconnaissance tool that automatically classifies URLs into vulnerability-specific categories such as SQL Injection, LFI, IDOR, Open Redirect, SSRF, API endpoints, authentication pages, and sensitive files.

## Features

- SQL Injection parameter discovery
- Local File Inclusion parameter discovery
- IDOR parameter discovery
- Open Redirect and SSRF parameter discovery
- Authentication endpoint extraction
- API endpoint extraction
- Sensitive file discovery
- JavaScript file extraction
- Debug and staging endpoint detection
- Automatic summary report generation

## Installation

```bash
git clone https://github.com/hussainhaider1708/ParamExtractor.git
cd ParamExtractor
chmod +x paramextractor.sh
```

## Usage

```bash
./paramextractor.sh urls.txt
```

## Output

Results are saved inside the `output/` directory.

## License

This tool is designed only for Educational and research purposes only.
