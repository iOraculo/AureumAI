using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.Drawing;
using System.IO;
using System.Net;
using System.Net.Sockets;
using System.Reflection;
using System.Text;
using System.Threading;
using System.Web.Script.Serialization;
using System.Windows.Forms;

[assembly: AssemblyTitle("AureumAI")]
[assembly: AssemblyDescription("AureumAI — Instalador e Configurador Oficial para Ragnarok Online (PT-BR)")]
[assembly: AssemblyProduct("AureumAI")]
[assembly: AssemblyVersion("3.1.1.0")]
[assembly: AssemblyFileVersion("3.1.1.0")]

namespace AureumAI
{
    internal static class Program
    {
        [STAThread]
        private static void Main()
        {
            Application.EnableVisualStyles();
            Application.SetCompatibleTextRenderingDefault(false);

            try
            {
                AureumApp app = new AureumApp();
                if (!app.Initialize())
                {
                    return;
                }
                Application.Run(app);
            }
            catch (Exception ex)
            {
                MessageBox.Show(
                    "Nao foi possivel iniciar o AureumAI:\n\n" + ex.Message,
                    "AureumAI",
                    MessageBoxButtons.OK,
                    MessageBoxIcon.Error
                );
            }
        }
    }

    internal sealed class AureumApp : ApplicationContext
    {
        private const int PreferredPort = 47891;
        private const string AppVersion = "3.1.1";

        private static readonly UTF8Encoding Utf8NoBom = new UTF8Encoding(false);
        private static readonly string[] AllowedLuaFiles = new string[]
        {
            "H_Config.lua",
            "H_Tactics.lua",
            "M_Config.lua",
            "M_Tactics.lua"
        };
        private static readonly string[] ConfigLuaFiles = new string[]
        {
            "H_Config.lua",
            "H_Tactics.lua",
            "M_Config.lua",
            "M_Tactics.lua"
        };
        private static readonly string[] AzzyBaseFiles = new string[]
        {
            "AI.lua",
            "Const_.lua",
            "AzzyUtil.lua",
            "Defaults.lua",
            "H_SkillList.lua"
        };
        private static readonly string[] AzzyMercBaseFiles = new string[]
        {
            "AI_M.lua",
            "M_SkillList.lua"
        };

        private readonly object _stateLock = new object();
        private readonly JavaScriptSerializer _json = new JavaScriptSerializer();

        private string _exePath;
        private string _baseDir;
        private string _appDir;
        private string _uiDir;
        private string _assetsDir;
        private string _sourceUserAiDir;
        private string _sourcePresetsDir;
        private string _settingsFile;

        private string _roDir = "";
        private string _userAiDir = "";

        private int _port;
        private string _baseUrl;
        private HttpListener _listener;
        private Thread _serverThread;
        private volatile bool _running;

        private Form _uiHostForm;
        private NotifyIcon _trayIcon;
        private ToolStripMenuItem _openFolderMenuItem;

        public bool Initialize()
        {
            _json.MaxJsonLength = 16 * 1024 * 1024;
            _exePath = Application.ExecutablePath;
            _baseDir = Path.GetDirectoryName(_exePath);

            ResolveAppPaths();

            // Se ja existir uma instancia do AureumAI rodando para esta mesma pasta, apenas abre o navegador
            if (TryReuseExistingInstance(PreferredPort))
            {
                OpenBrowser("http://localhost:" + PreferredPort + "/");
                return false;
            }

            LoadSettings();

            // Se ainda nao tiver pasta configurada, tenta detectar se o proprio exe esta dentro do RO
            if (string.IsNullOrEmpty(_userAiDir))
            {
                string autoRo = TryAutoDetectInstalledRoDir();
                if (!string.IsNullOrEmpty(autoRo))
                {
                    ApplyRoDir(autoRo, true);
                }
            }

            // Form oculto apenas para fornecer um SynchronizationContext/Invoke STA confiavel para o FolderBrowserDialog
            _uiHostForm = new Form();
            _uiHostForm.ShowInTaskbar = false;
            _uiHostForm.WindowState = FormWindowState.Minimized;
            _uiHostForm.FormBorderStyle = FormBorderStyle.FixedToolWindow;
            _uiHostForm.Opacity = 0;
            _uiHostForm.Size = new Size(1, 1);
            IntPtr ensureHandle = _uiHostForm.Handle;
            if (ensureHandle == IntPtr.Zero)
            {
                throw new InvalidOperationException("Falha ao inicializar janela de suporte STA.");
            }

            StartHttpServer();
            SetupTrayIcon();
            OpenBrowser(_baseUrl);
            return true;
        }

        private void ResolveAppPaths()
        {
            string bundledApp = Path.Combine(_baseDir, "app");
            if (Directory.Exists(bundledApp) && File.Exists(Path.Combine(Path.Combine(bundledApp, "ui"), "index.html")))
            {
                _appDir = bundledApp;
                _uiDir = Path.Combine(_appDir, "ui");
                _assetsDir = Path.Combine(_uiDir, "assets");
                _sourceUserAiDir = Path.Combine(_appDir, "USER_AI");
                _sourcePresetsDir = Path.Combine(_appDir, "presets");
            }
            else
            {
                // Modo desenvolvimento (rodando direto do repositorio)
                string repoRoot = _baseDir;
                if (!Directory.Exists(Path.Combine(repoRoot, "USER_AI")))
                {
                    DirectoryInfo parent = Directory.GetParent(repoRoot);
                    if (parent != null && Directory.Exists(Path.Combine(parent.FullName, "USER_AI")))
                    {
                        repoRoot = parent.FullName;
                    }
                }
                _appDir = repoRoot;
                _uiDir = Path.Combine(repoRoot, "docs");
                _assetsDir = Path.Combine(_uiDir, "assets");
                _sourceUserAiDir = Path.Combine(repoRoot, "USER_AI");
                _sourcePresetsDir = Path.Combine(repoRoot, "presets");
            }

            _settingsFile = Path.Combine(_appDir, "settings.json");

            if (!File.Exists(Path.Combine(_uiDir, "index.html")))
            {
                throw new FileNotFoundException(
                    "Arquivo da interface nao encontrado em: " + Path.Combine(_uiDir, "index.html") +
                    "\nExtraia a pasta completa do ZIP (incluindo a pasta 'app') antes de abrir o AureumAI.exe."
                );
            }
        }

        private bool TryReuseExistingInstance(int port)
        {
            try
            {
                HttpWebRequest req = (HttpWebRequest)WebRequest.Create("http://localhost:" + port + "/api/info");
                req.Timeout = 700;
                req.ReadWriteTimeout = 700;
                using (HttpWebResponse resp = (HttpWebResponse)req.GetResponse())
                using (StreamReader sr = new StreamReader(resp.GetResponseStream(), Utf8NoBom))
                {
                    string body = sr.ReadToEnd();
                    Dictionary<string, object> info = _json.Deserialize<Dictionary<string, object>>(body);
                    if (info != null && info.ContainsKey("ok") && Convert.ToBoolean(info["ok"]))
                    {
                        if (info.ContainsKey("appDir") && info["appDir"] != null)
                        {
                            string otherAppDir = NormalizePath(Convert.ToString(info["appDir"]));
                            string myAppDir = NormalizePath(_appDir);
                            return string.Equals(otherAppDir, myAppDir, StringComparison.OrdinalIgnoreCase);
                        }
                    }
                }
            }
            catch
            {
                // Nenhuma instancia ativa nesta porta
            }
            return false;
        }

        private void SetupTrayIcon()
        {
            Icon appIcon = null;
            try
            {
                appIcon = Icon.ExtractAssociatedIcon(_exePath);
            }
            catch
            {
            }
            if (appIcon == null)
            {
                string icoPath = Path.Combine(_assetsDir, "aureumai.ico");
                if (File.Exists(icoPath))
                {
                    try { appIcon = new Icon(icoPath); } catch { }
                }
            }
            if (appIcon == null)
            {
                appIcon = SystemIcons.Application;
            }

            ContextMenuStrip menu = new ContextMenuStrip();

            ToolStripMenuItem openUiItem = new ToolStripMenuItem("Abrir Configurador AureumAI");
            openUiItem.Font = new Font(openUiItem.Font, FontStyle.Bold);
            openUiItem.Click += delegate { OpenBrowser(_baseUrl); };
            menu.Items.Add(openUiItem);

            _openFolderMenuItem = new ToolStripMenuItem("Abrir pasta AI\\USER_AI");
            _openFolderMenuItem.Click += delegate { OpenTargetFolderInExplorer(); };
            menu.Items.Add(_openFolderMenuItem);

            ToolStripMenuItem shortcutItem = new ToolStripMenuItem("Criar atalho na Area de Trabalho");
            shortcutItem.Click += delegate
            {
                string err;
                if (CreateDesktopShortcut(out err))
                {
                    ShowBalloon("Atalho criado", "Atalho do AureumAI criado na Area de Trabalho.");
                }
                else
                {
                    ShowBalloon("Aviso", "Nao foi possivel criar o atalho: " + err);
                }
            };
            menu.Items.Add(shortcutItem);

            menu.Items.Add(new ToolStripSeparator());

            ToolStripMenuItem exitItem = new ToolStripMenuItem("Sair do AureumAI");
            exitItem.Click += delegate { ShutdownApp(); };
            menu.Items.Add(exitItem);

            _trayIcon = new NotifyIcon();
            _trayIcon.Icon = appIcon;
            _trayIcon.Text = "AureumAI v" + AppVersion + " (duplo clique para abrir)";
            _trayIcon.ContextMenuStrip = menu;
            _trayIcon.Visible = true;
            _trayIcon.DoubleClick += delegate { OpenBrowser(_baseUrl); };

            UpdateTrayMenuState();
        }

        private void UpdateTrayMenuState()
        {
            if (_openFolderMenuItem == null) return;
            Action update = delegate
            {
                string target = GetCurrentUserAiDir();
                _openFolderMenuItem.Enabled = !string.IsNullOrEmpty(target) && Directory.Exists(target);
            };
            if (_uiHostForm != null && _uiHostForm.InvokeRequired)
            {
                try { _uiHostForm.BeginInvoke(update); } catch { }
            }
            else
            {
                update();
            }
        }

        private void ShowBalloon(string title, string text)
        {
            if (_trayIcon == null) return;
            Action show = delegate
            {
                try
                {
                    _trayIcon.BalloonTipTitle = title;
                    _trayIcon.BalloonTipText = text;
                    _trayIcon.ShowBalloonTip(2500);
                }
                catch { }
            };
            if (_uiHostForm != null && _uiHostForm.InvokeRequired)
            {
                try { _uiHostForm.BeginInvoke(show); } catch { }
            }
            else
            {
                show();
            }
        }

        private void StartHttpServer()
        {
            _port = GetPreferredOrFreePort(PreferredPort);
            _baseUrl = "http://localhost:" + _port + "/";

            _listener = new HttpListener();
            _listener.Prefixes.Add(_baseUrl);
            try
            {
                _listener.Start();
            }
            catch
            {
                // Se falhar na porta preferencial por corrida, tenta porta livre efemera
                _port = GetFreePort();
                _baseUrl = "http://localhost:" + _port + "/";
                _listener = new HttpListener();
                _listener.Prefixes.Add(_baseUrl);
                _listener.Start();
            }

            _running = true;
            _serverThread = new Thread(ServerLoop);
            _serverThread.IsBackground = true;
            _serverThread.Start();
        }

        private static int GetFreePort()
        {
            TcpListener probe = new TcpListener(IPAddress.Loopback, 0);
            probe.Start();
            int p = ((IPEndPoint)probe.LocalEndpoint).Port;
            probe.Stop();
            return p;
        }

        private static int GetPreferredOrFreePort(int preferred)
        {
            try
            {
                TcpListener probe = new TcpListener(IPAddress.Loopback, preferred);
                probe.Start();
                probe.Stop();
                return preferred;
            }
            catch
            {
                return GetFreePort();
            }
        }

        private void ServerLoop()
        {
            while (_running && _listener != null && _listener.IsListening)
            {
                try
                {
                    HttpListenerContext ctx = _listener.GetContext();
                    ThreadPool.QueueUserWorkItem(delegate { HandleRequest(ctx); });
                }
                catch (HttpListenerException)
                {
                    break;
                }
                catch (ObjectDisposedException)
                {
                    break;
                }
                catch
                {
                    // Continua atendendo proximas requisicoes
                }
            }
        }

        private void HandleRequest(HttpListenerContext ctx)
        {
            HttpListenerRequest req = ctx.Request;
            HttpListenerResponse res = ctx.Response;
            try
            {
                string method = (req.HttpMethod ?? "GET").ToUpperInvariant();
                string path = req.Url != null ? req.Url.AbsolutePath : "/";

                res.Headers["Cache-Control"] = "no-store, no-cache, must-revalidate";

                if (method == "OPTIONS")
                {
                    res.StatusCode = 204;
                    res.Close();
                    return;
                }

                if (method == "GET" && (path == "/" || path == "/index.html" || path == "/AureumAIConfig.html"))
                {
                    string htmlPath = Path.Combine(_uiDir, "index.html");
                    byte[] bytes = File.ReadAllBytes(htmlPath);
                    WriteBytes(res, 200, "text/html; charset=utf-8", bytes);
                    return;
                }

                if (method == "GET" && path == "/favicon.ico")
                {
                    string icoPath = Path.Combine(_assetsDir, "aureumai.ico");
                    if (File.Exists(icoPath))
                    {
                        res.Headers["Cache-Control"] = "public, max-age=86400";
                        WriteBytes(res, 200, "image/x-icon", File.ReadAllBytes(icoPath));
                        return;
                    }
                    res.StatusCode = 404;
                    res.Close();
                    return;
                }

                if (method == "GET" && path.StartsWith("/assets/", StringComparison.OrdinalIgnoreCase))
                {
                    string relName = path.Substring("/assets/".Length);
                    if (string.IsNullOrEmpty(relName) || relName.Contains("..") || relName.Contains("/") || relName.Contains("\\"))
                    {
                        res.StatusCode = 403;
                        res.Close();
                        return;
                    }
                    string assetPath = Path.Combine(_assetsDir, relName);
                    if (File.Exists(assetPath))
                    {
                        res.Headers["Cache-Control"] = "public, max-age=86400";
                        WriteBytes(res, 200, GetMimeType(assetPath), File.ReadAllBytes(assetPath));
                        return;
                    }
                    res.StatusCode = 404;
                    res.Close();
                    return;
                }

                if (method == "GET" && path == "/api/info")
                {
                    WriteJson(res, 200, BuildInfoPayload());
                    return;
                }

                if (method == "POST" && path == "/api/browse-folder")
                {
                    string picked = BrowseFolderOnUiThread();
                    Dictionary<string, object> payload = BuildInfoPayload();
                    if (string.IsNullOrEmpty(picked))
                    {
                        payload["cancelled"] = true;
                        WriteJson(res, 200, payload);
                        return;
                    }
                    ApplyRoDir(picked, true);
                    payload = BuildInfoPayload();
                    payload["cancelled"] = false;
                    WriteJson(res, 200, payload);
                    return;
                }

                if (method == "POST" && path == "/api/select-folder")
                {
                    string bodyText = ReadBodyText(req);
                    Dictionary<string, object> input = ParseJsonObject(bodyText);
                    string candidate = input.ContainsKey("roDir") ? Convert.ToString(input["roDir"]) : "";
                    candidate = (candidate ?? "").Trim();
                    if (string.IsNullOrEmpty(candidate) || !Directory.Exists(candidate))
                    {
                        WriteError(res, 400, "Pasta nao encontrada no computador.");
                        return;
                    }
                    ApplyRoDir(candidate, true);
                    WriteJson(res, 200, BuildInfoPayload());
                    return;
                }

                if (method == "POST" && path == "/api/install")
                {
                    string bodyText = ReadBodyText(req);
                    Dictionary<string, object> input = ParseJsonObject(bodyText);
                    string reqRoDir = input.ContainsKey("roDir") && input["roDir"] != null ? Convert.ToString(input["roDir"]).Trim() : "";
                    bool overwriteConfig = input.ContainsKey("overwriteConfig") && input["overwriteConfig"] != null && Convert.ToBoolean(input["overwriteConfig"]);

                    if (!string.IsNullOrEmpty(reqRoDir))
                    {
                        if (!Directory.Exists(reqRoDir))
                        {
                            WriteError(res, 400, "Pasta do Ragnarok nao encontrada: " + reqRoDir);
                            return;
                        }
                        ApplyRoDir(reqRoDir, true);
                    }

                    Dictionary<string, object> installResult = PerformInstall(overwriteConfig);
                    int statusCode = (installResult.ContainsKey("ok") && Convert.ToBoolean(installResult["ok"])) ? 200 : 400;
                    WriteJson(res, statusCode, installResult);
                    return;
                }

                if (method == "GET" && path == "/api/profiles")
                {
                    byte[] raw = ReadProfilesJsonBytes();
                    WriteBytes(res, 200, "application/json; charset=utf-8", raw);
                    return;
                }

                if (method == "POST" && path == "/api/profiles")
                {
                    byte[] bodyBytes = ReadBodyBytes(req);
                    if (SaveProfilesJsonBytes(bodyBytes))
                    {
                        Dictionary<string, object> ok = new Dictionary<string, object>();
                        ok["ok"] = true;
                        ok["file"] = "AureumAI_Profiles.json";
                        ok["bytes"] = bodyBytes.Length;
                        WriteJson(res, 200, ok);
                    }
                    else
                    {
                        WriteError(res, 400, "JSON de perfis invalido.");
                    }
                    return;
                }

                if (method == "POST" && path == "/api/save-file")
                {
                    string fileName = req.QueryString["name"];
                    if (string.IsNullOrEmpty(fileName) || !IsAllowedLuaFile(fileName))
                    {
                        WriteError(res, 400, "Arquivo nao permitido.");
                        return;
                    }

                    string targetDir = GetCurrentUserAiDir();
                    if (string.IsNullOrEmpty(targetDir))
                    {
                        WriteError(res, 400, "Selecione primeiro a pasta do seu Ragnarok Online na barra superior.");
                        return;
                    }

                    if (!Directory.Exists(targetDir))
                    {
                        Directory.CreateDirectory(targetDir);
                    }

                    byte[] bodyBytes = ReadBodyBytes(req);
                    if (bodyBytes.Length == 0)
                    {
                        WriteError(res, 400, "Conteudo vazio recebido.");
                        return;
                    }

                    string dest = Path.Combine(targetDir, fileName);
                    WriteFileAtomic(dest, bodyBytes);

                    Dictionary<string, object> saved = new Dictionary<string, object>();
                    saved["ok"] = true;
                    saved["file"] = fileName;
                    saved["path"] = dest;
                    saved["bytes"] = bodyBytes.Length;
                    WriteJson(res, 200, saved);
                    return;
                }

                if (method == "POST" && path == "/api/open-folder")
                {
                    bool opened = OpenTargetFolderInExplorer();
                    Dictionary<string, object> resp = new Dictionary<string, object>();
                    resp["ok"] = opened;
                    WriteJson(res, opened ? 200 : 400, resp);
                    return;
                }

                if (method == "POST" && path == "/api/create-shortcut")
                {
                    string err;
                    bool created = CreateDesktopShortcut(out err);
                    Dictionary<string, object> resp = new Dictionary<string, object>();
                    resp["ok"] = created;
                    if (!created) resp["error"] = err;
                    WriteJson(res, created ? 200 : 500, resp);
                    return;
                }

                if (method == "POST" && path == "/api/shutdown")
                {
                    Dictionary<string, object> resp = new Dictionary<string, object>();
                    resp["ok"] = true;
                    WriteJson(res, 200, resp);
                    ThreadPool.QueueUserWorkItem(delegate
                    {
                        Thread.Sleep(250);
                        ShutdownApp();
                    });
                    return;
                }

                res.StatusCode = 404;
                res.Close();
            }
            catch (Exception ex)
            {
                try
                {
                    WriteError(res, 500, ex.Message);
                }
                catch { }
            }
        }

        private Dictionary<string, object> BuildInfoPayload()
        {
            string roDir;
            string userAiDir;
            lock (_stateLock)
            {
                roDir = _roDir;
                userAiDir = _userAiDir;
            }

            List<string> missingBase = new List<string>();
            List<string> missingMercBase = new List<string>();
            bool installed = false;
            bool hasAureumEngine = false;
            string installedEngineVersion = "";
            bool userAiExists = !string.IsNullOrEmpty(userAiDir) && Directory.Exists(userAiDir);

            if (userAiExists)
            {
                for (int i = 0; i < AzzyBaseFiles.Length; i++)
                {
                    if (!File.Exists(Path.Combine(userAiDir, AzzyBaseFiles[i])))
                    {
                        missingBase.Add(AzzyBaseFiles[i]);
                    }
                }
                for (int i = 0; i < AzzyMercBaseFiles.Length; i++)
                {
                    if (!File.Exists(Path.Combine(userAiDir, AzzyMercBaseFiles[i])))
                    {
                        missingMercBase.Add(AzzyMercBaseFiles[i]);
                    }
                }
                string aiMain = Path.Combine(userAiDir, "AI_main.lua");
                string hExtra = Path.Combine(userAiDir, "H_Extra.lua");
                if (File.Exists(aiMain) && File.Exists(hExtra))
                {
                    try
                    {
                        string sample = File.ReadAllText(hExtra, Utf8NoBom);
                        hasAureumEngine = sample.IndexOf("Aureum", StringComparison.OrdinalIgnoreCase) >= 0;
                    }
                    catch { }
                    try
                    {
                        using (StreamReader sr = new StreamReader(aiMain, Utf8NoBom))
                        {
                            for (int lineIdx = 0; lineIdx < 12; lineIdx++)
                            {
                                string line = sr.ReadLine();
                                if (line == null) break;
                                const string marker = "AureumAI-Engine-Version:";
                                int pos = line.IndexOf(marker, StringComparison.OrdinalIgnoreCase);
                                if (pos >= 0)
                                {
                                    installedEngineVersion = line.Substring(pos + marker.Length).Trim();
                                    break;
                                }
                            }
                        }
                    }
                    catch { }
                }
                installed = hasAureumEngine;
            }

            bool engineOutdated = installed && !string.Equals(installedEngineVersion, AppVersion, StringComparison.OrdinalIgnoreCase);

            Dictionary<string, object> info = new Dictionary<string, object>();
            info["ok"] = true;
            info["nativeApp"] = true;
            info["version"] = AppVersion;
            info["appDir"] = _appDir;
            info["roDir"] = roDir;
            info["dir"] = userAiDir;
            info["userAiExists"] = userAiExists;
            info["installed"] = installed;
            info["installedEngineVersion"] = installedEngineVersion;
            info["engineOutdated"] = engineOutdated;
            info["azzyOk"] = userAiExists && missingBase.Count == 0;
            info["missingBase"] = missingBase;
            info["missingMercBase"] = missingMercBase;
            info["profilesSupported"] = true;
            info["port"] = _port;
            info["detectedCandidates"] = DetectRoCandidates();
            return info;
        }

        private Dictionary<string, object> PerformInstall(bool overwriteConfig)
        {
            string roDir;
            string userAiDir;
            lock (_stateLock)
            {
                roDir = _roDir;
                userAiDir = _userAiDir;
            }

            if (string.IsNullOrEmpty(roDir) || string.IsNullOrEmpty(userAiDir))
            {
                Dictionary<string, object> err = new Dictionary<string, object>();
                err["ok"] = false;
                err["error"] = "Selecione primeiro a pasta do seu Ragnarok Online.";
                return err;
            }

            if (!Directory.Exists(_sourceUserAiDir))
            {
                Dictionary<string, object> err = new Dictionary<string, object>();
                err["ok"] = false;
                err["error"] = "Pasta interna app\\USER_AI nao encontrada.";
                return err;
            }

            string aiDir = Path.GetDirectoryName(userAiDir);
            string backupDir = "";

            if (Directory.Exists(userAiDir))
            {
                string[] existing = Directory.GetFiles(userAiDir);
                if (existing.Length > 0)
                {
                    string stamp = DateTime.Now.ToString("yyyyMMdd_HHmmss");
                    backupDir = Path.Combine(aiDir, "USER_AI_backup_" + stamp);
                    CopyDirectoryRecursive(userAiDir, backupDir);
                }
            }
            else
            {
                Directory.CreateDirectory(userAiDir);
            }

            List<string> copiedFiles = new List<string>();
            string[] srcFiles = Directory.GetFiles(_sourceUserAiDir);
            for (int i = 0; i < srcFiles.Length; i++)
            {
                string src = srcFiles[i];
                string fileName = Path.GetFileName(src);
                string dst = Path.Combine(userAiDir, fileName);

                // Preserva configuracoes do usuario ao atualizar, a menos que overwriteConfig seja true
                if (!overwriteConfig && IsConfigLuaFile(fileName) && File.Exists(dst))
                {
                    continue;
                }

                ClearReadOnly(dst);
                File.Copy(src, dst, true);
                copiedFiles.Add(fileName);
            }

            // Copia pacotes de taticas para AI\USER_AI\taticas
            string srcTaticas = Path.Combine(_sourcePresetsDir, "taticas");
            if (Directory.Exists(srcTaticas))
            {
                string dstTaticas = Path.Combine(userAiDir, "taticas");
                if (!Directory.Exists(dstTaticas))
                {
                    Directory.CreateDirectory(dstTaticas);
                }
                string[] tactFiles = Directory.GetFiles(srcTaticas, "*.lua");
                for (int i = 0; i < tactFiles.Length; i++)
                {
                    string dst = Path.Combine(dstTaticas, Path.GetFileName(tactFiles[i]));
                    ClearReadOnly(dst);
                    File.Copy(tactFiles[i], dst, true);
                }
            }

            // Garante pasta data\ para logs/telemetria
            string dataDir = Path.Combine(userAiDir, "data");
            if (!Directory.Exists(dataDir))
            {
                Directory.CreateDirectory(dataDir);
            }

            // Se houver perfis salvos localmente na pasta app\ e ainda nao em USER_AI\, sincroniza
            string localProfiles = Path.Combine(_appDir, "AureumAI_Profiles.json");
            string userProfiles = Path.Combine(userAiDir, "AureumAI_Profiles.json");
            if (File.Exists(localProfiles) && !File.Exists(userProfiles))
            {
                try { File.Copy(localProfiles, userProfiles, false); } catch { }
            }

            UpdateTrayMenuState();

            Dictionary<string, object> result = BuildInfoPayload();
            result["backupDir"] = backupDir;
            result["copiedFiles"] = copiedFiles;
            return result;
        }

        private string BrowseFolderOnUiThread()
        {
            string selected = "";
            if (_uiHostForm == null) return selected;

            ManualResetEvent done = new ManualResetEvent(false);
            _uiHostForm.BeginInvoke((MethodInvoker)delegate
            {
                Form owner = null;
                try
                {
                    owner = new Form();
                    owner.TopMost = true;
                    owner.ShowInTaskbar = false;
                    owner.StartPosition = FormStartPosition.CenterScreen;
                    owner.Size = new Size(1, 1);
                    owner.Opacity = 0;
                    owner.Show();
                    owner.Activate();

                    using (FolderBrowserDialog dlg = new FolderBrowserDialog())
                    {
                        dlg.Description = "Selecione a pasta principal do seu AureumRO / Ragnarok Online (ex: C:\\Games\\AureumRO)";
                        dlg.ShowNewFolderButton = false;
                        string current = GetCurrentRoDir();
                        if (!string.IsNullOrEmpty(current) && Directory.Exists(current))
                        {
                            dlg.SelectedPath = current;
                        }
                        if (dlg.ShowDialog(owner) == DialogResult.OK && !string.IsNullOrEmpty(dlg.SelectedPath))
                        {
                            selected = dlg.SelectedPath;
                        }
                    }
                }
                catch
                {
                    selected = "";
                }
                finally
                {
                    if (owner != null)
                    {
                        try { owner.Close(); owner.Dispose(); } catch { }
                    }
                    done.Set();
                }
            });

            done.WaitOne();
            done.Dispose();
            return selected;
        }

        private void ApplyRoDir(string pickedPath, bool saveSettings)
        {
            string roDir;
            string userAiDir;
            ResolveRoAndUserAiPaths(pickedPath, out roDir, out userAiDir);

            lock (_stateLock)
            {
                _roDir = roDir;
                _userAiDir = userAiDir;
            }

            if (saveSettings)
            {
                SaveSettings();
            }
            UpdateTrayMenuState();
        }

        private static void ResolveRoAndUserAiPaths(string inputPath, out string roDir, out string userAiDir)
        {
            string full = NormalizePath(inputPath);
            string leaf = Path.GetFileName(full);

            if (string.Equals(leaf, "USER_AI", StringComparison.OrdinalIgnoreCase))
            {
                userAiDir = full;
                DirectoryInfo aiInfo = Directory.GetParent(full);
                DirectoryInfo roInfo = (aiInfo != null) ? Directory.GetParent(aiInfo.FullName) : null;
                roDir = roInfo != null ? NormalizePath(roInfo.FullName) : full;
                return;
            }

            if (string.Equals(leaf, "AI", StringComparison.OrdinalIgnoreCase))
            {
                userAiDir = Path.Combine(full, "USER_AI");
                DirectoryInfo roInfo = Directory.GetParent(full);
                roDir = roInfo != null ? NormalizePath(roInfo.FullName) : full;
                return;
            }

            roDir = full;
            userAiDir = Path.Combine(Path.Combine(full, "AI"), "USER_AI");
        }

        private string GetCurrentRoDir()
        {
            lock (_stateLock) { return _roDir; }
        }

        private string GetCurrentUserAiDir()
        {
            lock (_stateLock) { return _userAiDir; }
        }

        private void LoadSettings()
        {
            try
            {
                if (!File.Exists(_settingsFile)) return;
                string raw = File.ReadAllText(_settingsFile, Utf8NoBom);
                Dictionary<string, object> obj = ParseJsonObject(raw);
                string savedRo = obj.ContainsKey("roDir") && obj["roDir"] != null ? Convert.ToString(obj["roDir"]).Trim() : "";
                if (!string.IsNullOrEmpty(savedRo) && Directory.Exists(savedRo))
                {
                    ApplyRoDir(savedRo, false);
                }
            }
            catch
            {
            }
        }

        private void SaveSettings()
        {
            try
            {
                Dictionary<string, object> obj = new Dictionary<string, object>();
                obj["roDir"] = GetCurrentRoDir();
                obj["userAiDir"] = GetCurrentUserAiDir();
                obj["updatedAt"] = DateTime.UtcNow.ToString("o");
                byte[] bytes = Utf8NoBom.GetBytes(_json.Serialize(obj));
                WriteFileAtomic(_settingsFile, bytes);
            }
            catch
            {
            }
        }

        private List<string> DetectRoCandidates()
        {
            List<string> found = new List<string>();
            HashSet<string> seen = new HashSet<string>(StringComparer.OrdinalIgnoreCase);

            List<string> probes = new List<string>();
            // Checa se o proprio executavel esta dentro de uma pasta de RO
            DirectoryInfo cur = new DirectoryInfo(_baseDir);
            for (int depth = 0; depth < 4 && cur != null; depth++)
            {
                probes.Add(cur.FullName);
                cur = cur.Parent;
            }

            string userProfile = Environment.GetFolderPath(Environment.SpecialFolder.UserProfile);
            string desktop = Environment.GetFolderPath(Environment.SpecialFolder.DesktopDirectory);
            string downloads = Path.Combine(userProfile, "Downloads");

            string[] commonRoots = new string[]
            {
                Path.Combine(desktop, "AureumRO"),
                Path.Combine(downloads, "AureumRO"),
                Path.Combine(userProfile, "AureumRO"),
                @"C:\AureumRO",
                @"C:\Games\AureumRO",
                @"C:\Program Files (x86)\AureumRO",
                @"C:\Program Files\AureumRO",
                @"D:\AureumRO",
                @"D:\Games\AureumRO",
                @"E:\AureumRO",
                @"E:\Games\AureumRO"
            };
            probes.AddRange(commonRoots);

            // Tambem procura subpastas com "Aureum" ou "Ragnarok" na Area de Trabalho e C:\Games
            string[] scanParents = new string[] { desktop, downloads, @"C:\Games", @"D:\Games", @"C:\" };
            for (int i = 0; i < scanParents.Length; i++)
            {
                try
                {
                    if (!Directory.Exists(scanParents[i])) continue;
                    string[] subs = Directory.GetDirectories(scanParents[i]);
                    for (int j = 0; j < subs.Length; j++)
                    {
                        string name = Path.GetFileName(subs[j]);
                        if (name.IndexOf("aureum", StringComparison.OrdinalIgnoreCase) >= 0 ||
                            name.IndexOf("ragnarok", StringComparison.OrdinalIgnoreCase) >= 0)
                        {
                            probes.Add(subs[j]);
                        }
                    }
                }
                catch { }
            }

            for (int i = 0; i < probes.Count; i++)
            {
                string p = probes[i];
                if (string.IsNullOrEmpty(p)) continue;
                try
                {
                    string norm = NormalizePath(p);
                    if (seen.Contains(norm)) continue;
                    if (LooksLikeRoFolder(norm))
                    {
                        seen.Add(norm);
                        found.Add(norm);
                    }
                }
                catch { }
            }

            return found;
        }

        private string TryAutoDetectInstalledRoDir()
        {
            List<string> candidates = DetectRoCandidates();
            if (candidates.Count == 1)
            {
                return candidates[0];
            }
            for (int i = 0; i < candidates.Count; i++)
            {
                string aiMain = Path.Combine(Path.Combine(Path.Combine(candidates[i], "AI"), "USER_AI"), "AI.lua");
                if (File.Exists(aiMain))
                {
                    return candidates[i];
                }
            }
            return "";
        }

        private static bool LooksLikeRoFolder(string dir)
        {
            if (!Directory.Exists(dir)) return false;
            if (Directory.Exists(Path.Combine(dir, "AI"))) return true;
            if (File.Exists(Path.Combine(dir, "data.grf"))) return true;
            if (File.Exists(Path.Combine(dir, "rdata.grf"))) return true;
            if (File.Exists(Path.Combine(dir, "binkw32.dll"))) return true;
            return false;
        }

        private byte[] ReadProfilesJsonBytes()
        {
            string primary = GetProfilesFilePath();
            string fallback = Path.Combine(_appDir, "AureumAI_Profiles.json");
            string[] candidates = new string[] { primary, fallback };

            for (int i = 0; i < candidates.Length; i++)
            {
                string f = candidates[i];
                if (string.IsNullOrEmpty(f) || !File.Exists(f)) continue;
                try
                {
                    string raw = File.ReadAllText(f, Utf8NoBom);
                    if (!string.IsNullOrWhiteSpace(raw))
                    {
                        _json.DeserializeObject(raw);
                        return Utf8NoBom.GetBytes(raw);
                    }
                }
                catch { }
            }
            return Utf8NoBom.GetBytes("{\"version\":1,\"activeProfile\":\"\",\"profiles\":[]}");
        }

        private bool SaveProfilesJsonBytes(byte[] bytes)
        {
            if (bytes == null || bytes.Length == 0) return false;
            try
            {
                string text = Utf8NoBom.GetString(bytes);
                _json.DeserializeObject(text);

                string primary = GetProfilesFilePath();
                if (!string.IsNullOrEmpty(primary))
                {
                    string parent = Path.GetDirectoryName(primary);
                    if (!Directory.Exists(parent)) Directory.CreateDirectory(parent);
                    WriteFileAtomic(primary, bytes);
                }

                // Espelho local em app\AureumAI_Profiles.json
                string mirror = Path.Combine(_appDir, "AureumAI_Profiles.json");
                if (!string.Equals(NormalizePath(primary), NormalizePath(mirror), StringComparison.OrdinalIgnoreCase))
                {
                    WriteFileAtomic(mirror, bytes);
                }
                return true;
            }
            catch
            {
                return false;
            }
        }

        private string GetProfilesFilePath()
        {
            string userAi = GetCurrentUserAiDir();
            if (!string.IsNullOrEmpty(userAi) && Directory.Exists(userAi))
            {
                return Path.Combine(userAi, "AureumAI_Profiles.json");
            }
            return Path.Combine(_appDir, "AureumAI_Profiles.json");
        }

        private bool OpenTargetFolderInExplorer()
        {
            string target = GetCurrentUserAiDir();
            if (string.IsNullOrEmpty(target) || !Directory.Exists(target))
            {
                target = GetCurrentRoDir();
            }
            if (string.IsNullOrEmpty(target) || !Directory.Exists(target))
            {
                return false;
            }
            try
            {
                Process.Start("explorer.exe", "\"" + target + "\"");
                return true;
            }
            catch
            {
                return false;
            }
        }

        private bool CreateDesktopShortcut(out string errorMessage)
        {
            errorMessage = "";
            try
            {
                string desktop = Environment.GetFolderPath(Environment.SpecialFolder.DesktopDirectory);
                string lnkPath = Path.Combine(desktop, "AureumAI.lnk");
                Type shellType = Type.GetTypeFromProgID("WScript.Shell");
                object shell = Activator.CreateInstance(shellType);
                object shortcut = shellType.InvokeMember("CreateShortcut", BindingFlags.InvokeMethod, null, shell, new object[] { lnkPath });
                Type scType = shortcut.GetType();
                scType.InvokeMember("TargetPath", BindingFlags.SetProperty, null, shortcut, new object[] { _exePath });
                scType.InvokeMember("WorkingDirectory", BindingFlags.SetProperty, null, shortcut, new object[] { _baseDir });
                scType.InvokeMember("IconLocation", BindingFlags.SetProperty, null, shortcut, new object[] { _exePath + ",0" });
                scType.InvokeMember("Description", BindingFlags.SetProperty, null, shortcut, new object[] { "AureumAI — Configurador de Homunculo e Mercenario" });
                scType.InvokeMember("Save", BindingFlags.InvokeMethod, null, shortcut, null);
                return true;
            }
            catch (Exception ex)
            {
                errorMessage = ex.Message;
                return false;
            }
        }

        private void ShutdownApp()
        {
            _running = false;
            try
            {
                if (_listener != null && _listener.IsListening)
                {
                    _listener.Stop();
                    _listener.Close();
                }
            }
            catch { }

            Action exitUi = delegate
            {
                try
                {
                    if (_trayIcon != null)
                    {
                        _trayIcon.Visible = false;
                        _trayIcon.Dispose();
                        _trayIcon = null;
                    }
                }
                catch { }

                try
                {
                    if (_uiHostForm != null)
                    {
                        _uiHostForm.Close();
                        _uiHostForm.Dispose();
                        _uiHostForm = null;
                    }
                }
                catch { }

                ExitThread();
            };

            if (_uiHostForm != null && _uiHostForm.InvokeRequired)
            {
                try { _uiHostForm.BeginInvoke(exitUi); } catch { ExitThread(); }
            }
            else
            {
                exitUi();
            }
        }

        private static void OpenBrowser(string url)
        {
            try
            {
                ProcessStartInfo psi = new ProcessStartInfo(url);
                psi.UseShellExecute = true;
                Process.Start(psi);
            }
            catch { }
        }

        private static void CopyDirectoryRecursive(string sourceDir, string destDir)
        {
            if (!Directory.Exists(destDir))
            {
                Directory.CreateDirectory(destDir);
            }
            string[] files = Directory.GetFiles(sourceDir);
            for (int i = 0; i < files.Length; i++)
            {
                string dst = Path.Combine(destDir, Path.GetFileName(files[i]));
                File.Copy(files[i], dst, true);
            }
            string[] dirs = Directory.GetDirectories(sourceDir);
            for (int i = 0; i < dirs.Length; i++)
            {
                string subName = Path.GetFileName(dirs[i]);
                CopyDirectoryRecursive(dirs[i], Path.Combine(destDir, subName));
            }
        }

        private static void ClearReadOnly(string path)
        {
            if (!File.Exists(path)) return;
            try
            {
                FileAttributes attrs = File.GetAttributes(path);
                if ((attrs & FileAttributes.ReadOnly) != 0)
                {
                    File.SetAttributes(path, attrs & ~FileAttributes.ReadOnly);
                }
            }
            catch { }
        }

        private static void WriteFileAtomic(string path, byte[] bytes)
        {
            ClearReadOnly(path);
            string tmp = path + ".tmp";
            File.WriteAllBytes(tmp, bytes);
            File.Copy(tmp, path, true);
            try { File.Delete(tmp); } catch { }
        }

        private static bool IsAllowedLuaFile(string name)
        {
            for (int i = 0; i < AllowedLuaFiles.Length; i++)
            {
                if (string.Equals(AllowedLuaFiles[i], name, StringComparison.OrdinalIgnoreCase))
                {
                    return true;
                }
            }
            return false;
        }

        private static bool IsConfigLuaFile(string name)
        {
            for (int i = 0; i < ConfigLuaFiles.Length; i++)
            {
                if (string.Equals(ConfigLuaFiles[i], name, StringComparison.OrdinalIgnoreCase))
                {
                    return true;
                }
            }
            return false;
        }

        private static string NormalizePath(string path)
        {
            if (string.IsNullOrEmpty(path)) return "";
            try
            {
                return Path.GetFullPath(path.Trim()).TrimEnd('\\', '/');
            }
            catch
            {
                return path.Trim().TrimEnd('\\', '/');
            }
        }

        private static string GetMimeType(string filePath)
        {
            string ext = Path.GetExtension(filePath).ToLowerInvariant();
            if (ext == ".webp") return "image/webp";
            if (ext == ".png") return "image/png";
            if (ext == ".ico") return "image/x-icon";
            if (ext == ".jpg" || ext == ".jpeg") return "image/jpeg";
            if (ext == ".svg") return "image/svg+xml";
            if (ext == ".css") return "text/css; charset=utf-8";
            if (ext == ".js") return "application/javascript; charset=utf-8";
            return "application/octet-stream";
        }

        private static byte[] ReadBodyBytes(HttpListenerRequest req)
        {
            using (MemoryStream ms = new MemoryStream())
            {
                byte[] buf = new byte[16384];
                int n;
                while ((n = req.InputStream.Read(buf, 0, buf.Length)) > 0)
                {
                    ms.Write(buf, 0, n);
                }
                return ms.ToArray();
            }
        }

        private static string ReadBodyText(HttpListenerRequest req)
        {
            byte[] bytes = ReadBodyBytes(req);
            return bytes.Length > 0 ? Utf8NoBom.GetString(bytes) : "";
        }

        private Dictionary<string, object> ParseJsonObject(string raw)
        {
            if (string.IsNullOrWhiteSpace(raw)) return new Dictionary<string, object>();
            try
            {
                Dictionary<string, object> d = _json.Deserialize<Dictionary<string, object>>(raw);
                return d ?? new Dictionary<string, object>();
            }
            catch
            {
                return new Dictionary<string, object>();
            }
        }

        private void WriteJson(HttpListenerResponse res, int statusCode, object obj)
        {
            string json = _json.Serialize(obj);
            WriteBytes(res, statusCode, "application/json; charset=utf-8", Utf8NoBom.GetBytes(json));
        }

        private void WriteError(HttpListenerResponse res, int statusCode, string message)
        {
            Dictionary<string, object> err = new Dictionary<string, object>();
            err["ok"] = false;
            err["error"] = message ?? "Erro desconhecido";
            WriteJson(res, statusCode, err);
        }

        private static void WriteBytes(HttpListenerResponse res, int statusCode, string contentType, byte[] bytes)
        {
            res.StatusCode = statusCode;
            res.ContentType = contentType;
            res.ContentLength64 = bytes.Length;
            res.OutputStream.Write(bytes, 0, bytes.Length);
            res.OutputStream.Flush();
            res.Close();
        }
    }
}
