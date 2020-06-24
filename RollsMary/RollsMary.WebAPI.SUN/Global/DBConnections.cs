using System.Configuration;

namespace RollsMary.WebAPI.SUN.Global {
    public static class DBConnections {
        public static readonly string ROLLSMARY_WRITE_CONNECTION = ConfigurationManager.ConnectionStrings["RollsMaryConnectionString"] == null ? string.Empty : ConfigurationManager.ConnectionStrings["RollsMaryConnectionString"].ConnectionString;
        public static readonly string ROLLSMARY_API_READONLY_CONNECTION = ConfigurationManager.ConnectionStrings["RollsMaryApiConnectionString"] == null ? string.Empty : ConfigurationManager.ConnectionStrings["RollsMaryApiConnectionString"].ConnectionString;
        public static readonly string ROLLSMARY_DOC_API_READONLY_CONNECTION = ConfigurationManager.ConnectionStrings["RollsMaryDocApiConnectionString"] == null ? string.Empty : ConfigurationManager.ConnectionStrings["RollsMaryDocApiConnectionString"].ConnectionString;
        public static readonly string SUNERP_API_READONLY_CONNECTION = ConfigurationManager.ConnectionStrings["SUNERPApiConnectionString"] == null ? string.Empty : ConfigurationManager.ConnectionStrings["SUNERPApiConnectionString"].ConnectionString;
        public static readonly string SUNERP_WRITE_CONNECTION = ConfigurationManager.ConnectionStrings["SUNERPConnectionString"] == null ? string.Empty : ConfigurationManager.ConnectionStrings["SUNERPConnectionString"].ConnectionString;
    }
}