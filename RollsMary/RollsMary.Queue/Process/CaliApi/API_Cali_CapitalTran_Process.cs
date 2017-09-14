using Newtonsoft.Json;
using RollsMary.Queue.DataContext;
using RollsMary.Queue.Helper;
using RollsMary.Queue.Model;
using RollsMary.Share.Global.Constants;
using RollsMary.Web.Models;
using System;

namespace RollsMary.Queue {
    public partial class ApiProcess {
        public void ProcessCaliApiCapitalTran(object data) {
            GetApiLogQueueResult _apiLog = data as GetApiLogQueueResult;
            //用于保存subMsg等信息, 用于HandleCaliResponseResult處理
            ApiCaliParamModel _param = new ApiCaliParamModel();
            string _res = string.Empty;
            string _postData = string.Empty;
            try {
                //Get Data & Post
                #region "Get Post Data"
                try {
                    //Get Post Data
                    ApiCapitalTran _apiCapitalTran = new ApiCapitalTran();
                    GetCapitalTran_ByRowID_QueueResult _capTran = __info.GetCapitalTran_ByRowID_Queue(_apiLog.wReferRID);
                    if (_capTran != null) {
                        ApiUtil.CopyClassProperties(_capTran, _apiCapitalTran, true);
                        string _action = GetActionFromPostData(_apiLog.wPostData);
                        _apiCapitalTran.wImportCustRid = _capTran.wCustomerRid;
                        _apiCapitalTran.wImportCustName = _capTran.wDepositor;
                        GetCustomer_ByRowID_QueueResult _cust = __info.GetCustomer_ByRowID_Queue(_capTran.wCustomerRid);
                        if (_cust != null) {
                            _apiCapitalTran.wImportCustName = _cust.wCustCName;
                        }
                        _postData =  CreateFormattedPostRequest(ApiUtil.GetPostDataDictionary(JsonConvert.SerializeObject(_apiCapitalTran), _action));

                    }

                }//end  Get Post Data
                catch (Exception _ex) {
                    WriteEventLog(_ex.Message);
                }
                #endregion

                if (!string.IsNullOrEmpty(_postData)) {
                    _apiLog.wPostData = _postData;
                }

                //post
                _res = PostDataToRESTSimple(_apiLog.wQueryStr, _apiLog.wPostData + (string.IsNullOrEmpty(_apiLog.wPostData) ? "" : "&fromRollexSVC=1&" + "actionDatetime=" + _apiLog.wCurDateTime.Value.ToString(ConstantString.STR_DATETIME)));
                _apiLog.wResponse = _res;

                WriteTestLog(LogSourceType.ApiResult, _res);

                //handler res
                HandleCaliResponseResult(_res, ref _apiLog, ref _param);

                _apiLog.wUpdDt = DateTime.UtcNow.AddHours(8);

            }
            catch (Exception _ex) {
                _apiLog.wFailCnt = _apiLog.wFailCnt + 1;
                _apiLog.wResponse = QueueUtil.GetPostExceptionResponse(_res, _ex);
                WriteTestLog("Enhandled Exception: [" + _apiLog.wApiName + "]" + _apiLog.wResponse);
            }

            //send email
            HandleCaliSendEmail(_apiLog, _res);

            //Log
            string _newResponse = QueueUtil.GetCaliUpdateLogResponse(_param.pSubMsg, _apiLog.wResponse);
            __info.UpdateApiLog(_apiLog);

        }
    }
}
