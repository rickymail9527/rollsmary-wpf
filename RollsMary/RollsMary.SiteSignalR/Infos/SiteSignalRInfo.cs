using RollsMary.Share;
using RollsMary.Share.Global.Constants;
using RollsMary.SiteSignalR.DataContext;
using System;
using System.Collections.Generic;
using System.Linq;

namespace RollsMary.SiteSignalR {
    public class SiteSignalRInfo {
        //private static string connectionString = Properties.Settings.Default.RollsMaryConnectionString;

        //private const string RM_CONNECTION_STR = "RollsMary.Data.Properties.Settings.RollsMaryConnectionString";
        //private string connectionString = ConfigurationManager.ConnectionStrings[RM_CONNECTION_STR].ConnectionString;
        private static string connectionString = Utils.GetConnectionString(CONNECTION_STRING_TYPE.ROLLSMARYCONNECTIONSTRING);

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
