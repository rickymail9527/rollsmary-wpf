using System;
using System.Data.Linq.LogDataContext;

namespace CRM.Data.Infos.Log {
    public class LogInfo {
        private string connectionString = CRM.Data.Properties.Settings.Default.RollsMaryConnectionString;

        public void WriteRequestLog(string pIISName, int pTheadID, string pType, string pOperateName, string pParams, TimeSpan pTimeSpent) {
            try {
                using (LogDataContext _dc = new LogDataContext(connectionString)) {
                    _dc.WriteRequestLog(pIISName, pTheadID, pType, pOperateName, pParams, pTimeSpent);
                }
            } catch (Exception) {
                //do nothing
            }
        }
    }
}
