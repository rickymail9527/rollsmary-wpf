using Newtonsoft.Json;
using RollsMary.Queue.DataContext;
using RollsMary.Queue.Helper;
using RollsMary.Queue.Model;
using RollsMary.Share.Global.Constants;
using RollsMary.Web.Models;
using System;
using System.Linq;

namespace RollsMary.Queue {

    public partial class ApiProcess {
        private const string QLineDirectory = "/Api_For_Rollex/";
        private const string QLineCompShiftFileName = "RollexCompShift.aspx";
        private const string QLineSettlePeriodFileName = "RollexSettlePeriod.aspx";
        private const string QLineAgentFileName = "RollexAgent.aspx";

        /// <summary>
        /// 對CaliApi返回的結果進行處理
        /// </summary>
        private void HandleCaliResponseResult(string pResponse, ref GetApiLogQueueResult _apiLog, ref ApiCaliParamModel pParam) {
            // Response
            if (_apiLog.wApiName.StartsWith(ENUM_API_NAME.CALI_API.ToString())) {
                //Rollex 2 Rollex Api
                try {
                    ApiResult _resResult = JsonConvert.DeserializeObject<ApiResult>(pResponse);
                    if (_resResult != null && _resResult.Code == "0") {
                        _apiLog.wStatus = "C";
                        _apiLog.wUpdDt = DateTime.UtcNow.AddHours(8);
                    } else if (_resResult != null) {
                        if (_resResult.Msg.Contains("wUpLvlAgentCodeIn_Not_Exist_In_Mapping") || _resResult.Msg.Contains("AgentCodeIn_Not_Exist_In_Mapping")) {
                            //sync uplvl agent
                            try {
                                string _upLvlErrorMsg1 = _resResult.Msg;
                                pParam.pSubMsg = string.Empty;
                                string _upLvlErrorMsg2 = PostUpLvlAgent(ref _apiLog, ref pParam, _upLvlErrorMsg1, pParam.pLineGrp);
                                if (!string.IsNullOrEmpty(_upLvlErrorMsg2)) {
                                    string _upLvlErrorMsg3 = PostUpLvlAgent(ref _apiLog, ref pParam, _upLvlErrorMsg2, pParam.pLineGrp);
                                    if (!string.IsNullOrEmpty(_upLvlErrorMsg3)) {
                                        string _topLvlErrorMsg = PostUpLvlAgent(ref _apiLog, ref pParam, _upLvlErrorMsg3, pParam.pLineGrp);
                                        if (!string.IsNullOrEmpty(_topLvlErrorMsg)) {
                                            PostUpLvlAgent(ref _apiLog, ref pParam, _topLvlErrorMsg, pParam.pLineGrp);
                                        }
                                    }
                                }
                            } catch (Exception ex) {
                                pParam.pSubMsg += pParam.pSubMsg;
                                WriteEventLog(pParam.pSubMsg + QueueUtil.GetErrorMsg(ex));
                            }
                        }

                        if (_resResult.Msg.Contains("Current Period Not Found")) {
                            //sync eCompShift && mSettlePeriod
                            if (_apiLog.wApiName.Contains(ENUM_API_NAME.CALI_API_Agent.ToString())) {
                                //舊代碼 mAgent _agent = pDb.mAgent.Where(c => c.RowID == _apiLog.wReferRID).FirstOrDefault();
                                GetAgentByRowID_QueueResult _agent = __info.GetAgentByRowID_Queue(_apiLog.wReferRID);
                                if (_agent != null) {
                                    pParam.pLineGrp = _agent.wLineGrp;
                                    pParam.pCompNo = _agent.wCompNo;
                                    pParam.pCageCodeIn = _agent.wCageCodeIn;
                                }
                            }
                            WriteTestLog(LogSourceType.ApiResult, string.Format("Current Period Not Found:lineGrp={0},compNo={1},ageCodeIn={2},msg={3},", pParam.pLineGrp, pParam.pCompNo, pParam.pCageCodeIn, _resResult.Msg), _apiLog);
                            PostQLineComShiftSettlePeriodForAgent(ref _apiLog, ref pParam, pParam.pLineGrp, pParam.pCompNo, pParam.pCageCodeIn);
                            _resResult.Msg = _resResult.Msg.Replace("Current Period Not Found", "Current Period Not Found...");
                        }
                    }

                    if (_apiLog.wStatus != "C") {
                        _apiLog.wFailCnt = _apiLog.wFailCnt + 1;
                        _apiLog.wUpdDt = DateTime.UtcNow.AddHours(8);
                    }
                } catch (Exception ex) {
                    _apiLog.wFailCnt = _apiLog.wFailCnt + 1;
                    _apiLog.wUpdDt = DateTime.UtcNow.AddHours(8);
                    pParam.pSubMsg += pResponse;
                    WriteEventLog(_apiLog.wApiName + "Result:" + pResponse + ",Msg: " + ex.Message);
                }
            }// end  Response
        }

        //sync ComShift, SettlePeriod
        private void PostQLineComShiftSettlePeriodForAgent(ref GetApiLogQueueResult _apiLog, ref ApiCaliParamModel pCaliParam, string pLineGrp, int pCompNo, string pCageCodeIn) {
            try {
                if (pCompNo >= 0 && pLineGrp != null && !string.IsNullOrEmpty(pCageCodeIn)) {
                    string _yearMth = DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATE_YEARMTH);

                    //sync eCompShift
                    WriteTestLog(LogSourceType.ApiResult, string.Format("PostQLineComShiftSettlePeriodForAgent,pCompNo={0},pLineGrp={1},pCageCodeIn={2}", pCompNo, pLineGrp, pCageCodeIn), _apiLog);

                    //舊代碼 eCompShift _compShift = pDb.eCompShifts.Where(c => c.wCompNo == pCompNo && c.wCageCodeIn == pCageCodeIn).OrderByDescending(c => c.wDate).ThenByDescending(c => c.wShift).FirstOrDefault();
                    GetCompShift_FirstRow_QueueResult _compShift = __info.GetCompShift_FirstRow_Queue(pCompNo, pCageCodeIn);
                    if (_compShift != null) {
                        //sync compShift
                        ApiCompShift _apiCompShift = new ApiCompShift();
                        ApiUtil.CopyClassProperties(_compShift, _apiCompShift, true);
                        string _compShiftPostData = CreateFormattedPostRequest(ApiUtil.GetPostDataDictionary(JsonConvert.SerializeObject(_apiCompShift), "i"));
                        string _res = PostDataToRESTSimple(GetQLineNewUrl(_apiLog.wQueryStr, QLineCompShiftFileName), _compShiftPostData + (string.IsNullOrEmpty(_compShiftPostData) ? "" : "&" + "actionDatetime=" + _apiLog.wCurDateTime.Value.ToString("yyyy-MM-dd HH:mm:ss")));
                        WriteTestLog(LogSourceType.ApiResult, string.Format("PostQLineComShiftSettlePeriodForAgent,_res={0}", _res), _apiCompShift);
                        ApiResult _resResult = JsonConvert.DeserializeObject<ApiResult>(_res);
                        if (_resResult != null) {
                            if (_resResult.Code == "0") {
                                pCaliParam.pSubMsg += string.Format("Sync CompShift {0} OK,will Sync agent again", _apiCompShift.RowID);
                            } else {
                                pCaliParam.pSubMsg += "Sync CompShift:" + _apiCompShift.RowID + " failed: " + _resResult.Msg;
                            }
                        }
                        //sync settle
                        //舊代碼 mSettlePeriod _settlePeriod = pDb.mSettlePeriods.Where(c => c.wCompNo == pCompNo && c.wStartDate <= _compShift.wDate && c.wEndDate >= _compShift.wDate).FirstOrDefault();
                        GetSettlePeriod_ByCompAndDateTime_QueueResult _settlePeriod = __info.GetSettlePeriod_ByCompAndDateTime_Queue(pCompNo, pCageCodeIn, _compShift.wDate);
                        if (_settlePeriod != null) {
                            ApiSettlePeriod _apiSettlePeriod = new ApiSettlePeriod();
                            ApiUtil.CopyClassProperties(_settlePeriod, _apiSettlePeriod, true);
                            string _settlePeriodPostData = CreateFormattedPostRequest(ApiUtil.GetPostDataDictionary(JsonConvert.SerializeObject(_apiSettlePeriod), "i"));
                            _res = PostDataToRESTSimple(GetQLineNewUrl(_apiLog.wQueryStr, QLineSettlePeriodFileName), _settlePeriodPostData + (string.IsNullOrEmpty(_settlePeriodPostData) ? "" : "&" + "actionDatetime=" + _apiLog.wCurDateTime.Value.ToString("yyyy-MM-dd HH:mm:ss")));
                            WriteTestLog(LogSourceType.ApiResult, string.Format("PostQLineComShiftSettlePeriodForAgent,_res={0}", _res), _settlePeriod);
                            _resResult = JsonConvert.DeserializeObject<ApiResult>(_res);
                            if (_resResult != null) {
                                if (_resResult.Code == "0") {
                                    pCaliParam.pSubMsg += string.Format("Sync ApiSettlePeriod {0} OK,will Sync agent again", _apiSettlePeriod.RowID);
                                } else {
                                    pCaliParam.pSubMsg += "Sync SettlePeriod:" + _apiSettlePeriod.RowID + " failed," + _resResult.Msg;
                                }
                            }
                        } else {
                            pCaliParam.pSubMsg += string.Format("Sync SettlePeriod failed, mSettlePeriod is null,pCompNo:{0},pLineGrp:{1},pCageCodeIn:{2},wDate:{3};", pCompNo, pLineGrp, pCageCodeIn, _compShift.wDate);
                        }
                    }//_compShift = null
                    else {
                        pCaliParam.pSubMsg += string.Format("Sync SettlePeriod failed, eCompShift is null,pCompNo:{0},pLineGrp:{1},pCageCodeIn:{2};", pCompNo, pLineGrp, pCageCodeIn);
                    }
                } else {
                    pCaliParam.pSubMsg += string.Format("Sync SettlePeriod failed,pCompNo:{0},pLineGrp:{1},pCageCodeIn:{2};", pCompNo, pLineGrp, pCageCodeIn);
                }
            } catch (Exception ex) {
                pCaliParam.pSubMsg += string.Format("Sync SettlePeriod failed,pCompNo:{0},pLineGrp:{1},pCageCodeIn:{2},error:{3};", pCompNo, pLineGrp, pCageCodeIn, ex.Message);
            }
        }

        //sync post agent
        private string PostUpLvlAgent(ref GetApiLogQueueResult _apiLog, ref ApiCaliParamModel pParam, string _returnMsg, string _lineGrp) {
            string _upLvlRes = string.Empty;
            try {
                if (string.IsNullOrEmpty(_lineGrp)) {
                    _lineGrp = "Q";
                }
                _returnMsg = _returnMsg.Replace("wUpLvlAgentCodeIn_Not_Exist_In_Mapping", "AgentCodeIn_Not_Exist_In_Mapping");
                string _upLvlAgentCodeIn = GetAgentCodeInFromMsg(_returnMsg, ref pParam);

                if (!string.IsNullOrEmpty(_upLvlAgentCodeIn)) {
                    ApiAgent _apiAgentData = new ApiAgent();
                    //get mAgent
                    WriteTestLog("Sync _upLvlAgentCodeIn", _upLvlAgentCodeIn);
                    //舊代碼 mAgent _agent = pDb.mAgent.Where(c => c.wAgentCodeIn == _upLvlAgentCodeIn && c.wLineGrp == _lineGrp).FirstOrDefault();
                    GetAgent_ByAgentCodeIn_LineGrp_QueueResult _agent = __info.GetAgent_ByAgentCodeIn_LineGrp_Queue(_upLvlAgentCodeIn, _lineGrp);
                    if (_agent != null) {
                        ApiUtil.CopyClassProperties(_agent, _apiAgentData, true);
                        string _upLvlAgentPostData = CreateFormattedPostRequest(ApiUtil.GetPostDataDictionary(JsonConvert.SerializeObject(_apiAgentData), "i"));
                        _upLvlRes = PostDataToRESTSimple(GetQLineNewUrl(_apiLog.wQueryStr, QLineAgentFileName), _upLvlAgentPostData + (string.IsNullOrEmpty(_upLvlAgentPostData) ? "" : "&" + "actionDatetime=" + _apiLog.wCurDateTime.Value.ToString("yyyy-MM-dd HH:mm:ss")));
                        WriteTestLog("Sync _upLvlAgentCodeIn result", _upLvlRes);
                        ApiResult _upLvlResResult = JsonConvert.DeserializeObject<ApiResult>(_upLvlRes);
                        if ((_upLvlResResult != null && (_upLvlResResult.Msg.Contains("wUpLvlAgentCodeIn_Not_Exist_In_Mapping") || _upLvlResResult.Msg.Contains("AgentCodeIn_Not_Exist_In_Mapping")))) {
                            return _upLvlResResult.Msg;
                        }

                        if (_upLvlResResult != null) {
                            if (_upLvlResResult.Code == "0") {
                                pParam.pSubMsg += "Sync uplvlagent:" + _upLvlAgentCodeIn + "OK. Will sync this agent again;";
                            } else {
                                pParam.pSubMsg += "Sync uplvlagent:" + _upLvlAgentCodeIn + " " + _upLvlResResult.Msg + ";";
                            }

                            if (_upLvlResResult.Msg.Contains("Current Period Not Found")) {
                                //sync eCompShift && mSettlePeriod
                                PostQLineComShiftSettlePeriodForAgent(ref _apiLog, ref pParam, _agent.wLineGrp, _agent.wCompNo, _agent.wCageCodeIn);
                            }
                        }
                    } else {
                        //舊代碼  _agent = pDb.mAgent.Where(c => c.wAgentCodeIn == _upLvlAgentCodeIn).FirstOrDefault();
                        GetAgent_ForCaliSubMsg_ByAgentCodeIn_QueueResult _agentAllLineGrp = __info.GetAgent_ForCaliSubMsg_ByAgentCodeIn_Queue(_upLvlAgentCodeIn);
                        pParam.pSubMsg += "agent code In is null";
                        if (_agentAllLineGrp != null) {
                            pParam.pSubMsg += ",Agent LineGrp ='" + _agentAllLineGrp.wLineGrp ?? string.Empty + "'";
                        }
                    }
                }
                return string.Empty;
            } catch (Exception ex) {
                pParam.pSubMsg += string.Format("_upLvlRes:{0},{1}", _upLvlRes, QueueUtil.GetErrorMsg(ex));
                return string.Empty;
            }
        }

        private string GetAgentCodeInFromMsg(string pReturnMsg, ref ApiCaliParamModel pParam) {
            pReturnMsg = (pReturnMsg ?? string.Empty).ToLower();
            string _agentCodeIn = string.Empty;
            string _errKey = ("AgentCodeIn_Not_Exist_In_Mapping:").ToLower();
            int _keyIndex = pReturnMsg.IndexOf(_errKey);
            if (_keyIndex > 0) {
                int _startIndex = _keyIndex + _errKey.Length;
                string _codeParam = pReturnMsg.Substring(_startIndex, (pReturnMsg.Length - _startIndex));
                string[] _arr = _codeParam.Split(';');
                if (_arr.Length >= 1) {
                    pParam.pSubMsg += ";Get agent from msg:" + _arr[0];
                    return _arr[0];
                }
            }
            if (string.IsNullOrEmpty(pParam.pSubMsg)) {
                pParam.pSubMsg = string.Format("GetAgentCodeInFromMsg error:{0},{1}", _keyIndex, pReturnMsg);
            }
            return string.Empty;
        }

        private string GetQLineNewUrl(string pOtherUrl, string pFileName) {
            if (pOtherUrl.Contains(QLineDirectory)) {
                string[] _arr = pOtherUrl.Split(new[] { QLineDirectory }, StringSplitOptions.None);
                if (_arr.Count() == 2) {
                    return string.Format("{0}{1}{2}", _arr[0], QLineDirectory, pFileName);
                }
            }
            return string.Empty;
        }

        private void HandleCaliSendEmail(GetApiLogQueueResult _apiLog, string _res) {
            //send email
            if (_apiLog.wApiName.StartsWith(ENUM_API_NAME.CALI_API.ToString())) {
                try {
                    int _sendFailCnt = 3;
                    if (_apiLog.wApiName.StartsWith(ENUM_API_NAME.CALI_API_Agent.ToString()) || _apiLog.wApiName.StartsWith("CALI_API_Customer")) {
                        _sendFailCnt = 5;
                    }
                    if (_apiLog.wFailCnt > 0 && _apiLog.wFailCnt % _sendFailCnt == 0) {
                        sendEmailByGmail(
                            __info.GetSysTableValue_ByItemCode("GMAIL_ID"),
                             __info.GetSysTableValue_ByItemCode("GMAIL_PW"), "mark.yau@acsdev.net,rollex.support@acsdev.net,nick.chow@acsdev.net,marco@alliance.hk",
                         "API ERROR", "Api Name:" + _apiLog.wApiName + Environment.NewLine + "Post Data" + Environment.NewLine + _apiLog.wPostData + Environment.NewLine + Environment.NewLine + "Response:" + Environment.NewLine + _res);
                    }
                } catch (Exception ex) {
                    WriteEventLog("Outer Layer Enhandled Exception: " + ex.Message + Environment.NewLine + ex.StackTrace);
                }
            }
        }

        private string GetActionFromPostData(string _postData) {
            string _action = "i";
            _postData = (_postData ?? string.Empty).ToLower();
            if (_postData.Contains("&action=u")) {
                _action = "u";
            } else if (_postData.Contains("&action=d")) {
                _action = "d";
            }
            return _action;
        }

        private void WriteTestLog(string _msg, object obj = null) {
            WriteTestLog(LogSourceType.TestLog, _msg, obj);
        }

        private void WriteTestLog(LogSourceType pType, string _msg, object obj = null) {
            /*
            try {
                if (__timer == 90) {
                    __timer = 0;
                }
                if (__isLogHasRecord && __count == 0 && __timer != 0) {
                    return;
                }
                else {
                    if (__isTest) {
                        string _objString = string.Empty;
                        try {
                            if (obj != null && !(obj is string)) {
                                _objString = JsonConvert.SerializeObject(obj);
                            }
                            else {
                                _objString = obj.ToString();
                            }
                        }
                        catch { }
                        _msg = (_msg ?? string.Empty) + (_objString ?? string.Empty);
                        if (_msg.Length > 30000) {
                            _msg = _msg.Substring(0, 30000);
                        }
                        WriteEventLog(pType, _msg);
                        if (__isLogHasRecord && _msg.Contains("spqGetApiLogQueue count:0")) {
                            WriteEventLog(LogSourceType.TestLog, "Only write Log again when apiLog count >0, if write any way ,set config IsLogHasRecord=false");
                        }
                    }
                }
            }
            catch (Exception ex) {
            }
            */
        }
    }
}