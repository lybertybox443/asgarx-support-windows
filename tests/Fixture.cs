using System;
using System.IO;
using System.Collections.Generic;
class Fixture {
    static int Main(string[] args) {
        string root = Environment.GetEnvironmentVariable("CASE_DIR");
        string test = Environment.GetEnvironmentVariable("CASE_NAME");
        if (!File.Exists(Path.Combine(root,"ready"))) return 7;
        if (args.Length == 1 && args[0] == "--version") { Console.WriteLine("1.5.5"); return 0; }
        if (args.Length < 2 || args.Length > 3 || args[0] != "--option") return 2;
        string config = Path.Combine(root,"state");
        var map = new Dictionary<string,string>();
        map["other"] = "keep";
        if (test == "conflict") map["custom-rendezvous-server"] = "another.invalid";
        if (File.Exists(config)) foreach (string row in File.ReadAllLines(config)) {
            int idx = row.IndexOf('=');
            map[row.Substring(0,idx)] = row.Substring(idx+1);
        }
        string key = args[1];
        if (args.Length == 2) {
            Console.WriteLine(map.ContainsKey(key) ? map[key] : "");
            return 0;
        }
        File.AppendAllText(Path.Combine(root,"writes"),key+"\n");
        if (test == "retry" && key == "relay-server" && !File.Exists(Path.Combine(root,"lost"))) {
            File.WriteAllText(Path.Combine(root,"lost"),"1");
            return 0;
        }
        map[key] = args[2];
        var lines = new List<string>();
        var toml = new List<string>{"[options]"};
        foreach (var pair in map) {
            lines.Add(pair.Key+"="+pair.Value);
            toml.Add(pair.Key+" = '"+pair.Value+"'");
        }
        File.WriteAllLines(config,lines);
        string sub = @"RustDesk\config\RustDesk2.toml";
        string user = Path.Combine(root,"user",sub);
        Directory.CreateDirectory(Path.GetDirectoryName(user));
        File.WriteAllText(user,String.Join("\n",toml).Replace("'","\""));
        if (test != "noPersist") {
            string service = Path.Combine(root,@"windows\ServiceProfiles\LocalService\AppData\Roaming",sub);
            Directory.CreateDirectory(Path.GetDirectoryName(service));
            File.WriteAllLines(service,toml);
        }
        if (test == "userBlank" && map.Count == 8 && !File.Exists(Path.Combine(root,"cleared"))) {
            File.WriteAllText(user, "[options]\n");
            File.WriteAllText(Path.Combine(root,"cleared"),"1");
        }
        return 0;
    }
}
