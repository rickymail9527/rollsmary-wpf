using RollsMary.Queue.DataContext;
using System;

namespace RollsMary.Queue {
    public partial class ApiProcess {
        public void ProcessCRMTrip(object data) {
            var _apiLog = data as GetApiLogQueueResult;
            string _msg = string.Empty;
            int? _errCode = -1;
            try {
                // _apiLog.wQueryStr 保存的是BookingType
                __info.SetApiLogProcessCRMAgentActivities(_apiLog.wReferRID ?? -1, _apiLog.wQueryStr, null, ref _errCode, ref _msg);
                if (_msg == "OK") {
                    _apiLog.wStatus = "C";
                } else {
                    _apiLog.wFailCnt = _apiLog.wFailCnt + 1;
                    _apiLog.wResponse = _msg;
                }
            } catch (Exception _ex) {
                _apiLog.wFailCnt = _apiLog.wFailCnt + 1;
                _apiLog.wResponse = _ex.Message;
                WriteTestLog("Enhandled Exception: [" + _apiLog.wApiName + "]" + _apiLog.wResponse);
            }
            __info.UpdateApiLog(_apiLog);
        }
    }
}
