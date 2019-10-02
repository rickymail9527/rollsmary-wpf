using RollsMary.Queue.DataContext;
using System;

namespace RollsMary.Queue {
    public partial class ApiProcess {
        public void ProcessSyncOpSettle(object data) {
            var _apiLog = data as GetApiLogQueueResult;
            string __res = string.Empty;
            try {
                int? _errCode = 0;
                string _errMsg = string.Empty;

                __info.spaSyncOperateSettle(DateTime.UtcNow.AddHours(8), ref _errCode, ref _errMsg);

                if (_errMsg == "OK")
                    _apiLog.wStatus = "C";
                else
                    _apiLog.wFailCnt = _apiLog.wFailCnt + 1;

                _apiLog.wResponse = __res;
                _apiLog.wUpdDt = DateTime.UtcNow.AddHours(8);
            } catch (Exception ex) {
                _apiLog.wFailCnt = _apiLog.wFailCnt + 1;
                _apiLog.wResponse = (string.IsNullOrEmpty(__res) ? "" : __res + Environment.NewLine + Environment.NewLine) +
                    ex.Message + Environment.NewLine + Environment.NewLine +
                    (ex.InnerException == null ? "" : ex.InnerException.ToString()) + Environment.NewLine + Environment.NewLine +
                    ex.StackTrace;
                WriteTestLog("Enhandled Exception: [" + _apiLog.wApiName + "]" + _apiLog.wResponse);
            }
            __info.UpdateApiLog(_apiLog);

        }

    }
}
