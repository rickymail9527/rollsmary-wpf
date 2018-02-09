using RollsMary.Queue.DataContext;
using RollsMary.Queue.Helper;
using System;
using System.Linq;

namespace RollsMary.Queue {
    public partial class ApiProcess {
        public void ProcessSendCRMTripSMS(object data) {
            var _apiLog = data as GetApiLogQueueResult;
            string __res = string.Empty;
            //foreach (var _apiLog in list) {
            try {
                var _rtn = PostDataToSunPeopleSMS(_apiLog);
                __res = _rtn.wResponse;

                //update eSMSDtl status
                GetSMSDtl_QueueResult _smsDtl = __info.GetSMSDtl(_apiLog.wReferRID).FirstOrDefault();
                _smsDtl.wStatus = _rtn.wStatus == "C" ? "A1" : "F";
                __info.SetSMSDtl(_smsDtl.RowID, _smsDtl.wTranID, _smsDtl.wStatus);

                _apiLog.wStatus = _rtn.wStatus;

                _apiLog.wResponse = __res;
                _apiLog.wUpdDt = DateTime.UtcNow.AddHours(8);
                if (_rtn.wStatus == "C") {
                    QueueInfo.AddApiLogDone(_apiLog.RowID, __res);
                }
            } catch (Exception ex) {
                _apiLog.wFailCnt = _apiLog.wFailCnt + 1;

                _apiLog.wResponse = "Catch " + (string.IsNullOrEmpty(__res) ? "" : __res + Environment.NewLine + Environment.NewLine) +
                    ex.Message + Environment.NewLine + Environment.NewLine +
                    (ex.InnerException == null ? "" : ex.InnerException.ToString()) + Environment.NewLine + Environment.NewLine +
                    ex.StackTrace;
                LogUtil.Log(LogType.Error, ex, _apiLog, "Error To Call SunPeopleSMS");

                //WriteEventLog("Enhandled Exception: [" + _apiLog.wApiName + "]" + _apiLog.wResponse);
            }

            __info.UpdateApiLog(_apiLog);
            //}
        }
    }
}
