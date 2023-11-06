using Newtonsoft.Json;
using RollsMary.Queue.DataContext;
using RollsMary.Queue.Helper;
using RollsMary.Queue.Model;
using RollsMary.Share.Global.Constants;
using RollsMary.Web.Models;
using System;
using System.Collections.Generic;
using System.Linq;

namespace RollsMary.Queue {
    public partial class ApiProcess {
        public void ProcessCaliApiCustWinLossTran(object data) {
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
                    ApiVwCustWinLossTranDisplay _apiWinLossTran = new ApiVwCustWinLossTranDisplay();
                    GetCustWinLossTranDisplay_ByRowID_QueueResult _winLossTran = __info.GetCustWinLossTranDisplay_ByRowID_Queue(_apiLog.wReferRID);
                    Dictionary<string, string> _dict = new Dictionary<string, string>();
                    if (_winLossTran != null) {
                        ApiUtil.CopyClassProperties(_winLossTran, _apiWinLossTran, true);
                        string _action = GetActionFromPostData(_apiLog.wPostData);
                        _apiWinLossTran.wImportCustRid = _winLossTran.wCustomerRid;
                        _apiWinLossTran.wImportCustName = _winLossTran.wCustName;
                        _dict.Add("data", JsonConvert.SerializeObject(_apiWinLossTran));
                        _dict.Add("system_id", ApiUtil.SuncityToCaliSystemId);
                        _dict.Add("license_key", ApiUtil.SuncityToCaliLicenseKey);
                        _dict.Add("action", _action);
                        GetRollTran_ByTranNoAgentCodeIn_QueueResult _rollTran = __info.GetRollTran_ByTranNoAgentCodeIn_Queue(_winLossTran.wRollTranNo, _winLossTran.wAgentCodeIn).FirstOrDefault();
                        if (_rollTran != null) {
                            ApiRollTran _apiRollTran = new ApiRollTran();
                            ApiUtil.CopyClassProperties(_rollTran, _apiRollTran, true);
                            _dict.Add("data_rolltran", JsonConvert.SerializeObject(_apiRollTran));
                        }

                        if (_dict.Count > 0) {
                            _postData = CreateFormattedPostRequest(_dict);
                        }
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
