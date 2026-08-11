using System;
using System.Collections;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.Reflection;
using System.ServiceModel;
using System.ServiceModel.Channels;
using System.Text;

/// <summary>
/// RollsMary Drill CLI — login / list / page-map contract smoke.
/// </summary>
class Program {
  static string User = "admin";
  static string Pass = "Demo@123";
  static int Comp = 10;
  static string Cage = "1000000001";
  static string BaseSvc = "http://localhost/RollsMary.Wcf/Services/";
  static string WcfBin = @"C:\inetpub\wwwroot\RollsMary.Wcf\bin";
  static string MapPath = @"C:\src\page-api-map.json";
  static string OutDir = @"C:\src\page-results";
  static bool RequireData = false;
  static string ModuleFilter = null;
  static string TierFilter = null;

  static Assembly _wcf, _data;
  static readonly Dictionary<string, Type> _ifaces = new Dictionary<string, Type>(StringComparer.OrdinalIgnoreCase);
  static readonly Dictionary<string, string> _svcUrl = new Dictionary<string, string>(StringComparer.OrdinalIgnoreCase);

  static int Main(string[] args) {
    Console.OutputEncoding = Encoding.UTF8;
    if (args.Length == 0) { PrintHelp(); return 2; }
    ParseGlobal(args);
    string cmd = args[0].ToLowerInvariant();
    try {
      switch (cmd) {
        case "help": case "-h": case "--help": PrintHelp(); return 0;
        case "login": LoadAsm(); return CmdLogin();
        case "companies": LoadAsm(); return CmdCompanies();
        case "agents": LoadAsm(); return CmdAgents();
        case "status": LoadAsm(); return CmdStatus();
        case "all": LoadAsm(); return CmdStatus();
        case "inventory": return CmdInventory();
        case "page": LoadAsm(); return CmdPage(args);
        case "pages": LoadAsm(); return CmdPages(args);
        default:
          Console.Error.WriteLine("Unknown command: " + cmd);
          PrintHelp(); return 2;
      }
    } catch (Exception ex) {
      Console.Error.WriteLine("FATAL: " + ex);
      if (ex.InnerException != null) Console.Error.WriteLine("INNER: " + ex.InnerException);
      return 1;
    }
  }

  static void PrintHelp() {
    Console.WriteLine(@"RollsMary.Drill.Cli

Commands:
  login | companies | agents | status | all
  inventory              list pages from page-api-map.json
  page <FunctionCd>      run one mapped page
  pages                  run all mapped pages (contract smoke)

Options:
  --user --pass --comp --cage --wcf-bin --map --out
  --url BASE             Services/ base URL
  --modules Agent,Store  filter pages
  --tier P0|B0|P1
  --require-data         fail if list count=0
");
  }

  static void ParseGlobal(string[] args) {
    for (int i = 0; i < args.Length; i++) {
      string a = args[i], n = i + 1 < args.Length ? args[i + 1] : null;
      if (a == "--user" && n != null) { User = n; i++; }
      else if (a == "--pass" && n != null) { Pass = n; i++; }
      else if (a == "--comp" && n != null) { int.TryParse(n, out Comp); i++; }
      else if (a == "--cage" && n != null) { Cage = n; i++; }
      else if (a == "--wcf-bin" && n != null) { WcfBin = n; i++; }
      else if (a == "--map" && n != null) { MapPath = n; i++; }
      else if (a == "--out" && n != null) { OutDir = n; i++; }
      else if (a == "--url" && n != null) {
        BaseSvc = n.EndsWith("/") || n.EndsWith("\\") ? n : n + "/";
        if (BaseSvc.IndexOf("Services", StringComparison.OrdinalIgnoreCase) < 0)
          BaseSvc = BaseSvc.TrimEnd('/') + "/Services/";
        i++;
      } else if (a == "--modules" && n != null) { ModuleFilter = n; i++; }
      else if (a == "--tier" && n != null) { TierFilter = n; i++; }
      else if (a == "--require-data") RequireData = true;
    }
    var eu = Environment.GetEnvironmentVariable("DRILL_USER");
    var ep = Environment.GetEnvironmentVariable("DRILL_PASS");
    if (!string.IsNullOrEmpty(eu)) User = eu;
    if (!string.IsNullOrEmpty(ep)) Pass = ep;
  }

  static void LoadAsm() {
    AppDomain.CurrentDomain.AssemblyResolve += (s, e) => {
      try {
        var name = new AssemblyName(e.Name).Name + ".dll";
        var path = Path.Combine(WcfBin, name);
        if (File.Exists(path)) return Assembly.LoadFrom(path);
      } catch { }
      return null;
    };
    _wcf = Assembly.LoadFrom(Path.Combine(WcfBin, "RollsMary.Wcf.dll"));
    _data = Assembly.LoadFrom(Path.Combine(WcfBin, "RollsMary.Data.dll"));
    foreach (var t in _wcf.GetTypes()) {
      if (t.IsInterface && t.Name.StartsWith("I") && t.Name.EndsWith("Service"))
        _ifaces[t.Name] = t;
    }
    _svcUrl["ICoreService"] = BaseSvc + "CoreService.svc";
    _svcUrl["IAgentService"] = BaseSvc + "AgentService.svc";
    _svcUrl["IRollingService"] = BaseSvc + "RollingService.svc";
    _svcUrl["IMarkerService"] = BaseSvc + "MarkerService.svc";
    _svcUrl["IStoreService"] = BaseSvc + "StoreService.svc";
    _svcUrl["ISettlementService"] = BaseSvc + "SettlementService.svc";
    _svcUrl["IMasterService"] = BaseSvc + "MasterService.svc";
    _svcUrl["IEnquiryService"] = BaseSvc + "EnquiryService.svc";
    _svcUrl["IExpenseService"] = BaseSvc + "ExpenseService.svc";
  }

  static CustomBinding Binding() {
    return new CustomBinding(
      new BinaryMessageEncodingBindingElement { CompressionFormat = CompressionFormat.GZip },
      new HttpTransportBindingElement {
        MaxReceivedMessageSize = int.MaxValue,
        MaxBufferSize = int.MaxValue,
        KeepAliveEnabled = false,
        // longer for heavy list SPs
      });
  }

  static object Call(Type iface, string url, string method, object arg) {
    var ft = typeof(ChannelFactory<>).MakeGenericType(iface);
    var f = Activator.CreateInstance(ft, Binding(), new EndpointAddress(url));
    // timeouts
    try {
      var ep = ft.GetProperty("Endpoint").GetValue(f, null);
      var bind = ep.GetType().GetProperty("Binding").GetValue(ep, null);
      bind.GetType().GetProperty("SendTimeout").SetValue(bind, TimeSpan.FromMinutes(2), null);
      bind.GetType().GetProperty("ReceiveTimeout").SetValue(bind, TimeSpan.FromMinutes(2), null);
    } catch { }
    var ch = ft.GetMethod("CreateChannel", Type.EmptyTypes).Invoke(f, null);
    try {
      var m = iface.GetMethod(method);
      if (m == null) throw new MissingMethodException(iface.Name, method);
      var ps = m.GetParameters();
      object[] args = ps.Length == 0 ? new object[0] : new object[] { arg };
      return m.Invoke(ch, args);
    } finally {
      try { ch.GetType().GetMethod("Close").Invoke(ch, null); }
      catch { try { ch.GetType().GetMethod("Abort").Invoke(ch, null); } catch { } }
    }
  }

  static void Set(object o, string name, object val) {
    if (o == null) return;
    var p = o.GetType().GetProperty(name);
    if (p == null || !p.CanWrite) return;
    try {
      if (val == null) { p.SetValue(o, null, null); return; }
      Type t = p.PropertyType;
      if (t.IsGenericType && t.GetGenericTypeDefinition() == typeof(Nullable<>))
        t = Nullable.GetUnderlyingType(t);
      if (t == typeof(string)) p.SetValue(o, Convert.ToString(val), null);
      else if (t == typeof(int)) p.SetValue(o, Convert.ToInt32(val), null);
      else if (t == typeof(long)) p.SetValue(o, Convert.ToInt64(val), null);
      else if (t == typeof(bool)) p.SetValue(o, Convert.ToBoolean(val), null);
      else if (t == typeof(DateTime)) p.SetValue(o, Convert.ToDateTime(val), null);
      else if (t.IsEnum) p.SetValue(o, Enum.Parse(t, Convert.ToString(val)), null);
      else if (t.IsValueType) p.SetValue(o, Convert.ChangeType(val, t), null);
      else p.SetValue(o, val, null);
    } catch { }
  }

  static int CountList(object rp) {
    if (rp == null) return -1;
    int best = -1;
    foreach (var p in rp.GetType().GetProperties()) {
      try {
        var v = p.GetValue(rp, null);
        var ie = v as IEnumerable;
        if (ie == null || v is string) continue;
        int n = 0; foreach (var _ in ie) n++;
        if (n > best) best = n;
      } catch { }
    }
    // also look numeric *Count props
    foreach (var p in rp.GetType().GetProperties()) {
      if (p.Name.IndexOf("Count", StringComparison.OrdinalIgnoreCase) >= 0 &&
          (p.PropertyType == typeof(int) || p.PropertyType == typeof(int?) || p.PropertyType == typeof(long))) {
        try {
          var v = p.GetValue(rp, null);
          if (v != null) {
            int n = Convert.ToInt32(v);
            if (n > best) best = n;
          }
        } catch { }
      }
    }
    return best;
  }

  static string MsgOf(object rp) {
    if (rp == null) return "";
    foreach (var n in new[] { "msg", "pMsg", "Message" }) {
      var p = rp.GetType().GetProperty(n);
      if (p != null) {
        var v = p.GetValue(rp, null);
        if (v != null) return Convert.ToString(v);
      }
    }
    return "";
  }

  static object DoLogin() {
    var rtType = _data.GetTypes().First(t => t.Name == "UserLoginRt" && t.Namespace != null && t.Namespace.Contains("Core"));
    var rt = Activator.CreateInstance(rtType);
    Set(rt, "pUser", User); Set(rt, "pPassword", Pass); Set(rt, "pCompNo", Comp); Set(rt, "pDomain", "");
    return Call(_ifaces["ICoreService"], _svcUrl["ICoreService"], "UserLogin", rt);
  }

  static bool LoginOk(out string detail) {
    var rp = DoLogin();
    var pl = rp.GetType().GetProperty("ProcessLogin").GetValue(rp, null);
    if (pl == null) { detail = "no ProcessLogin " + MsgOf(rp); return false; }
    string ok = Convert.ToString(pl.GetType().GetProperty("wSuccess").GetValue(pl, null));
    detail = string.Format("wSuccess={0} rid={1} role={2} msg={3}",
      ok,
      pl.GetType().GetProperty("wUsrRid").GetValue(pl, null),
      pl.GetType().GetProperty("wRoleCd").GetValue(pl, null),
      MsgOf(rp));
    return ok == "Y";
  }

  static int CmdLogin() {
    Console.WriteLine("LOGIN user={0} comp={1}", User, Comp);
    string d; bool ok = LoginOk(out d);
    Console.WriteLine(d);
    return ok ? 0 : 5;
  }

  static int CmdCompanies() {
    string d; if (!LoginOk(out d)) { Console.WriteLine(d); return 5; }
    Console.WriteLine(d);
    var rp = Call(_ifaces["ICoreService"], _svcUrl["ICoreService"], "GetCompany_UserControl", null);
    Console.WriteLine("companies count={0} msg={1}", CountList(rp), MsgOf(rp));
    return CountList(rp) > 0 ? 0 : 6;
  }

  static int CmdAgents() {
    string d; if (!LoginOk(out d)) { Console.WriteLine(d); return 5; }
    Console.WriteLine(d);
    var rtType = _data.GetTypes().First(t => t.Name == "GetAgentListRt" && t.Namespace != null && t.Namespace.Contains("Agent"));
    var rt = Activator.CreateInstance(rtType);
    Set(rt, "pShowLevel", "0"); Set(rt, "pStype", "0"); Set(rt, "pType", "0"); Set(rt, "pStatus", "A");
    Set(rt, "pCompNo", Comp); Set(rt, "bPageNum", 1); Set(rt, "bPageSize", 50);
    foreach (var e in new[] { "pAgentCodeIn", "pAgentCode", "pTel", "pCName", "pNickName", "pAgentType", "pCageCodeIn", "pIDNo", "bUserLineGrp" })
      Set(rt, e, "");
    var rp = Call(_ifaces["IAgentService"], _svcUrl["IAgentService"], "GetAgentList", rt);
    Console.WriteLine("agents count={0} msg={1}", CountList(rp), MsgOf(rp));
    return CountList(rp) > 0 ? 0 : 7;
  }

  static int CmdStatus() {
    int rc = CmdLogin();
    if (rc != 0) return rc;
    try {
      var rp = Call(_ifaces["ICoreService"], _svcUrl["ICoreService"], "GetCompany_UserControl", null);
      Console.WriteLine("companies count={0} msg={1}", CountList(rp), MsgOf(rp));
    } catch (Exception ex) { Console.WriteLine("companies ERR " + (ex.InnerException ?? ex).Message); rc = 6; }
    try {
      var rtType = _data.GetTypes().First(t => t.Name == "GetAgentListRt" && t.Namespace != null && t.Namespace.Contains("Agent"));
      var rt = Activator.CreateInstance(rtType);
      Set(rt, "pShowLevel", "0"); Set(rt, "pStype", "0"); Set(rt, "pType", "0"); Set(rt, "pStatus", "A");
      Set(rt, "pCompNo", Comp); Set(rt, "bPageNum", 1); Set(rt, "bPageSize", 50);
      foreach (var e in new[] { "pAgentCodeIn", "pAgentCode", "pTel", "pCName", "pNickName", "pAgentType", "pCageCodeIn", "pIDNo", "bUserLineGrp" })
        Set(rt, e, "");
      var rp = Call(_ifaces["IAgentService"], _svcUrl["IAgentService"], "GetAgentList", rt);
      Console.WriteLine("agents count={0} msg={1}", CountList(rp), MsgOf(rp));
    } catch (Exception ex) { Console.WriteLine("agents ERR " + (ex.InnerException ?? ex).Message); rc = rc == 0 ? 7 : rc; }
    Console.WriteLine(rc == 0 ? "STATUS OK" : "STATUS FAIL code=" + rc);
    return rc;
  }

  // ---- page map ----

  class PageDef {
    public string functionCd, module, tier, service, method, kind, args, note, rtTypeHint, sqlProbe;
    public Dictionary<string, object> fields = new Dictionary<string, object>();
  }

  static List<PageDef> LoadMap() {
    if (!File.Exists(MapPath)) throw new FileNotFoundException("page-api-map.json not found: " + MapPath);
    string json = File.ReadAllText(MapPath, Encoding.UTF8);
    // Minimal JSON extract of pages array objects
    var pages = new List<PageDef>();
    int idx = json.IndexOf("\"pages\"");
    if (idx < 0) throw new Exception("no pages in map");
    int arr = json.IndexOf('[', idx);
    // split by functionCd occurrences
    int pos = arr;
    while (true) {
      int fc = json.IndexOf("\"functionCd\"", pos);
      if (fc < 0) break;
      int objStart = json.LastIndexOf('{', fc);
      int depth = 0, end = -1;
      for (int i = objStart; i < json.Length; i++) {
        if (json[i] == '{') depth++;
        else if (json[i] == '}') { depth--; if (depth == 0) { end = i; break; } }
      }
      if (end < 0) break;
      string obj = json.Substring(objStart, end - objStart + 1);
      pages.Add(ParsePageObj(obj));
      pos = end + 1;
    }
    return pages;
  }

  static string JsonStr(string obj, string key) {
    string pat = "\"" + key + "\"";
    int i = obj.IndexOf(pat, StringComparison.Ordinal);
    if (i < 0) return null;
    int c = obj.IndexOf(':', i);
    int q1 = obj.IndexOf('"', c + 1);
    if (q1 < 0) return null;
    // null?
    string after = obj.Substring(c + 1).TrimStart();
    if (after.StartsWith("null")) return null;
    if (after.StartsWith("{") || after.StartsWith("[")) return null;
    if (!after.StartsWith("\"")) {
      // number/bool
      int j = 0;
      while (j < after.Length && "0123456789.-+eEtruefalsn".IndexOf(after[j]) >= 0) j++;
      return after.Substring(0, j).Trim().TrimEnd(',');
    }
    int q2 = obj.IndexOf('"', q1 + 1);
    while (q2 > 0 && obj[q2 - 1] == '\\') q2 = obj.IndexOf('"', q2 + 1);
    if (q2 < 0) return null;
    return obj.Substring(q1 + 1, q2 - q1 - 1);
  }

  static Dictionary<string, object> JsonFields(string obj) {
    var d = new Dictionary<string, object>();
    int i = obj.IndexOf("\"fields\"");
    if (i < 0) return d;
    int b = obj.IndexOf('{', i);
    if (b < 0) return d;
    int depth = 0, end = -1;
    for (int k = b; k < obj.Length; k++) {
      if (obj[k] == '{') depth++;
      else if (obj[k] == '}') { depth--; if (depth == 0) { end = k; break; } }
    }
    if (end < 0) return d;
    string body = obj.Substring(b + 1, end - b - 1);
    // "key": value pairs
    int p = 0;
    while (p < body.Length) {
      int q1 = body.IndexOf('"', p);
      if (q1 < 0) break;
      int q2 = body.IndexOf('"', q1 + 1);
      string key = body.Substring(q1 + 1, q2 - q1 - 1);
      int c = body.IndexOf(':', q2);
      string rest = body.Substring(c + 1).TrimStart();
      object val;
      if (rest.StartsWith("\"")) {
        int e = rest.IndexOf('"', 1);
        val = rest.Substring(1, e - 1);
        p = c + 1 + rest.IndexOf('"', 1) + 1;
      } else {
        int j = 0;
        while (j < rest.Length && ",}\r\n\t ".IndexOf(rest[j]) < 0) j++;
        string num = rest.Substring(0, j).Trim();
        int iv; long lv;
        if (int.TryParse(num, out iv)) val = iv;
        else if (long.TryParse(num, out lv)) val = lv;
        else val = num;
        p = c + 1 + j;
      }
      d[key] = val;
      int comma = body.IndexOf(',', p);
      if (comma < 0) break;
      p = comma + 1;
    }
    return d;
  }

  static PageDef ParsePageObj(string obj) {
    var p = new PageDef();
    p.functionCd = JsonStr(obj, "functionCd");
    p.module = JsonStr(obj, "module");
    p.tier = JsonStr(obj, "tier");
    p.service = JsonStr(obj, "service");
    p.method = JsonStr(obj, "method");
    p.kind = JsonStr(obj, "kind");
    p.args = JsonStr(obj, "args");
    p.note = JsonStr(obj, "note");
    p.rtTypeHint = JsonStr(obj, "rtTypeHint");
    p.sqlProbe = JsonStr(obj, "sqlProbe");
    p.fields = JsonFields(obj);
    return p;
  }

  static string ServiceToIface(string service) {
    if (string.IsNullOrEmpty(service)) return null;
    return "I" + service + "Service";
  }

  static object BuildArg(Type iface, string method, PageDef page) {
    var m = iface.GetMethod(method);
    if (m == null) throw new MissingMethodException(iface.Name, method);
    var ps = m.GetParameters();
    if (ps.Length == 0 || string.Equals(page.args, "none", StringComparison.OrdinalIgnoreCase))
      return null;
    Type pt = ps[0].ParameterType;
    // try hint (prefer namespace matching page.service / Marker|Store|Agent)
    if (!string.IsNullOrEmpty(page.rtTypeHint)) {
      var candidates = _data.GetTypes().Where(t => t.Name == page.rtTypeHint
          || (t.FullName != null && t.FullName.EndsWith(page.rtTypeHint, StringComparison.Ordinal))).ToList();
      if (candidates.Count == 0)
        candidates = _wcf.GetTypes().Where(t => t.Name == page.rtTypeHint).ToList();
      Type hint = null;
      if (!string.IsNullOrEmpty(page.service)) {
        hint = candidates.FirstOrDefault(t => t.Namespace != null
          && t.Namespace.IndexOf(page.service, StringComparison.OrdinalIgnoreCase) >= 0);
      }
      if (hint == null) hint = candidates.FirstOrDefault();
      if (hint != null) pt = hint;
    }
    object arg = Activator.CreateInstance(pt);
    // paging defaults only — do NOT invent business filters (pStatus=A breaks IOU etc.)
    Set(arg, "pCompNo", Comp);
    Set(arg, "wCompNo", Comp);
    Set(arg, "bPageNum", 1);
    Set(arg, "bPageSize", 50);
    Set(arg, "bSort", "");
    // empty strings for common optional filters (leave null chars alone)
    foreach (var e in new[] {
      "pAgentCodeIn", "pAgentCode", "pAgentCName", "pTel", "pCName", "pNickName", "pAgentType",
      "pIDNo", "bUserLineGrp", "pLineGrp", "pRefNo", "pCurrCode", "pLocation", "pLocationGrp",
      "pDept", "pIOUType", "pIOURefNo", "pAllLevelAgentCodeIn", "pCompLocation", "pCompLocationGrp",
      "pTranType", "pCageCodeIn"
    }) {
      if (pt.GetProperty(e) != null) Set(arg, e, "");
    }
    // Agent list only
    if (string.Equals(method, "GetAgentList", StringComparison.OrdinalIgnoreCase)) {
      Set(arg, "pShowLevel", "0");
      Set(arg, "pStype", "0");
      Set(arg, "pType", "0");
      Set(arg, "pStatus", "A");
      Set(arg, "pCageCodeIn", "");
    }
    if (page.fields != null) {
      foreach (var kv in page.fields) {
        // char typed as string "C" / "O"
        var prop = pt.GetProperty(kv.Key);
        if (prop != null && prop.PropertyType == typeof(char) && kv.Value is string) {
          string s = (string)kv.Value;
          if (s.Length > 0) Set(arg, kv.Key, s[0]);
          else Set(arg, kv.Key, '\0');
        } else {
          Set(arg, kv.Key, kv.Value);
        }
      }
    }
    Set(arg, "pCompNo", Comp);
    return arg;
  }

  static string ClassifyError(string msg, int count, bool threw) {
    if (threw) {
      if (msg != null && (msg.IndexOf("endpoint", StringComparison.OrdinalIgnoreCase) >= 0
          || msg.IndexOf("connect", StringComparison.OrdinalIgnoreCase) >= 0)) return "E0";
      if (msg != null && msg.IndexOf("Could not find stored procedure", StringComparison.OrdinalIgnoreCase) >= 0) return "E3";
      if (msg != null && msg.IndexOf("Invalid object name", StringComparison.OrdinalIgnoreCase) >= 0) return "E3";
      if (msg != null && msg.IndexOf("Invalid column", StringComparison.OrdinalIgnoreCase) >= 0) return "E3";
      if (msg != null && msg.IndexOf("snapshot", StringComparison.OrdinalIgnoreCase) >= 0) return "E4";
      if (msg != null && msg.IndexOf("expects parameter", StringComparison.OrdinalIgnoreCase) >= 0) return "E2";
      return "E2";
    }
    if (count == 0) return "E5";
    if (msg != null && msg != "OK" && msg.Length > 0 && msg.IndexOf("OK", StringComparison.OrdinalIgnoreCase) < 0) {
      if (msg.IndexOf("Could not find", StringComparison.OrdinalIgnoreCase) >= 0) return "E3";
      return "E2";
    }
    return null;
  }

  static int CmdInventory() {
    var pages = LoadMap();
    Console.WriteLine("map={0} pages={1}", MapPath, pages.Count);
    foreach (var p in pages) {
      if (!MatchFilter(p)) continue;
      Console.WriteLine("{0}\t{1}\t{2}\t{3}.{4}", p.functionCd, p.tier, p.module, p.service, p.method);
    }
    return 0;
  }

  static bool MatchFilter(PageDef p) {
    if (!string.IsNullOrEmpty(ModuleFilter)) {
      var set = new HashSet<string>(ModuleFilter.Split(',').Select(s => s.Trim()), StringComparer.OrdinalIgnoreCase);
      if (!set.Contains(p.module)) return false;
    }
    if (!string.IsNullOrEmpty(TierFilter)) {
      if (!string.Equals(p.tier, TierFilter, StringComparison.OrdinalIgnoreCase)) return false;
    }
    return true;
  }

  static int CmdPage(string[] args) {
    string cd = null;
    for (int i = 1; i < args.Length; i++) {
      if (!args[i].StartsWith("-")) { cd = args[i]; break; }
    }
    if (string.IsNullOrEmpty(cd)) { Console.Error.WriteLine("usage: page <FunctionCd>"); return 2; }
    var pages = LoadMap();
    var page = pages.FirstOrDefault(p => string.Equals(p.functionCd, cd, StringComparison.OrdinalIgnoreCase));
    if (page == null) { Console.Error.WriteLine("not in map: " + cd); return 3; }
    string d; if (!LoginOk(out d)) { Console.WriteLine(d); return 5; }
    Console.WriteLine(d);
    var r = RunPage(page);
    PrintResult(r);
    SaveResult(r);
    return r.ok ? 0 : 10;
  }

  static int CmdPages(string[] args) {
    var pages = LoadMap().Where(MatchFilter).ToList();
    Console.WriteLine("pages total_in_map_filter={0}", pages.Count);
    string d; if (!LoginOk(out d)) { Console.WriteLine(d); return 5; }
    Console.WriteLine(d);

    int ok = 0, fail = 0, dataOk = 0;
    var results = new List<PageResult>();
    foreach (var page in pages) {
      if (page.kind == "login") continue; // already logged in
      var r = RunPage(page);
      results.Add(r);
      PrintResult(r);
      SaveResult(r);
      if (r.ok) { ok++; if (r.count > 0) dataOk++; }
      else fail++;
    }
    Console.WriteLine("SUMMARY ok={0} fail={1} dataOk={2} total={3}", ok, fail, dataOk, ok + fail);
    // markdown summary
    try {
      Directory.CreateDirectory(OutDir);
      var sb = new StringBuilder();
      sb.AppendLine("# PAGE CONTRACT RUN");
      sb.AppendLine();
      sb.AppendLine("- date: " + DateTime.Now.ToString("yyyy-MM-dd HH:mm"));
      sb.AppendLine("- map: `" + MapPath + "`");
      sb.AppendLine("- ok: **" + ok + "** fail: **" + fail + "** dataOk(P-2 candidates): **" + dataOk + "**");
      sb.AppendLine();
      sb.AppendLine("| FunctionCd | Module | Method | count | msg | err | ok |");
      sb.AppendLine("|------------|--------|--------|------:|-----|-----|----|");
      foreach (var r in results) {
        string msg = (r.msg ?? "").Replace("|", "/");
        if (msg.Length > 60) msg = msg.Substring(0, 60) + "…";
        sb.AppendLine(string.Format("| {0} | {1} | {2} | {3} | {4} | {5} | {6} |",
          r.functionCd, r.module, r.method, r.count, msg, r.errorClass ?? "", r.ok ? "✅" : "❌"));
      }
      string report = Path.Combine(OutDir, "SUMMARY.md");
      File.WriteAllText(report, sb.ToString(), Encoding.UTF8);
      Console.WriteLine("report " + report);
    } catch (Exception ex) { Console.WriteLine("report write fail " + ex.Message); }

    if (RequireData && dataOk == 0) return 11;
    return fail == 0 ? 0 : 10;
  }

  class PageResult {
    public string functionCd, module, method, msg, errorClass, exception;
    public int count;
    public bool ok;
    public string level;
  }

  static PageResult RunPage(PageDef page) {
    var r = new PageResult {
      functionCd = page.functionCd,
      module = page.module,
      method = page.method,
      count = -1
    };
    try {
      if (page.kind == "login") {
        string d; r.ok = LoginOk(out d); r.msg = d; r.count = r.ok ? 1 : 0;
        r.level = r.ok ? "P-2" : "P-0";
        r.errorClass = r.ok ? null : "E1";
        return r;
      }
      string ifaceName = ServiceToIface(page.service);
      if (ifaceName == null || !_ifaces.ContainsKey(ifaceName)) {
        r.ok = false; r.msg = "unknown service " + page.service; r.errorClass = "E2"; r.level = "P-0";
        return r;
      }
      if (!_svcUrl.ContainsKey(ifaceName)) {
        r.ok = false; r.msg = "no url for " + ifaceName; r.errorClass = "E0"; r.level = "P-0";
        return r;
      }
      Type iface = _ifaces[ifaceName];
      if (iface.GetMethod(page.method) == null) {
        r.ok = false; r.msg = "method missing on " + ifaceName; r.errorClass = "E2"; r.level = "P-0";
        return r;
      }
      object arg = BuildArg(iface, page.method, page);
      object rp = Call(iface, _svcUrl[ifaceName], page.method, arg);
      r.msg = MsgOf(rp);
      r.count = CountList(rp);
      string m = r.msg ?? "";
      bool hardFail =
           m.IndexOf("Could not find", StringComparison.OrdinalIgnoreCase) >= 0
        || m.IndexOf("Invalid object", StringComparison.OrdinalIgnoreCase) >= 0
        || m.IndexOf("Invalid column", StringComparison.OrdinalIgnoreCase) >= 0
        || m.IndexOf("expects parameter", StringComparison.OrdinalIgnoreCase) >= 0
        || m.IndexOf("too many arguments", StringComparison.OrdinalIgnoreCase) >= 0
        || m.IndexOf("Cannot insert the value NULL", StringComparison.OrdinalIgnoreCase) >= 0
        || m.IndexOf("值不能為 null", StringComparison.OrdinalIgnoreCase) >= 0
        || m.IndexOf("不能为 null", StringComparison.OrdinalIgnoreCase) >= 0
        || m.IndexOf("snapshot", StringComparison.OrdinalIgnoreCase) >= 0
        || m.IndexOf("Exception", StringComparison.OrdinalIgnoreCase) >= 0
        || m.IndexOf("err_SYSTEM_ERROR", StringComparison.OrdinalIgnoreCase) >= 0
        || m.IndexOf("SYSTEM_ERROR", StringComparison.OrdinalIgnoreCase) >= 0;
      // pure OK / empty OK
      bool softOk = string.IsNullOrEmpty(m) || m == "OK" || m.Trim().Equals("OK", StringComparison.OrdinalIgnoreCase)
        || (m.IndexOf("OK", StringComparison.OrdinalIgnoreCase) >= 0 && !hardFail && m.Length <= 8);
      if (hardFail) {
        r.ok = false;
        r.errorClass = ClassifyError(r.msg, r.count, false) ?? "E2";
        r.level = "P-0";
      } else {
        r.ok = true;
        r.level = r.count > 0 ? "P-2" : "P-1";
        if (RequireData && r.count <= 0) {
          r.ok = false;
          r.errorClass = "E5";
        }
      }
      return r;
    } catch (Exception ex) {
      var root = ex.InnerException ?? ex;
      while (root.InnerException != null) root = root.InnerException;
      r.ok = false;
      r.exception = root.GetType().Name + ": " + root.Message;
      r.msg = r.exception;
      r.errorClass = ClassifyError(r.msg, -1, true);
      r.level = "P-0";
      return r;
    }
  }

  static void PrintResult(PageResult r) {
    Console.WriteLine("{0}\t{1}\tcount={2}\tlevel={3}\terr={4}\tok={5}\tmsg={6}",
      r.functionCd, r.method, r.count, r.level, r.errorClass ?? "-", r.ok ? "Y" : "N",
      Trunc(r.msg, 80));
  }

  static string Trunc(string s, int n) {
    if (string.IsNullOrEmpty(s)) return "";
    s = s.Replace("\r", " ").Replace("\n", " ");
    return s.Length <= n ? s : s.Substring(0, n) + "…";
  }

  static void SaveResult(PageResult r) {
    try {
      Directory.CreateDirectory(OutDir);
      var sb = new StringBuilder();
      sb.AppendLine("{");
      sb.AppendLine("  \"functionCd\": \"" + Esc(r.functionCd) + "\",");
      sb.AppendLine("  \"module\": \"" + Esc(r.module) + "\",");
      sb.AppendLine("  \"method\": \"" + Esc(r.method) + "\",");
      sb.AppendLine("  \"count\": " + r.count + ",");
      sb.AppendLine("  \"level\": \"" + Esc(r.level) + "\",");
      sb.AppendLine("  \"ok\": " + (r.ok ? "true" : "false") + ",");
      sb.AppendLine("  \"errorClass\": " + (r.errorClass == null ? "null" : "\"" + Esc(r.errorClass) + "\"") + ",");
      sb.AppendLine("  \"msg\": \"" + Esc(r.msg) + "\",");
      sb.AppendLine("  \"exception\": " + (r.exception == null ? "null" : "\"" + Esc(r.exception) + "\""));
      sb.AppendLine("}");
      File.WriteAllText(Path.Combine(OutDir, r.functionCd + ".json"), sb.ToString(), Encoding.UTF8);
    } catch { }
  }

  static string Esc(string s) {
    if (s == null) return "";
    return s.Replace("\\", "\\\\").Replace("\"", "\\\"").Replace("\r", " ").Replace("\n", " ");
  }
}
