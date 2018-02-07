//using RollsMary.Data.DataContext.MasterContext;
using RollsMary.Data.Helpers;
//using RollsMary.Data.RequestModels.Master;
using RollsMary.Share.Helper;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using RollsMary.Web.Helpers;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Linq;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;
using System.Xml.Linq;
using RollsMary.Data.RequestModels.WebApi;
using RollsMary.Data.DataContext.WebApiContext;

namespace RollsMary.Web.Api_For_SunCity {
    public partial class GunnerApp : System.Web.UI.Page {
        //Wcf __wcf = new Wcf();
        //Data.Infos.Base.BaseInfo _baseInfo = new Data.Infos.Base.BaseInfo();
        Data.Infos.WebApi.WebApiInfo _webApiInfo = new Data.Infos.WebApi.WebApiInfo();
        //Data.Infos.Master.MasterInfo _masterInfo = new Data.Infos.Master.MasterInfo();

        NameValueCollection __valCollect;
        ApiUtil _util = new ApiUtil();
        XElement __responseXml = new XElement("Empty");

        int? __errCode = 0;
        string __errMsg = string.Empty;

        string __systemId = string.Empty;
        string __licenseKey = string.Empty;
        string __apiName = string.Empty;
        int __updatedBy = 1;

        DateTime __curDateTime = DateTime.UtcNow.AddHours(8);
        DateTime __curDateTimeLastSecond = DateTime.UtcNow.AddHours(8).AddSeconds(-1);

        int pCompanyNo = -1;

        string pUserActionCode = string.Empty;

        protected void Page_Load(object sender, EventArgs e) {
            DateTime __startCallDate = DateTime.Now;
            Share.Helper.WebApiLogUtil _logUtil = new Share.Helper.WebApiLogUtil();
            if (!IsPostBack) {
                try {
                    string _postData = string.Empty;
                    if (Request.Form.Count > 0) {
                        __valCollect = Request.Form;
                        foreach (string _key in Request.Form.AllKeys) {
                            _postData += string.Format("{0}={1}&", _key, Request.Form.GetValues(_key)[0]);
                        }
                    } else {
                        __valCollect = SysUtil.Decrpt_And_Convert(Request.RawUrl, false);
                    }

                    if (__valCollect["systemId"] is string) __systemId = __valCollect["systemId"].ToString();
                    if (__valCollect["licenseKey"] is string) __licenseKey = __valCollect["licenseKey"].ToString();
                    if (__valCollect["apiName"] is string) __apiName = __valCollect["apiName"].ToString();
                    if (__valCollect["actionCode"] is string) pUserActionCode = __valCollect["actionCode"].ToString();

                    InitSysInfo.Instance.Init();

                    WriteApiLogRt _log = new WriteApiLogRt() {
                        pCompNo = 99,
                        pApiName = __apiName,
                        pSrc = "SunCity",
                        pPostData = _postData,
                        pTranType = "I",
                        pFailCnt = 0,
                        pStatus = "O",
                        pQueryStr = SysUtil.Decrpt_And_ConvertToString(Request.RawUrl, false),
                        //wCurDateTime = DateTime.UtcNow.AddHours(8),
                        //wSrc = "SunCity",
                        //wTranType = "I",
                        //wApiName = __apiName,
                        //wQueryStr = Util.Decrpt_And_ConvertToString(Request.RawUrl, false),
                        //wPostData = _postData,
                        //wFailCnt = 0
                    };

                    if (SysUtil.IsApiLicense_Ok(__systemId, __licenseKey) || true) {

                        _util.HttpContextCurrentAppSet("gbFromSC", "Y");
                        _util.HttpContextCurrentAppSet("gbCompMainNo", pCompanyNo);

                        switch (__apiName) {
                            case "ActionCodeAuth":      // For Gunner App
                                getActionCodeAuth();
                                break;

                            default:
                                break;
                        }
                    } else {
                        __errCode = 3;
                        __errMsg = "No Access Right";
                    }

                    if (__errCode != 0) {
                        __responseXml = new XElement("result",
                                        new XElement("resultCode", __errCode),
                                        new XElement("msg", __errMsg),
                                        new XElement("dateTime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME_LONG)),
                                       new XElement(SysUtil.MachineNameTitle, SysUtil.MachineName)
                                        );
                    }

                    _log.pResponse = __responseXml.ToString();

                    _webApiInfo.WriteApiLog(_log, ref __errCode, ref __errMsg);
                    //Log
                    _logUtil.LogApi("GunnerApp", __startCallDate, __valCollect, __responseXml);
                    Response.Write(__responseXml.ToString());
                } catch (Exception ex) {
                    string _responseStr = "[Err]" + ex.Message + "\r\n" + ex.StackTrace + "\r\n";
                    Response.Write(string.Format("{0}\t{1}\r\n{2}\r\n\r\n", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME), "", _responseStr));
                    _logUtil.LogApi("GunnerApp", __startCallDate, __valCollect, string.Empty, ex);
                }
            }
        }

        private void getActionCodeAuth() {
            try {
                string _isValid = "N";
                string _userId = "";
                string _userName = "";
                if (!string.IsNullOrEmpty(pUserActionCode)) {
                    SymCryptography _symCrpt = new SymCryptography(SymCryptography.ServiceProviderEnum.AES);
                    _symCrpt.Salt = Lang.wSalt;
                    string _encrptActionCode = _symCrpt.Encrypt(pUserActionCode);
                    var _qUsr = _webApiInfo.GetMUser(new GetMUser_WebApiRt() { pLineGrp = "", pRoleCd = "", pStatus = "ACTIVE" }, ref __errMsg).Where(q => q.wActionCode == _encrptActionCode);
                    if (!_qUsr.Any()) {
                        _isValid = "N";
                    } else {
                        GetMUser_WebApiResult _recExist = _qUsr.FirstOrDefault();
                        _isValid = "Y";
                        _userId = _recExist.wUsrId;
                        _userName = _recExist.wCName;
                        // ActionCode Expiry
                        string _searchKey = "IS_ENABLE_USEREXPIRY" + ((_recExist.wLineGrp == "") ? "" : "_" + _recExist.wLineGrp);
                        var _checkExpire = RollsMary.Data.Infos.StaticSysInfo.mSysTable.Where(q => q.wType == "COMP_CTRL" && q.wItemCode == _searchKey).FirstOrDefault();
                        if (_checkExpire != null) {
                            if (_checkExpire.wValue == "Y") {
                                DateTime? _ACExpiryDate = _recExist.wACExpiryDate;
                                if (_ACExpiryDate != null) {
                                    if ((_ACExpiryDate <= DateTime.UtcNow.AddHours(8).Date)) {
                                        _isValid = "N";
                                    }
                                }
                            }
                        }
                    }
                } else {
                    throw new Exception("ActionCode missing");
                }

                if (__errCode == 0) {
                    __responseXml =
                        new XElement("result",
                                    new XElement("resultCode", 1),
                                    new XElement("msg", "Success"),
                                    new XElement("isValid", _isValid),
                                    //new XElement("userID", _userId),
                                    new XElement("userName", _userName),
                                    new XElement("dateTime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME_LONG)),
                                   new XElement(SysUtil.MachineNameTitle, SysUtil.MachineName));
                }
            } catch (Exception ex) {
                __errCode = 2;
                __errMsg = ex.Message;
            }
        }
    }
}