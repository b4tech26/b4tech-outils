// B4TECH Outils : lance le script PowerShell embarqué (app.ps1) dans ce programme, sans fichier temporaire.
using System; using System.IO; using System.Reflection; using System.Threading; using System.Windows.Forms;
using System.Management.Automation; using System.Management.Automation.Runspaces;
[assembly: AssemblyTitle("B4TECH Outils")] [assembly: AssemblyProduct("B4TECH Outils")] [assembly: AssemblyCompany("B4TECH")]
[assembly: AssemblyDescription("Installe des logiciels gratuits (winget) et des pilotes officiels (Windows Update)")]
[assembly: AssemblyVersion("1.0.0.0")] [assembly: AssemblyFileVersion("1.0.0.0")] [assembly: AssemblyCopyright("B4TECH - b4tech-cours.com")]
static class Programme {
  static byte[] Ressource(string nom) { using (var s = Assembly.GetExecutingAssembly().GetManifestResourceStream(nom)) using (var m = new MemoryStream()) { s.CopyTo(m); return m.ToArray(); } }
  [STAThread] static int Main(string[] args) {
    string script = System.Text.Encoding.UTF8.GetString(Ressource("app.ps1")).TrimStart('\uFEFF');
    var iss = InitialSessionState.CreateDefault(); iss.ExecutionPolicy = Microsoft.PowerShell.ExecutionPolicy.Bypass;
    using (var rs = RunspaceFactory.CreateRunspace(iss)) {
      rs.ApartmentState = ApartmentState.STA; rs.ThreadOptions = PSThreadOptions.UseCurrentThread; rs.Open();
      rs.SessionStateProxy.SetVariable("B4Logo", Ressource("logo.png"));
      using (var ps = PowerShell.Create()) {
        ps.Runspace = rs; ps.AddScript(script);
        for (int i = 0; i + 1 < args.Length; i += 2) if (args[i].StartsWith("-")) ps.AddParameter(args[i].TrimStart('-'), args[i + 1]);
        foreach (var a in args) if (a == "-Verifier") ps.AddParameter("Verifier", true);
        try { foreach (var o in ps.Invoke()) Console.WriteLine(o); }
        catch (Exception e) { MessageBox.Show(e.Message, "B4TECH Outils"); return 1; }
        if (ps.HadErrors && ps.Streams.Error.Count > 0) { MessageBox.Show(ps.Streams.Error[0].ToString(), "B4TECH Outils"); return 1; }
      }
    }
    return 0;
  }
}
