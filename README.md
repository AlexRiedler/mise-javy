# mise-javy

[mise](https://mise.jdx.dev) plugin for [Javy](https://github.com/bytecodealliance/javy), the JavaScript-to-WebAssembly toolchain.

Javy release binaries are installed from the [Bytecode Alliance GitHub releases](https://github.com/bytecodealliance/javy/releases). The plugin supports the release platforms published upstream:

- macOS: Apple Silicon and x86_64
- Linux: ARM64 and x86_64
- Windows: ARM64 and x86_64

## Installation

```sh
mise plugins install javy https://github.com/AlexRiedler/mise-javy.git
mise install javy@latest
```

Or add Javy to `mise.toml`:

```toml
[tools]
javy = "latest"
```

Install a specific release with:

```sh
mise install javy@9.0.0
```

## Usage

```sh
javy --version
javy build index.js -o index.wasm
```

## Development

```sh
mise run test
mise run lint
```

## License

MIT
