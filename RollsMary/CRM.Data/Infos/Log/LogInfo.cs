using System;
using System.Data.Linq.LogDataContext;

namespace CRM.Data.Infos.Log {
    public class LogInfo {
        private string connectionString = CRM.Data.Properties.Settings.Default.RollsMaryConnectionString;

        public void WriteRequestLog(string pDBName, string pIISName, int pThreadID, string pType, string pModuleName, string pOperateName, string pParams, long pDataLength, TimeSpan pTimeSpent, string pTraceID, string pIP, DateTime pClientRtDt, string pTraceRemark) {
            try {
                using (LogDataContext _dc = new LogDataContext(connectionString)) {
                    _dc.WriteRequestLog(pDBName, pIISName, pThreadID, pType, pModuleName, pOperateName, pParams, (Int64)pTimeSpent.TotalMilliseconds, pDataLength, pTimeSpent, pTraceID, pIP, pClientRtDt, pTraceRemark);
                }
            } catch (Exception) {
                //do nothing
            }
        }
    }
}
