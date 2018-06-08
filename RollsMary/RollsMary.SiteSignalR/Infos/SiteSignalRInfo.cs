using RollsMary.SiteSignalR.DataContext;
using System;
using System.Collections.Generic;
using System.Configuration;
using System.Linq;

namespace RollsMary.SiteSignalR {
    public class SiteSignalRInfo {
        //private static string connectionString = Properties.Settings.Default.RollsMaryConnectionString;

        private const string RM_CONNECTION_STR = "RollsMary.Data.Properties.Settings.RollsMaryConnectionString";

        private static string connectionString = ConfigurationManager.ConnectionStrings[RM_CONNECTION_STR].ConnectionString;

        public static List<GetChangeUpdatedIISResult> GetChangeUpdatedIIS(DateTime pDate) {
            List<GetChangeUpdatedIISResult> _rtnList = new List<GetChangeUpdatedIISResult>();
            try {
                using (SiteSignalRDataContext _dc = new SiteSignalRDataContext(connectionString)) {
                    _rtnList = _dc.GetChangeUpdatedIIS(pDate).ToList();

                    return _rtnList;
                }
            } catch (Exception _ex) {
                Console.WriteLine(_ex.ToString());
                throw _ex;
            }
        }
    }
}
