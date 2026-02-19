local jdtls = require('jdtls')

-- ==========================================================
-- 1. Calcolo Percorsi (Versione Robusta senza API Mason)
-- ==========================================================

-- Ottieni il percorso standard dove Mason installa i pacchetti
local mason_path = vim.fn.stdpath("data") .. "/mason"
local jdtls_path = mason_path .. "/packages/jdtls"

-- Cerchiamo il launcher JAR (il cuore di Eclipse)
local launcher_jar = vim.fn.glob(jdtls_path .. "/plugins/org.eclipse.equinox.launcher_*.jar")

if launcher_jar == "" then
    vim.notify("JDTLS non trovato! Assicurati di averlo installato con :MasonInstall jdtls", vim.log.levels.WARN)
    return
end

-- Determina il sistema operativo
local system_os = vim.loop.os_uname().sysname
local config_dir = ""
if system_os == "Linux" then
    config_dir = "config_linux"
elseif system_os == "Darwin" then
    config_dir = "config_mac"
else
    config_dir = "config_win"
end

local config_path = jdtls_path .. "/" .. config_dir

-- ==========================================================
-- 2. Configurazione Workspace
-- ==========================================================
local home = os.getenv("HOME")
local project_name = vim.fn.fnamemodify(vim.fn.getcwd(), ":p:h:t")
local workspace_dir = home .. "/.cache/jdtls-workspace/" .. project_name

-- ==========================================================
-- 3. Configurazione Server
-- ==========================================================
local config = {
    cmd = {
        "java",
        "-Declipse.application=org.eclipse.jdt.ls.core.id1",
        "-Dosgi.bundles.defaultStartLevel=4",
        "-Declipse.product=org.eclipse.jdt.ls.core.product",
        "-Dlog.protocol=true",
        "-Dlog.level=ALL",
        "-Xmx1g",
        "--add-modules=ALL-SYSTEM",
        "--add-opens", "java.base/java.util=ALL-UNNAMED",
        "--add-opens", "java.base/java.lang=ALL-UNNAMED",
        
        "-jar", launcher_jar,
        "-configuration", config_path,
        "-data", workspace_dir
    },

    root_dir = require('jdtls.setup').find_root({'.git', 'mvnw', 'gradlew', 'pom.xml', 'build.gradle'}),

    settings = {
        java = {
            signatureHelp = { enabled = true },
            contentProvider = { preferred = "fernflower" },
            
            -- =====================================================
            -- AGGIUNTO: Configurazione Runtimes per Javadoc (K)
            -- =====================================================
            configuration = {
                runtimes = {
                    {
                        name = "JavaSE-25",
                        path = "/Library/Java/JavaVirtualMachines/jdk-25.jdk/Contents/Home", 
                        default = true,
                    },
                }
            },

            completion = {
                favoriteStaticMembers = {
                    "org.hamcrest.MatcherAssert.assertThat",
                    "org.hamcrest.Matchers.*",
                    "org.hamcrest.CoreMatchers.*",
                    "org.junit.jupiter.api.Assertions.*",
                    "java.util.Objects.requireNonNull",
                    "java.util.Objects.requireNonNullElse",
                    "org.mockito.Mockito.*"
                },
                importOrder = { "java", "javax", "com", "org" }
            }
        }
    },

    -- Attach e Keymaps
    on_attach = function(client, bufnr)
        local opts = { buffer = bufnr }
        
        -- Mappature standard LSP
        vim.keymap.set("n", "K", vim.lsp.buf.hover, opts)
        vim.keymap.set("n", "<leader>gd", vim.lsp.buf.definition, opts)
        vim.keymap.set("n", "<leader>gr", vim.lsp.buf.references, opts)
        vim.keymap.set("n", "<leader>ca", vim.lsp.buf.code_action, opts)
        vim.keymap.set("n", "<leader>rn", vim.lsp.buf.rename, opts)
        
        -- Mappature specifiche Java
        vim.keymap.set("n", "<leader>jv", require('jdtls').extract_variable, opts)
        vim.keymap.set("n", "<leader>jc", require('jdtls').extract_constant, opts)
        
        -- Code Lens
        vim.lsp.codelens.refresh()
    end
}

-- Avvia il server
require('jdtls').start_or_attach(config)
