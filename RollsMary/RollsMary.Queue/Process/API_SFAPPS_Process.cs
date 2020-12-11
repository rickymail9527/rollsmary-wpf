using Newtonsoft.Json;
using RollsMary.Queue.DataContext;
using RollsMary.Queue.Helper;
using RollsMary.Queue.Model.Api.RequestModels;
using RollsMary.Share;
using RollsMary.Share.Helper;
using System;

namespace RollsMary.Queue {
    public partial class ApiProcess {
        public void ProcessApiSFAppsAgentMessage(object data) {
            GetApiLogQueueResult _apiLog = data as GetApiLogQueueResult;
            try {
                AgentMessageRt _rt = JsonConvert.DeserializeObject<AgentMessageRt>(_apiLog.wPostData);

                CallApiRpMsg _apiRtn = Utils.CallApi<CallApiRpMsg>(_apiLog.wQueryStr, "/api/mary/agent/notification/message", _rt, 60000);

                if (_apiRtn != null && !string.IsNullOrEmpty(_apiRtn.message)) {
                    _apiLog.wFailCnt = _apiLog.wFailCnt + 1;
                    _apiLog.wResponse = _apiRtn.message;
                } else {
                    _apiLog.wStatus = "C";
                }
                _apiLog.wUpdDt = DateTime.UtcNow.AddHours(8);

            } catch (Exception _ex) {
                _apiLog.wFailCnt = _apiLog.wFailCnt + 1;
                _apiLog.wResponse = QueueUtil.GetPostExceptionResponse("Err", _ex);

                //WriteTestLog("Enhandled Exception: [" + _apiLog.wApiName + "]" + _apiLog.wResponse);
            }
            __info.UpdateApiLog(_apiLog);

        }
    }
}
