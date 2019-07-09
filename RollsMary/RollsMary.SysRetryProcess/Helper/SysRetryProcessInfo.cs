using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.SysRetryProcess.Helper {
    public static class SysRetryProcessInfo {
        private static Dictionary<long, string> __SysRetryProcessDoneList = new Dictionary<long, string>();
        /// <summary>
        /// 已經Done的加入這個位置，避免重覆處理
        /// </summary>
        public static Dictionary<long, string> SysRetryProcessDoneList {
            get { return __SysRetryProcessDoneList; }
            set { __SysRetryProcessDoneList = value; }
        }

        public static bool AddApiLogDone(long pRowID, string pResponse) {
            if (__SysRetryProcessDoneList.ContainsKey(pRowID)) {
                return false;
            }
            __SysRetryProcessDoneList.Add(pRowID, pResponse);
            return true;
        }
    }
}
