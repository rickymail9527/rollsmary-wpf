using RollsMary.Queue.DataContext;
using System;

namespace RollsMary.Queue {
    public partial class ApiProcess {
        public void ProcessV2ArticleSMS(object data) {
            var _apiLog = data as GetApiLogQueueResult;
            string __res = string.Empty;
            try {
                __res = PostDataToRESTSimple(_apiLog.wQueryStr, _apiLog.wPostData, false, "", null, _apiLog.wQueueType);
                _apiLog.wResponse = __res;
                if (__res.Contains("Success"))
                    _apiLog.wStatus = "C";
                else if (__res.Contains("code") && __res.Contains("0") && __res.Contains("result") && __res.Contains("null"))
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
