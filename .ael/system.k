import ael
import ael.impl
import ael.ref

ael.Component("cli") {
    uses = [
        ael.Use(ref.component("errors")) { purpose = "Reports a ConfigError raised by any command as a clean exit." }
        ael.Use(ref.component("version")) { purpose = "Wires the --version flag." }
    ]
    title = "CLI entry point"
    statement = "Parses the top-level command line and dispatches to each feature's CLI."
}

ael.Component("errors") {
    title = "Errors"
    statement = "Exception types shared by every feature, such as ConfigError."
}

ael.Component("sgconfig") {
    uses = [
        ael.Use(ref.component("config")) { purpose = "Raises ConfigError for malformed rule files." }
        ael.Use(ref.component("errors")) { purpose = "Raises ConfigError for malformed rule files." }
    ]
    title = "ast-grep config"
    statement = "Reads and lists the ast-grep rule files that lint and packs both look up checks in."
}

ael.Component("utils") {
    title = "Utilities"
    statement = "Leaf helpers for files, settings and timing, shared by every other package."
    forbids = [
        ael.Forbid(ref.component(c)) { reason = "Utils sit at the bottom of the package (import-linter contract)." }
        for c in ["cli", "errors", "sgconfig", "config", "config_cli", "engine", "hook", "init", "lint", "packs", "version"]
    ]
}

ael.Component("engine") {
    uses = [
        ael.Use(ref.component("utils")) { purpose = "Reads settings and file helpers." }
    ]
    title = "Engine"
    statement = "Runs the ast-grep binary and turns its output into findings and SARIF."
    forbids = [
        ael.Forbid(ref.component(c)) { reason = "The engine depends only on utils within rulepack (import-linter contract), so it stays reusable by any front end." }
        for c in ["cli", "errors", "sgconfig", "config", "config_cli", "hook", "init", "lint", "packs", "version"]
    ]
}

ael.Component("config") {
    uses = [
        ael.Use(ref.component("errors")) { purpose = "Raises ConfigError for invalid settings." }
    ]
    title = "Config"
    statement = "Finds and parses .rulepack.toml and resolves each setting with its origin."
    forbids = [
        ael.Forbid(ref.component(c)) { reason = "Config is read by lint, packs and engine callers, so it cannot import them (import-linter contract)." }
        for c in ["engine", "lint", "packs"]
    ]
}

ael.Component("config_cli") {
    uses = [
        ael.Use(ref.component("config")) { purpose = "Prints the resolved settings." }
        ael.Use(ref.component("lint")) { purpose = "Lists the rules that project lint resolves for --rules." }
    ]
    title = "Config command"
    statement = "`rulepack config`: prints the resolved settings and, with --rules, the rules project lint resolves."
}

ael.Component("hook") {
    uses = [
        ael.Use(ref.component("config")) { purpose = "Resolves the project settings for the edited files." }
        ael.Use(ref.component("engine")) { purpose = "Reads the findings it reports to the agent." }
        ael.Use(ref.component("errors")) { purpose = "Reports a ConfigError to the agent." }
        ael.Use(ref.component("lint")) { purpose = "Checks the edited files the way lint does." }
        ael.Use(ref.component("utils")) { purpose = "Reads settings and writes files atomically." }
    ]
    title = "Hook"
    statement = "`rulepack hook`: checks files an agent edits from a coding-agent hook payload."
}

ael.Component("init") {
    uses = [
        ael.Use(ref.component("config")) { purpose = "Finds the project root and config file name." }
        ael.Use(ref.component("lint")) { purpose = "Runs the first lint after writing the config." }
        ael.Use(ref.component("packs")) { purpose = "Selects and locks the starter packs." }
        ael.Use(ref.component("utils")) { purpose = "Writes files atomically." }
    ]
    title = "Init"
    statement = "`rulepack init`: plans and writes a starter .rulepack.toml and its templates."
}

ael.Component("lint") {
    uses = [
        ael.Use(ref.component("config")) { purpose = "Reads the resolved settings." }
        ael.Use(ref.component("engine")) { purpose = "Runs ast-grep and reports findings." }
        ael.Use(ref.component("errors")) { purpose = "Raises ConfigError." }
        ael.Use(ref.component("packs")) { purpose = "Builds the selected packs it merges into one config." }
        ael.Use(ref.component("sgconfig")) { purpose = "Looks up checks in rule files." }
        ael.Use(ref.component("utils")) { purpose = "Reads settings, files and timing helpers." }
    ]
    title = "Lint"
    statement = "`rulepack lint` and `rulepack test`: merges the selected packs into one ast-grep config, runs it and reports the verdict."
}

ael.Component("packs") {
    uses = [
        ael.Use(ref.component("config")) { purpose = "Reads and edits the pack selection and sources." }
        ael.Use(ref.component("errors")) { purpose = "Raises ConfigError for packs a source cannot build." }
        ael.Use(ref.component("sgconfig")) { purpose = "Looks up checks in a source's rule files." }
        ael.Use(ref.component("utils")) { purpose = "Writes the lock and config atomically." }
    ]
    title = "Packs"
    statement = "`rulepack packs`: fetches, locks, selects and builds rule packs from their sources."
}

ael.Component("version") {
    title = "Version"
    statement = "`rulepack --version`: prints the installed version."
}

ael.Component("scripts") {
    uses = [
        ael.Use(ref.component("engine")) { purpose = "Profiles ast-grep runs." }
        ael.Use(ref.component("utils")) { purpose = "Reuses timing helpers." }
    ]
    title = "Maintainer scripts"
    statement = "CI-only scripts that profile lint latency and report regressions; never shipped in the wheel."
}

impl.Bind(ref.component("cli")) {
    owns = [impl.glob("rulepack/__init__.py"), impl.glob("rulepack/__main__.py"), impl.glob("rulepack/cli.py")]
}

impl.Bind(ref.component("errors")) {
    owns = [impl.glob("rulepack/errors.py")]
}

impl.Bind(ref.component("sgconfig")) {
    owns = [impl.glob("rulepack/sgconfig.py")]
}

impl.Bind(ref.component("utils")) {
    owns = [impl.glob("rulepack/utils/**")]
}

impl.Bind(ref.component("engine")) {
    owns = [impl.glob("rulepack/engine/**")]
}

impl.Bind(ref.component("config")) {
    owns = [impl.glob("rulepack/config/__init__.py"), impl.glob("rulepack/config/project_paths.py"), impl.glob("rulepack/config/resolve.py"), impl.glob("rulepack/config/settings.py")]
}

impl.Bind(ref.component("config_cli")) {
    owns = [impl.glob("rulepack/config/cli.py")]
}

impl.Bind(ref.component("hook")) {
    owns = [impl.glob("rulepack/hook/**")]
}

impl.Bind(ref.component("init")) {
    owns = [impl.glob("rulepack/init/**")]
}

impl.Bind(ref.component("lint")) {
    owns = [impl.glob("rulepack/lint/**")]
}

impl.Bind(ref.component("packs")) {
    owns = [impl.glob("rulepack/packs/**")]
}

impl.Bind(ref.component("version")) {
    owns = [impl.glob("rulepack/version/**")]
}

impl.Bind(ref.component("scripts")) {
    owns = [impl.glob("scripts/**")]
}

ael.Operation(ref.component("packs"), "load_packs") {
    title = "Load packs"
    statement = "Builds the selected packs at the given pins, fetching any locked commit the cache lacks."
    effects = ["io", "blocking"]
    post = ["Every returned pack lists only checks its source defines, each once."]
    errors = { ConfigError = "A selected pack is missing from its source, names an unknown source, or lists a missing or duplicate check; nothing is written." }
    preserves = [ref.invariant("selection_refused_like_lint")]
}

ael.Invariant("selection_refused_like_lint") {
    category = "safety"
    title = "Selections are refused like lint refuses them"
    statement = "Every command that changes a pack selection or pin (add, upgrade, update and their previews) builds the proposed packs through packs::load_packs, so it refuses exactly the selections lint refuses, with lint's message, before writing the config or lock."
    scope = [ref.component("packs"), ref.component("lint")]
}

ael.Decision("build_packs_in_one_place") {
    title = "Build packs in one place"
    statement = "Selected packs are built only through load_packs or the build_pack helper it uses."
    rationale = "A second build loop drifted from the first: validate_pack_selection skipped checks that lint enforces (#247), and add, upgrade and update each refused a different set of broken selections until #252 routed them all through load_packs."
    governs = [ref.component("packs").operation("load_packs"), ref.invariant("selection_refused_like_lint")]
    motivated_by = [ref.invariant("selection_refused_like_lint")]
    rejected_alternatives = {
        per_command_build_loop = "Each command's own loop over build_pack accepted selections that lint then refused (#247, #252)."
        name_only_validation = "Checking only that a pack name exists in packs.toml let a pack that lists a missing check through until lint failed (#247)."
    }
}

impl.Bind(ref.component("packs").operation("load_packs")) {
    code = [impl.symbol("load_packs")]
}

impl.Bind(ref.invariant("selection_refused_like_lint")) {
    verified_by = [impl.symbol("test_add_preserves_files_when_the_source_cannot_build_the_pack")]
}
