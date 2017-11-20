using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;

using System.Collections.Specialized;
using System.IO;
using System.Xml;
using System.Xml.Linq;
using System.Globalization;
using RollsMary.Share;
using RollsMary.Web.Helpers;
using RollsMary.Data.RequestModels.WebApi;
using RollsMary.Data.DataContext.WebApiContext;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;

namespace RollsMary.Web.Api_For_CRM {
    public partial class ReloadAgentList : System.Web.UI.Page {
        NameValueCollection __valCollect;
        XElement __responseXml = new XElement("Empty");
        ApiUtil _util = new ApiUtil();
        int? __errCode = 0;
        string __errMsg = String.Empty;

        protected void Page_Load(object sender, EventArgs e) {
            DateTime __startCallDate = DateTime.Now;
            WebApiLogUtil _logUtil = new WebApiLogUtil();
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

                    string _agentCode = "";
                    string _showAuthorize = "N";
                    if (__valCollect["agentCode"] is string) _agentCode = __valCollect["agentCode"].ToString().ToUpper();
                    if (__valCollect["showauthorized"] is string) _showAuthorize = __valCollect["showauthorized"].ToString().ToUpper();

                    if (string.IsNullOrEmpty(_agentCode)) return;

                    Data.Infos.WebApi.WebApiInfo _webApiInfo = new Data.Infos.WebApi.WebApiInfo();
                    List<GetCRMAgentResult> _mAgentLst = _webApiInfo.GetCRMAgent(new GetCRMAgentRt() { pShowAuthorize = _showAuthorize, pAgentCode = _agentCode }, ref __errMsg);

                    // New Method, Batch Sync
                    string _strAuthXML = string.Empty;
                    string _strAgentXML = string.Empty;
                    RollsMary.Data.WS_CRM.SCCRMAPISoapClient _wsCRM = new RollsMary.Data.WS_CRM.SCCRMAPISoapClient();
                    string _res = string.Empty;

                    List<GetCRMAgentResult> _authLst = _mAgentLst.Where(q => q.wType == "AUTH").ToList();

                    if (_authLst.Any()) {
                        XElement _contactsAuth =
                            new XElement("contacts",
                                from p in _mAgentLst.Where(q => q.wType == "AUTH")
                                select new XElement("contact",
                                    new XElement("recordKey", p.wUpLvlAgentCodeIn),
                                    new XElement("authorizedPersons",
                                        new XElement("authorizedPerson",
                                            new XElement("authorizedKey", p.wAgentCodeIn),
                                            new XElement("type", p.wAuthIdentity),
                                            new XElement("fullName", p.wCName),
                                            new XElement("email", p.wEmail),
                                            new XElement("phone", p.wTel),
                                            new XElement("commission", p.wAuComm == 'Y' ? 1 : 0),
                                            new XElement("bill", p.wAuExp == 'Y' ? 1 : 0),
                                            new XElement("borrow", p.wAuIOU == 'Y' ? 1 : 0),
                                            new XElement("roomKey", p.wAuRoom == 'Y' ? 1 : 0),
                                            new XElement("rolling", p.wAuStoreBook == 'Y' ? 1 : 0),
                                            new XElement("ticket", p.wAuTicket == 'Y' ? 1 : 0),
                                            new XElement("dateOfBirth", p.wBirthDate == null ? "" : p.wBirthDate.Value.ToString(ConstantString.STR_DATE)),
                                            new XElement("other", p.wAuOther == 'Y' ? 1 : 0),
                                            new XElement("AuthType", p.wAuthType),
                                            new XElement("cardNo", p.wCardNo),
                                            new XElement("isNewCard", p.wIsNewCard == 1 ? "Y" : "N")
                                        )
                                    )
                                )
                            );

                        _strAuthXML = _contactsAuth.ToString();

                        if (!string.IsNullOrEmpty(_strAuthXML)) {
                            _strAuthXML = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>" + _strAuthXML;
                            Response.Write(_strAuthXML);
                            _res += _wsCRM.ImportAuthorizedPerson(_strAuthXML);
                        }
                    }

                    int i = 0;
                    List<GetCRMAgentResult> _agent2000Lst = _mAgentLst.Where(q => q.wType != "AUTH").Take(2000).ToList();
                    while (i * 2000 < _mAgentLst.Count) {
                        XElement _contactsAgent =
                            new XElement("contacts",
                            from p in _mAgentLst.Where(q => q.wType != "AUTH")
                            select new XElement("contact",
                                    new XElement("recordKey", p.wAgentCodeIn),
                                    new XElement("agentCode", p.wAgentCode),
                                    new XElement("agentCodeOld", p.wAgentCode_Old),
                                    new XElement("name", p.wCName),
                                    new XElement("preferredName", p.wNickName),
                                    new XElement("shareholder", p.wCapitalAmt > 0 ? 1 : 0),
                                    new XElement("VIP", p.wAccountType),
                                    new XElement("address", p.wAddress),
                                    new XElement("companyCode", p.wCompNo),
                                    new XElement("parentAgentCode", p.wUpLvlAgentCode),
                                    new XElement("phone", p.wTel),
                                    new XElement("sms", p.wTelSMS),
                                    new XElement("rollingPhone", p.wTelSMS_Roll),
                                    new XElement("sex", p.wSex),
                                    new XElement("documentNumber", p.wIDNo),
                                    new XElement("nationality", p.wNationality),
                                    new XElement("province", p.wProvince),
                                    new XElement("language", p.wLang1),
                                    new XElement("dateOfBirth", p.wBirthDate),
                                    new XElement("casinoRemarks", ""),
                                    new XElement("groupRemarks", ""), //?
                                    new XElement("feature", ""), //?
                                    new XElement("cageRemarks", ""), //?
                                    new XElement("membershipRemarks", ""), //?
                                    new XElement("guestServiceRemarks", ""), //?
                                    new XElement("businessDevelopmentRemarks", ""), //?
                                    new XElement("hotlineRemarks", ""), //?
                                    new XElement("twoMonthsRolling", 0),
                                    new XElement("lastMonthRolling", 0),
                                    new XElement("AuthType", p.wAuthType),
                                    new XElement("cardNo", p.wCardNo),
                                    new XElement("isNewCard", p.wIsNewCard == 1 ? "Y" : "N"),
                                    new XElement("registerAmount", (p.wAgentCreateAmt ?? "")),
                                    new XElement("directCreditAcc", p.wIsDirectCreditAcc),
                                    new XElement("telNo", p.wTel),
                                    new XElement("address", p.wAddress),
                                    new XElement("unitAgent", p.wIsIncludeDLAgent),
                                    new XElement("agentType", p.wAgentType),
                                    new XElement("levelType", p.wLevelType),
                                    new XElement("isHighDeposit", p.wIsHighDeposit),
                                    new XElement("isMthInterestShare", p.wIsMIShare),
                                    new XElement("isShareLv1", p.wIsShareLv1),
                                    new XElement("isShareLv2", p.wIsShareLv2),
                                    new XElement("activeStatus", p.wStatus)
                                )
                            );


                        _strAgentXML = _contactsAgent.ToString();

                        if (!string.IsNullOrEmpty(_strAgentXML)) {
                            _strAgentXML = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>" + _strAgentXML;
                            Response.Write(_strAgentXML);
                            _res += _wsCRM.ImportContact(_strAgentXML);
                        }
                        i++;
                        _agent2000Lst = _mAgentLst.Skip(i * 2000).Where(q => q.wType != "AUTH").Take(2000).ToList();
                    }

                    //try {


                    // Call CRM WebService ImportContact
                    //__wcf.Add_ErrorLog(0, 0, "wsCRM", "ReloadAgentList-ImportContact-Start Time:" + _startTime.ToString(ConstantString.STR_DATETIME)
                    //                        + " , End Time: " + _endTime.ToString(ConstantString.STR_DATETIME));
                    //__wcf.SaveChanges();

                    // Call CRM WebService ImportAuthorizedPerson

                    //__wcf.Add_ErrorLog(0, 0, "wsCRM", "ReloadAgentList-ImportAuthorizedPerson- Start Time:" + _startTime.ToString(ConstantString.STR_DATETIME) 
                    //                        + " , End Time: " + _endTime.ToString(ConstantString.STR_DATETIME));
                    //__wcf.SaveChanges();

                    // Write Api Log
                    _util.HttpContextCurrentAppSet("gbFromUO", "Y");
                    Data.Infos.Base.BaseInfo _baseInfo = new Data.Infos.Base.BaseInfo();
                    Data.RequestModels.Base.WriteApiLogRt _log = new Data.RequestModels.Base.WriteApiLogRt() {
                        pCompNo = 98,
                        pApiName = "ReloadAgentList",
                        pSrc = "CRM",
                        pPostData = _strAuthXML + _strAgentXML,
                        pTranType = "I",
                        pFailCnt = 0,
                        pStatus = "O",
                        pQueryStr = SysUtil.Decrpt_And_ConvertToString(Request.RawUrl, false),
                        pResponse = _res,
                        pReferRID = null
                    };
                    _baseInfo.WriteApiLog(_log, ref __errCode, ref __errMsg);
                    //Log
                    _logUtil.LogApi("ReloadAgentList", __startCallDate, __valCollect, _res);
                } catch (Exception ex) {
                    string _responseStr = "[Err]" + ex.Message + "\r\n" + ex.StackTrace + "\r\n";
                    Response.Write(string.Format("{0}\t{1}\r\n{2}\r\n\r\n", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME), "", _responseStr));
                    _logUtil.LogApi("ReloadAgentList", __startCallDate, __valCollect, string.Empty, ex);
                }
                //}
                //catch (Exception er) {
                //    __wcf.Add_ErrorLog(0, 0, "wsCRM", "ReloadAgentList-Error:" + er.Message + " ," + er.InnerException.Message);
                //    __wcf.SaveChanges();
                //}

                /*
                foreach (CRM_vwAgent _a in _mAgentLst) {
                    try {
                        WS_CRM.SCCRMAPISoapClient _ssc = new WS_CRM.SCCRMAPISoapClient();
                        string _rtn = "";

                        if (_a.wType == "AUTH") {
                            XElement contacts =
                                new XElement("contacts",
                                    new XElement("contact",
                                        new XElement("recordKey", _a.wUpLvlAgentCodeIn),
                                        new XElement("authorizedPersons",
                                            new XElement("authorizedPerson",
                                                new XElement("authorizedKey", _a.wAgentCodeIn),
                                                new XElement("type", _a.wAuthIdentity == "AUTH" ? "0" : (_a.wAuthIdentity == "STAFF" ? "1" : (_a.wAuthIdentity == "BOSS" ? "2" : ""))),
                                                new XElement("fullName", _a.wCName),
                                                new XElement("email", _a.wEmail),
                                                new XElement("phone", _a.wTel),
                                                new XElement("commission", _a.wAuComm == "Y" ? 1 : 0),
                                                new XElement("bill", _a.wAuExp == "Y" ? 1 : 0),
                                                new XElement("borrow", _a.wAuIOU == "Y" ? 1 : 0),
                                                new XElement("roomKey", _a.wAuRoom == "Y" ? 1 : 0),
                                                new XElement("rolling", _a.wAuStoreBook == "Y" ? 1 : 0),
                                                new XElement("ticket", _a.wAuTicket == "Y" ? 1 : 0),
                                                new XElement("other", _a.wAuOther == "Y" ? 1 : 0)
                                            )
                                        )
                                    )
                                );
                        }
                        else if (_a.wType == "AGENT" || _a.wType == "STORE") {
                            XElement contacts =
                                new XElement("contacts",
                                    new XElement("contact",
                                        new XElement("recordKey", _a.wAgentCodeIn),
                                        new XElement("agentCode", _a.wAgentCode),
                                        new XElement("agentCodeOld", _a.wAgentCode_Old),
                                        new XElement("name", _a.wCName),
                                        new XElement("preferredName", _a.wNickName),
                                        new XElement("shareholder", (_a.wCapitalAmt ?? 0) > 0 ? 1 : 0),
                                        new XElement("VIP", _a.wAccountType == "VIP" ? "V" : _a.wAccountType == "VVIP" ? "W" : ""),
                                        new XElement("address", _a.wAddress),
                                        new XElement("companyCode", _a.wCompNo),
                                        new XElement("parentAgentCode", _a.wUpLvlAgentCode),
                                        new XElement("phone", _a.wTel),
                                        new XElement("sms", _a.wTelSMS),
                                        new XElement("rollingPhone", _a.wTelSMS_Roll),
                                        new XElement("sex", _a.wSex),
                                        new XElement("documentNumber", _a.wIDNo),
                                        new XElement("nationality", _a.wNationality),
                                        new XElement("province", _a.wProvince),
                                        new XElement("language", _a.wLang1),
                                        new XElement("dateOfBirth", _a.wBirthDate),
                                        new XElement("casinoRemarks", _a.wRemark),
                                        new XElement("groupRemarks", ""), //?
                                        new XElement("feature", ""), //?
                                        new XElement("cageRemarks", ""), //?
                                        new XElement("membershipRemarks", ""), //?
                                        new XElement("guestServiceRemarks", ""), //?
                                        new XElement("businessDevelopmentRemarks", ""), //?
                                        new XElement("hotlineRemarks", ""), //?
                                        new XElement("twoMonthsRolling", 0),
                                        new XElement("lastMonthRolling", 0)
                                    )
                                );

                            Response.Write("<?xml version=\"1.0\" encoding=\"UTF-8\"?>" + contacts.ToString());
                            _rtn = _ssc.ImportContact("<?xml version=\"1.0\" encoding=\"UTF-8\"?>" + contacts.ToString());
                        }

                        __responseXml = new XElement("result",
                                   new XElement("agentCnt", _mAgentLst.Count().ToString()),
                                   new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME))
                                   );

                        __wcf.HttpContextCurrentAppSet("gbFromUO", "Y");
                        __wcf.WriteApiLog(98, "ReloadAgentList", SysUtil.Decrpt_And_ConvertToString(Request.RawUrl, false), "", "I", "CRM", __responseXml.ToString(), null);
                        //__wcfSync.InserteAPILog(_log);
                        //Response.Write(__responseXml.ToString());
                    }
                    catch (Exception ex) {
                        Response.Write(Environment.NewLine);
                        Response.Write(ex.Message);
                        Response.Write(ex.StackTrace);
                        continue;
                    }
                
                }*/
            }
        }
    }
}