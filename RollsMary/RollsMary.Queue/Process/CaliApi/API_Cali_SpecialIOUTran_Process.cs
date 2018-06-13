using Newtonsoft.Json;
using RollsMary.Queue.DataContext;
using RollsMary.Queue.Helper;
using RollsMary.Queue.Model;
using RollsMary.Share.Global.Constants;
using RollsMary.Web.Models;
using System;

namespace RollsMary.Queue {
    public partial class ApiProcess {
        public void ProcessCaliApiSpecialIOUTran(object data) {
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
                    ApiSpecialIOUTran _apiSpecIOUTran = new ApiSpecialIOUTran();
                    //舊代碼 vwSpecialIOUTran _specIOUTran = pDb.vwSpecialIOUTrans.Where(c => c.RowID == _apiLog.wReferRID).FirstOrDefault();
                    GetSpecialIOUTran_View_ByRowID_QueueResult _specIOUTran = __info.GetSpecialIOUTran_View_ByRowID_Queue(_apiLog.wReferRID);
                    if (_specIOUTran != null) {
                        ApiUtil.CopyClassProperties(_specIOUTran, _apiSpecIOUTran, true);
                        _apiSpecIOUTran.wImportCustName = _specIOUTran.wBorrower;
                        _apiSpecIOUTran.wImportCustRid = _specIOUTran.wCustomerRowID;
                        string _action = GetActionFromPostData(_apiLog.wPostData);
                        _postData =  CreateFormattedPostRequest(ApiUtil.GetPostDataDictionary(JsonConvert.SerializeObject(_apiSpecIOUTran), _action));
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
