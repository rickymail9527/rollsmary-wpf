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
        public void ProcessCaliApiRollTranDtl(object data) {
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
                    ApiVwRollTranDtl _apiRollTranDtl = new ApiVwRollTranDtl();
                    ApiRollTran _apiRollTran = new ApiRollTran();
                    Dictionary<string, string> _dict = new Dictionary<string, string>();
                    GetRollTranDtl_View_ByRowID_QueueResult _rollTranDtl = __info.GetRollTranDtl_View_ByRowID_Queue(_apiLog.wReferRID);
                    if (_rollTranDtl != null) {
                        ApiUtil.CopyClassProperties(_rollTranDtl, _apiRollTranDtl, true);
                        GetRollTranDtl_ByRowID_QueueResult _eRollTranDtl = __info.GetRollTranDtl_ByRowID_Queue(_apiLog.wReferRID);
                        if (_eRollTranDtl != null) {
                            ApiUtil.CopyClassProperties(_eRollTranDtl, _apiRollTranDtl);
                        }
                    }

                    if (_apiRollTranDtl != null) {
                        if (!string.IsNullOrEmpty(_apiRollTranDtl.wTranNo)) {
                            //舊代碼  eRollTran _rollTran = pDb.eRollTran.Where(c => c.wTranNo == _apiRollTranDtl.wTranNo).FirstOrDefault();
                            GetRollTran_ByTranNo_QueueResult _rollTran = __info.GetRollTran_ByTranNo_Queue(_apiRollTranDtl.wTranNo).FirstOrDefault();
                            if (_rollTran != null) {
                                _apiRollTranDtl.wRollTranImportRid = _rollTran.RowID;
                                ApiUtil.CopyClassProperties(_rollTran, _apiRollTran, true);
                                _dict.Add("data_rolltran", JsonConvert.SerializeObject(_apiRollTran));
                            }
                        }
                        if (_apiRollTranDtl.RowID > 0) {
                            //舊代碼 List<eRollTranDtlRatio> _rollRatioList = pDb.eRollTranDtlRatios.Where(c => c.wReferRID == _apiRollTranDtl.RowID).ToList();
                            List<GetRollTranDtlRatio_ByReferRID_QueueResult> _rollRatioList = __info.GetRollTranDtlRatio_ByReferRID_Queue(_apiRollTranDtl.RowID);
                            if (_rollRatioList != null && _rollRatioList.Count() > 0) {
                                List<ApiRollTranDtlRatio> _apiRollRatioList = new List<ApiRollTranDtlRatio>();
                                foreach (var item in _rollRatioList) {
                                    ApiRollTranDtlRatio _apiRollRatio = new ApiRollTranDtlRatio();
                                    ApiUtil.CopyClassProperties(item, _apiRollRatio, true);
                                    _apiRollRatioList.Add(_apiRollRatio);
                                    if (item.wRollTypeCode == "C") {
                                        _apiRollTranDtl.wCashAmtImportRid = item.RowID;
                                    }
                                    else if (item.wRollTypeCode == "S") {
                                        _apiRollTranDtl.wCapitalAmtImportRid = item.RowID;
                                    }
                                    else if (item.wRollTypeCode == "I") {
                                        _apiRollTranDtl.wIOUAmtImportRid = item.RowID;
                                    }
                                    else if (item.wRollTypeCode == "CI") {
                                        _apiRollTranDtl.wCIOUAmtImportRid = item.RowID;
                                    }
                                }
                                _dict.Add("data_ratiolist", JsonConvert.SerializeObject(_apiRollRatioList));
                            }
                        }
                    }
                    string _action = GetActionFromPostData(_apiLog.wPostData);
                    _dict.Add("data", JsonConvert.SerializeObject(_apiRollTranDtl));
                    _dict.Add("system_id", ApiUtil.SuncityToCaliSystemId);
                    _dict.Add("license_key", ApiUtil.SuncityToCaliLicenseKey);
                    _dict.Add("action", _action);

                    if (_dict.Count > 0) {
                        _postData =  CreateFormattedPostRequest(_dict);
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
