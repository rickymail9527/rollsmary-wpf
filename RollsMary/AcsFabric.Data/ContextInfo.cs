using System.Configuration;

namespace AcsFabric.Data {

    public enum DBEnum {
        Admin,
        Brand,
        Shared,
        Misc,
        Unknown
    }

    public class ContextInfo {

        public ContextInfo(DBEnum pDB = DBEnum.Unknown, string pConnectionString = "", string pSessionInfo = "") {
            ConnectionString = pConnectionString;
            SessionInfo = pSessionInfo;
            DB = pDB;
        }

        /*
        public ContextInfo(DBEnum pDB, string pConnectionString = "")
            : this(pDB, pConnectionString, "")
        { }
        public ContextInfo()
            : this(DBEnum.Unknown, "", "")
        { }
        */

        public string SessionInfo { get; set; }

        public string ConnectionString { get; set; }

        public DBEnum DB { get; set; }

        public static ContextInfo FormConfig(string key) {
            ContextInfo ctx = new ContextInfo();
            ctx.ConnectionString = ConfigurationManager.ConnectionStrings[key].ConnectionString;
            return ctx;
        }
    }
}