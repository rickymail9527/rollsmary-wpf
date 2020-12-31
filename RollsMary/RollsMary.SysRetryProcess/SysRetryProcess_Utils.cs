using RollsMary.SysRetryProcess.Helper;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.SysRetryProcess {
    public partial class ApiProcess {
        private void WriteEventLog(LogSourceType pType, string pMsg) {
            try {
                pMsg = pMsg ?? string.Empty;
                //修改爲NLog
                SysRetryProcessUtil.WriteLog(pMsg);
            } catch (Exception ex) {

            }
        }
    }
}
