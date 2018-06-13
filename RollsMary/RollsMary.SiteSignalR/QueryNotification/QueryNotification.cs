using RollsMary.Share;
using RollsMary.Share.Global.Constants;
using RollsMary.SiteSignalR.Model;
using System;
using System.Data.SqlClient;

namespace RollsMary.SiteSignalR.QueryNotification {
    public class Core {
        //private const string RM_CONNECTION_STR = "RollsMary.Data.Properties.Settings.RollsMaryConnectionString";

        private QueryListenerModel __nameToQueryListener;
        //private string __connectionStr = ConfigurationManager.ConnectionStrings[RM_CONNECTION_STR].ConnectionString;
        private string __connectionStr = Utils.GetConnectionString(CONNECTION_STRING_TYPE.ROLLSMARYCONNECTIONSTRING);
        private bool __disposed = false;

        ~Core() { // finalizer
            Dispose();
        }

        public void Dispose() {
            // This object will be cleaned up by the Dispose method.
            // Therefore, you should call GC.SupressFinalize to
            // take this object off the finalization queue
            // and prevent finalization code for this object
            // from executing a second time.
            if (__disposed)
                return;

            __disposed = true;
            SqlDependency.Stop(__connectionStr);

            GC.SuppressFinalize(this);
        }

        public Core() {
            if (string.IsNullOrEmpty(__connectionStr))
                throw new Exception("Invalid Broker Connection String");

            SqlDependency.Stop(__connectionStr);
            SqlDependency.Start(__connectionStr);

            __nameToQueryListener = new QueryListenerModel(__connectionStr);
        }
    }
}
