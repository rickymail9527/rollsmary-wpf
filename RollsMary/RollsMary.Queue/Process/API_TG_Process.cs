using RollsMary.Queue.DataContext;
using System;
using System.Xml;
using Newtonsoft.Json;
using RollsMary.Data.RequestModels.WebApi;
using RollsMary.Queue.Helper;

namespace RollsMary.Queue {
    public partial class ApiProcess {
        public void ProcessTG(object data) {
            var _apiLog = data as GetApiLogQueueResult;
            string __res = string.Empty;           
                try {                   
                    __res = PostDataToRESTSimple(_apiLog.wQueryStr, _apiLog.wPostData);
                    _apiLog.wResponse = __res;
                    TG_WalletRp _rp = JsonConvert.DeserializeObject<TG_WalletRp>(__res);

                    if (_rp !=null && _rp.Status == 1)
                        _apiLog.wStatus = "C";                 
                    else 
                        _apiLog.wFailCnt = _apiLog.wFailCnt + 1;   
                  
                    _apiLog.wUpdDt = DateTime.UtcNow.AddHours(8);
                }
                catch (Exception ex) {
                _apiLog.wFailCnt = _apiLog.wFailCnt + 1;
                    _apiLog.wResponse = (string.IsNullOrEmpty(__res) ? "" : __res + Environment.NewLine + Environment.NewLine) +
                        ex.Message + Environment.NewLine + Environment.NewLine +
                        (ex.InnerException == null ? "" : ex.InnerException.ToString()) + Environment.NewLine + Environment.NewLine +
                        ex.StackTrace;
                    WriteTestLog("Enhandled Exception: [" + _apiLog.wApiName + "]" + _apiLog.wResponse);                
                }
                __info.UpdateApiLog(_apiLog);     

        }
        private class TG_WalletRp {
            public int Status { get; set; }
            public string Code { get; set; }
            public string Message { get; set; }

        }
    }
}
