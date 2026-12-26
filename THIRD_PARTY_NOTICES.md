# Third-Party Notices

DHAA evaluates interoperability with external agentic development harnesses and related projects.

Unless explicitly stated otherwise, these projects are **research, reference, or interoperability targets** and are not relicensed by DHAA. Their source code, trademarks, and other copyrighted materials remain subject to their respective licenses and ownership.

DHAA-authored material is licensed under the [MIT License](LICENSE). Third-party material retains its applicable upstream terms; see [LICENSING.md](LICENSING.md).

## External Projects

| Project | License | Relationship to DHAA |
|---|---|---|
| [MoAI-ADK](https://github.com/modu-ai/moai-adk) | Apache License 2.0 | Current reference implementation and interoperability target |
| [Oh My OpenAgent (OMO)](https://github.com/code-yeongyu/oh-my-openagent) | Sustainable Use License 1.0 | Interoperability and harness-agnostic experiment target |
| [ECC](https://github.com/affaan-m/ECC) | MIT at the repository root (copyright 2026 Affaan Mustafa); component-specific terms apply | Research and reference target; prospective selective-porting target. Reviewed `ecc-universal@2.2.3` at commit `88e768f5966094ce7ee163d205ce61c0a566ae31`. See [LICENSING.md](LICENSING.md#future-selective-ports). |

## License Boundaries

DHAA does not, merely by testing or documenting interoperability with an external project, relicense that project's software under the MIT License.

Third-party code or other copyrighted material incorporated into DHAA, if any, remains subject to the applicable upstream license and copyright notices. Where required by an upstream license, additional notices or license texts must be preserved alongside the incorporated material.

In particular:

- **MoAI-ADK** materials are subject to the Apache License 2.0 where applicable.
- **Oh My OpenAgent (OMO)** materials are subject to its Sustainable Use License 1.0 where applicable. That license includes restrictions on commercial use and redistribution; DHAA's interoperability experiments do not override those restrictions.

## Interoperability Policy

DHAA aims to keep its core architecture independent from any single domain, harness, or agent implementation. External projects should therefore be integrated through clearly defined boundaries rather than copied into the DHAA core whenever practical.

When an experiment requires incorporating third-party source code, prompts, templates, rules, or other copyrighted material, the applicable upstream license must be reviewed before that material is committed or redistributed.

---

This notice is informational and does not replace the license terms of any third-party project. Refer to each upstream project's license for the authoritative terms.

## Provenance and planned imports

The existing [MoAI third-party notice](.claude/rules/moai/NOTICE.md) is retained verbatim, including its historical license statements. Current MoAI upstream LICENSE is Apache-2.0; the exact imported revision and historical terms remain to be reconciled. A copy of the current upstream license is provided at [licenses/Apache-2.0.txt](licenses/Apache-2.0.txt). This does not establish the license of every historical import.

[SenPi](https://github.com/code-yeongyu/senpi/blob/main/LICENSE) (MIT; copyright 2025 Mario Zechner and 2026 Yeongyu Kim and senpi contributors) is a prospective selective-porting target. [OmO](https://github.com/code-yeongyu/oh-my-openagent/blob/dev/LICENSE.md) (SUL-1.0 for covered material) is also a prospective target. These entries do not assert that either project's code has been imported. Verify the exact source revision and component-specific terms before incorporation.
