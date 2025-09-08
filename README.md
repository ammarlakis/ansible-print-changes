# Ansible Print Changes Collection

An Ansible Galaxy collection containing callback plugins for enhanced change tracking and output formatting during playbook execution.

## Description

This collection provides callback plugins that enhance Ansible's default output by providing detailed information about changes made during playbook execution. It's particularly useful for:

- Auditing configuration changes
- Monitoring what was modified during automation runs
- Enhanced debugging and troubleshooting
- Better visibility into task execution results

## Installation

### From Ansible Galaxy

```bash
ansible-galaxy collection install ammarlakis.print_changes
```

### From Source

```bash
git clone https://github.com/yourusername/ansible-print-changes.git
cd ansible-print-changes
ansible-galaxy collection build
ansible-galaxy collection install ammarlakis-print_changes-*.tar.gz
```

## Plugins Included

### Callback Plugins

#### `print_changes`

A comprehensive callback plugin that provides enhanced output for tracking changes made by Ansible tasks.

**Features:**
- Detailed change reporting with before/after states
- Color-coded output for different task statuses
- Configurable display options for different result types
- Enhanced diff output for changed tasks
- Comprehensive play recap with statistics

**Configuration Options:**

| Option | Description | Default | Environment Variable | Config File |
|--------|-------------|---------|---------------------|-------------|
| `show_skipped` | Show skipped tasks | `False` | `ANSIBLE_SHOW_SKIPPED` | `defaults.show_skipped` |
| `show_ok` | Show successful tasks without changes | `True` | `ANSIBLE_SHOW_OK` | `defaults.show_ok` |
| `show_changed` | Show tasks that made changes | `True` | `ANSIBLE_SHOW_CHANGED` | `defaults.show_changed` |
| `show_failed` | Show failed tasks | `True` | `ANSIBLE_SHOW_FAILED` | `defaults.show_failed` |

## Usage

### Basic Usage

Enable the callback plugin in your `ansible.cfg`:

```ini
[defaults]
stdout_callback = ammarlakis.print_changes.print_changes
```

Or use it for a specific playbook run:

```bash
ANSIBLE_STDOUT_CALLBACK=ammarlakis.print_changes.print_changes ansible-playbook playbook.yml
```

### Configuration Examples

#### ansible.cfg Configuration

```ini
[defaults]
stdout_callback = ammarlakis.print_changes.print_changes
show_skipped = True
show_ok = False
show_changed = True
show_failed = True
```

#### Environment Variables

```bash
export ANSIBLE_STDOUT_CALLBACK=ammarlakis.print_changes.print_changes
export ANSIBLE_SHOW_SKIPPED=true
export ANSIBLE_SHOW_OK=false
ansible-playbook playbook.yml
```

### Example Output

```
============================================================
TASK [Update package cache]
============================================================
CHANGED: [web-server-01]
CHANGES MADE:
  - State changed from: {'cache_updated': False} to: {'cache_updated': True}
  - Message: Cache updated successfully

============================================================
TASK [Install nginx]
============================================================
CHANGED: [web-server-01]
STDOUT:
Reading package lists...
Building dependency tree...
The following NEW packages will be installed:
  nginx
CHANGES MADE:
  - State changed from: absent to present
  - Message: Package nginx installed

============================================================
PLAY RECAP
============================================================
web-server-01 : ok=5 changed=2 unreachable=0 failed=0 skipped=1 rescued=0 ignored=0
```

## Development

### Project Structure

```
ansible-print-changes/
├── galaxy.yml                 # Collection metadata
├── README.md                  # This file
├── meta/
│   └── runtime.yml           # Runtime requirements
├── plugins/
│   └── callback/
│       ├── __init__.py
│       └── print_changes.py  # Main callback plugin
└── tests/                    # Test playbooks and configurations
```

### Testing

Create test playbooks to verify the callback plugin functionality:

```bash
# Test with a simple playbook
ansible-playbook -i localhost, test-playbook.yml
```

### Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests for new functionality
5. Submit a pull request

## Requirements

- Ansible >= 2.9
- Python >= 3.6

## License

GPL-2.0-or-later

## Author Information

This collection was created by [Your Name](mailto:your.email@example.com).

## Support

- Issues: [GitHub Issues](https://github.com/yourusername/ansible-print-changes/issues)
- Documentation: [GitHub Repository](https://github.com/yourusername/ansible-print-changes)

## Changelog

### Version 1.0.0
- Initial release
- Added `print_changes` callback plugin with comprehensive change tracking
- Configurable output options for different task result types
- Enhanced diff and change reporting
