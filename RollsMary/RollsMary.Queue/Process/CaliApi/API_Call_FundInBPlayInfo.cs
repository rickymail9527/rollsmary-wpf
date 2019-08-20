using Newtonsoft.Json;
using RollsMary.Queue.DataContext;
using RollsMary.Queue.Helper;
using RollsMary.Queue.Model.Api.RequestModels;
using RollsMary.Share;
using RollsMary.Share.Helper;
using System;

namespace RollsMary.Queue {
    public partial class ApiProcess {
        public void ProcssFundInBPlayInfo(object data) {
            GetApiLogQueueResult _apiLog = data as GetApiLogQueueResult;
            try {
                GetFundInBPlayInfoResult _result = __info.GetFundInBPlayInfo(_apiLog.wReferRID);
                FundInBPlayInfoRt _rt = new FundInBPlayInfoRt();
                _rt.admissionId = _result.AdmissionID;
                _rt.bPlayRatio = _result.BPlayRatio;
                _rt.bPlayRefNo = _result.BPlayRefNo;
                _rt.operateRefNo = _result.OperateRefNo;
                _apiLog.wPostData = JsonConvert.SerializeObject(_rt);

                CallApiRpMsg _apiRtn = Utils.CallApi<CallApiRpMsg>(_apiLog.wQueryStr, "/api/v3/common/fundInBPlayInfo", _rt);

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

                WriteTestLog("Enhandled Exception: [" + _apiLog.wApiName + "]" + _apiLog.wResponse);
            }
            __info.UpdateApiLog(_apiLog);

        }
    }
}
