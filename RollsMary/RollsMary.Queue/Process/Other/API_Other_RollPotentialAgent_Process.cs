using RollsMary.Queue.DataContext;
using System;

namespace RollsMary.Queue {
    public partial class ApiProcess {
        public void ProcessOtherRollPotentialAgent(object data) {
            var _apiLog = data as GetApiLogQueueResult;
            string __res = string.Empty;
            string __postData = string.Empty;
            try {
                if (string.IsNullOrEmpty(_apiLog.wQueryStr)) {
                    _apiLog.wStatus = "C";
                    _apiLog.wResponse = "spqGetRollPotentialAgentCheck return nothing";
                }
                else {
                    __postData = _apiLog.wQueryStr;
                    _apiLog.wPostData = __postData;
                    __res += __wsCrm.ContactCheckIn(__postData) + Environment.NewLine;
                    _apiLog.wStatus = getApiSucessOrNot(__res, _apiLog.wApiName);
                    if (_apiLog.wStatus == "O") _apiLog.wFailCnt += 1;
                }

                if (!string.IsNullOrEmpty(__postData))
                    _apiLog.wPostData = __postData;

                _apiLog.wResponse = __res;
                _apiLog.wUpdDt = DateTime.UtcNow.AddHours(8);
            }
            catch (Exception ex) {
                _apiLog.wFailCnt = _apiLog.wFailCnt + 1;

                _apiLog.wResponse = (string.IsNullOrEmpty(__res) ? "" : __res + Environment.NewLine + Environment.NewLine) +
                    ex.Message + Environment.NewLine + Environment.NewLine +
                    (ex.InnerException == null ? "" : ex.InnerException.ToString()) + Environment.NewLine + Environment.NewLine +
                    ex.StackTrace;

                //WriteEventLog("Enhandled Exception: [" + _apiLog.wApiName + "]" + _apiLog.wResponse);
            }

              __info.UpdateApiLog(_apiLog);
        }
    }
}
