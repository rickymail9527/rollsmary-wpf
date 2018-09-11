using RollsMary.Queue.DataContext;
using System;

namespace RollsMary.Queue {
    public partial class ApiProcess {
        public void ProcessOtherUpdateForeignExpType_FromCRM(object data) {
            var _apiLog = data as GetApiLogQueueResult;
            string __res = string.Empty;
            string __postData = string.Empty;
            try {
                /* exec spa.WriteApiLog 10, 'updateForeignExpType_FromCRM', '', '', 'O', 'Rollex', '', 0, 0, 'O', NULL, 0, ''
                       select * from Rollex_Sync.dbo.eAPILog Where wApiName='updateForeignExpType_FromCRM'
                     */
                //ObjectParameter _rtnCode = new ObjectParameter("pRtnCode", typeof(int));
                //ObjectParameter _errMessage = new ObjectParameter("pErrMessage", typeof(string));
                int? _rtnCode = 0;
                string _errMessage = "";
                __res += __wsCrm.GetExpenseType();
                __info.ForeignExpTypeUpdate(__res, ref _rtnCode, ref _errMessage);

                _apiLog.wStatus = "O";
                if (_rtnCode != null) {
                    if (_rtnCode.Value.ToString() == "0") {
                        _apiLog.wStatus = "C";
                    }
                }
                if (_apiLog.wStatus == "O") _apiLog.wFailCnt += 1;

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
