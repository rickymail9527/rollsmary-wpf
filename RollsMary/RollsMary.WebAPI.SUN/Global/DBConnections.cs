using System;
using System.Collections.Generic;
using System.Configuration;
using System.Linq;
using System.Web;

namespace RollsMary.WebAPI.SUN.Global
{
    public static class DBConnections
    {
        public static readonly string ROLLSMARY_WRITE_CONNECTION = ConfigurationManager.ConnectionStrings["RollsMaryConnectionString"] == null ? "" : ConfigurationManager.ConnectionStrings["RollsMaryConnectionString"].ConnectionString;
        public static readonly string ROLLSMARY_API_READONLY_CONNECTION = ConfigurationManager.ConnectionStrings["RollsMaryApiConnectionString"] == null ? "" : ConfigurationManager.ConnectionStrings["RollsMaryApiConnectionString"].ConnectionString;
        public static readonly string ROLLSMARY_DOC_API_READONLY_CONNECTION = ConfigurationManager.ConnectionStrings["RollsMaryDocApiConnectionString"] == null ? "" : ConfigurationManager.ConnectionStrings["RollsMaryDocApiConnectionString"].ConnectionString;      
        public static readonly string SUNERP_API_READONLY_CONNECTION = ConfigurationManager.ConnectionStrings["SUNERPApiConnectionString"] == null ? "" : ConfigurationManager.ConnectionStrings["SUNERPApiConnectionString"].ConnectionString;
        public static readonly string SUNERP_WRITE_CONNECTION = ConfigurationManager.ConnectionStrings["SUNERPConnectionString"] == null ? "" : ConfigurationManager.ConnectionStrings["SUNERPConnectionString"].ConnectionString;
    }
}