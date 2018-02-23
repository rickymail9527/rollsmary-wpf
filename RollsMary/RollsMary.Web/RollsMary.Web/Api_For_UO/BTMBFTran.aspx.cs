using RollsMary.Data.DataContext.WebApiContext;
using RollsMary.Data.Infos.WebApi;
using RollsMary.Data.RequestModels.WebApi;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Web.Helpers;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Linq;
using System.Xml.Linq;

namespace RollsMary.WebAPI.Api_For_UO {
    public partial class BTMBFTran : System.Web.UI.Page {
        WebApiInfo _webApiInfo = new WebApiInfo();
        //RollsMary.Data.Infos.Base.BaseInfo _baseInfo = new Data.Infos.Base.BaseInfo();
        NameValueCollection __valCollect;

        XElement __responseXml = new XElement("Empty");

        string __systemId = string.Empty;
        string __licenseKey = string.Empty;
        string __apiName = string.Empty;
        string __agentCode = string.Empty;
        string __agentCodeIn = string.Empty;
        string __cardNo = string.Empty;
        int __compNo = 0;
        decimal __amount;
        DateTime __txTime;
        string __expType = string.Empty;
        string __currCode = string.Empty;
        string __lineGrp = string.Empty;

        int __errCode = 0;
        string __errMsg = string.Empty;

        int? _errCode_wcf = 0;
        string _errMsg_wcf = "";

        protected void Page_Load(object sender, EventArgs e) {
            DateTime __startCallDate = DateTime.Now;
            WebApiLogUtil _logUtil = new WebApiLogUtil();
            // ***** For Elite Card (No Use Now) ******* //
            if (!IsPostBack) {
                try {
                    string _postData = string.Empty;
                    if (Request.Form.Count > 0) {
                        __valCollect = Request.Form;
                        foreach (string _key in Request.Form.AllKeys) {
                            _postData += string.Format("{0}={1}&", _key, Request.Form.GetValues(_key)[0]);
                        }
                    } else
                        __valCollect = SysUtil.Decrpt_And_Convert(Request.RawUrl, false);

                    if (__valCollect["systemId"] is string) __systemId = __valCollect["systemId"].ToString();
                    if (__valCollect["licenseKey"] is string) __licenseKey = __valCollect["licenseKey"].ToString();
                    if (__valCollect["apiName"] is string) __apiName = __valCollect["apiName"].ToString();
                    if (__valCollect["agentCode"] is string) __agentCode = __valCollect["agentCode"].ToString();
                    if (__valCollect["cardNo"] is string) __cardNo = __valCollect["cardNo"].ToString();
                    if (__valCollect["compNo"] is string) int.TryParse(__valCollect["compNo"].ToString(), out __compNo);
                    if (__valCollect["amount"] is string) decimal.TryParse(__valCollect["amount"].ToString(), out __amount);
                    if (__valCollect["expType"] is string) __expType = __valCollect["expType"].ToString();
                    if (__valCollect["currCode"] is string) __currCode = __valCollect["currCode"].ToString();

                    WriteApiLogRt _log = new WriteApiLogRt() {
                        pCompNo = __compNo,
                        pSrc = "BTM",
                        pPostData = _postData,
                        pTranType = "I",
                        pFailCnt = 0,
                        pStatus = "O",
                        pApiName = __apiName,
                        pQueryStr = SysUtil.Decrpt_And_ConvertToString(Request.RawUrl, false),

                    };

                    if (SysUtil.IsApiLicense_Ok(__systemId, __licenseKey) || true) {


                        if (__expType == "外消費") {
                            __errCode = 2;
                            __errMsg = "REQUEST NOT FOR 外消費";
                        } else if (string.IsNullOrEmpty(__currCode)) {
                            __errCode = 2;
                            __errMsg = "Required parameter missing:currCode";

                        } else {
                            GetAgentPointExp_V2();
                        }

                    } else {
                        __errCode = 2;
                        __errMsg = "No Access Right";
                    }

                    SetResponseXml(__errCode, __errMsg);

                    _log.pResponse = __responseXml.ToString();
                    //__wcfSync.InserteAPILog(_log);
                    //__wcf.WriteApiLog(98, _log.wApiName, _log.wQueryStr, _log.wPostData, _log.wTranType, _log.wSrc, _log.wResponse, _log.wReferRID);

                    _webApiInfo.WriteApiLog(_log, ref _errCode_wcf, ref _errMsg_wcf);
                    //Log
                    _logUtil.LogApi("BTMBFTran", __startCallDate, __valCollect, __responseXml);
                    Response.Write(__responseXml.ToString());
                } catch (Exception ex) {
                    string _responseStr = "[Err]" + ex.Message + "\r\n" + ex.StackTrace + "\r\n";
                    Response.Write(string.Format("{0}\t{1}\r\n{2}\r\n\r\n", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME), "", _responseStr));
                    _logUtil.LogApi("BTMBFTran", __startCallDate, __valCollect, string.Empty, ex);
                }
            }
        }

        private void GetAgentPointExp_V2() {

            decimal _totalAmount = 0;
            string _yearMth = DateTime.UtcNow.AddHours(8).ToString("yyyyMM");

            if (!string.IsNullOrEmpty(__agentCode)) {
                List<GetAgentByCodeResult> _mAgent = _webApiInfo.GetAgentByCode(new GetAgentByCodeRt() { pAgentCode = __agentCode, pLineGrp = "" }, ref __errMsg);
                if (_mAgent.Any()) {
                    __agentCodeIn = _mAgent.Select(s => s.wAgentCodeIn).FirstOrDefault();
                    __lineGrp = _mAgent.Select(s => s.wLineGrp).FirstOrDefault();
                }
            }

            GetAgentPointExp_V2Rt _rt = new GetAgentPointExp_V2Rt() {
                pYearMth = _yearMth,
                pAgentCodeIn = __agentCodeIn,
                pLineGrp = __lineGrp
            };

            List<GetAgentPointExp_V2Result> _result = _webApiInfo.GetAgentPointExp_V2(_rt, ref _errMsg_wcf);

            if (_errMsg_wcf == "OK") {
                if (_result != null && _result.Count() > 0) {
                    List<GetAgentPointExp_V2Result> _data = new List<GetAgentPointExp_V2Result>();

                    if (__compNo > 0) {
                        _data = _result.Where(r => r.wType == "SHARE_POINT_REMAIN" && r.wLocationGrp == GetLocationGrpByCompNo()).ToList();
                    } else {
                        _data = _result.Where(r => r.wType == "SHARE_POINT_REMAIN").ToList();
                    }

                    if (_data != null && _data.Count() > 0) {
                        GetMthEndCurrListRt _getMthEndCurrListRt = new GetMthEndCurrListRt() { pYearMth = _yearMth };
                        List<GetMthEndCurrListResult> _getMthEndCurrList = _webApiInfo.GetMthEndCurrList(_getMthEndCurrListRt, ref _errMsg_wcf);

                        if (_errMsg_wcf == "OK") {
                            foreach (string _currCode in _data.GroupBy(g => g.wCurrCode).Select(s => s.Key)) {
                                decimal _fxRate = _getMthEndCurrList.Where(r => r.wCurrCode == _currCode && r.wToCurrCode == __currCode).Select(s => s.wFxRateDivideDaily).FirstOrDefault() ?? 0;
                                _totalAmount = _totalAmount + _data.Where(r => r.wCurrCode == _currCode).Sum(s => s.wAmount_Share).GetValueOrDefault() / (_fxRate == 0 ? 1 : _fxRate);

                            }
                        } else {
                            __errCode = 2;
                        }
                    }

                    if ((_totalAmount - __amount) > 0) {
                        __errCode = 0;
                        __errMsg = "SUCCESS";
                    } else {
                        __errCode = 1;
                        __errMsg = "NOT ENOUGH POINTS";
                    }


                }
            } else {
                __errCode = 2;
                __errMsg = _errMsg_wcf;
            }
        }

        private string GetLocationGrpByCompNo() {
            string _locationGrp = string.Empty;

            if (__compNo < 0) {
                return string.Empty;
            }
            List<GetCompany_ByCompNoResult> _result = _webApiInfo.GetCompany_ByCompNo(new CompNoAndAgentCodeInRt() { pCompNo = __compNo }, ref _errMsg_wcf);
            if (_errMsg_wcf == "OK") {
                if (_result != null && _result.Count() > 0) {
                    _locationGrp = _result.Select(s => s.wLocationGrp).FirstOrDefault();
                }
            } else {
                __errCode = 2;
                __errMsg = _errMsg_wcf;
            }
            return _locationGrp;
        }

        private void SetResponseXml(int errCode, string msg) {
            __responseXml = new XElement("result",
                                                   new XElement("Code", errCode),
                                                   new XElement("Msg", msg),
                                                   new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME))
                                                   );
        }





    }
}