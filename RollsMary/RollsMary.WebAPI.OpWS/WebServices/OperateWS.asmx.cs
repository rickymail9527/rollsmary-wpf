using Newtonsoft.Json;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using RollsMary.WebAPI.OpWS.Helpers;
using RollsMary.WebAPI.OpWS.Models;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.IO;
using System.Linq;
using System.Net;
using System.Text;
using System.Web;
using System.Web.Script.Services;
using System.Web.Services;

namespace RollsMary.WebAPI.OpWS.WebServices {
    /// <summary>
    /// Summary description for OperateWS
    /// 這個是RollsMary_Operate call App
    /// </summary>
    [WebService(Namespace = "http://tempuri.org/")]
    [WebServiceBinding(ConformsTo = WsiProfiles.BasicProfile1_1)]
    [ScriptService]
    [System.ComponentModel.ToolboxItem(false)]
    // To allow this Web Service to be called from script, using ASP.NET AJAX, uncomment the following line. 
    // [System.Web.Script.Services.ScriptService]
    public class OperateWS : System.Web.Services.WebService {

        public static class DateTimeStringConvertion {
            public const string STR_DATETIME = "yyyy-MM-dd HH:mm:ss";

            public static string DateTimeToString(DateTime? pDateTime) {
                return (pDateTime == null) ? "" : ((DateTime)pDateTime).ToString(STR_DATETIME);
            }

            public static DateTime? StringToDateTime(string pDateTimeStr) {
                DateTime _d;
                bool _s = DateTime.TryParseExact(pDateTimeStr, STR_DATETIME, null, System.Globalization.DateTimeStyles.None, out _d);
                return _s ? _d : (DateTime?)null;
            }
        }

        public OperateWS() {
        }

        [WebMethod]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public OP_Staff StaffLogin(string wLoginName, string wPwd) {
            return (new OperateDS()).UserLogin(wLoginName, wPwd);
        }

        [WebMethod]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public Op_WsMsg StaffLogout(string wLoginName, string wToken, string wType) {
            OP_Staff _msg = new OP_Staff();
            try {
                OperateDS _ds = new OperateDS();
                // validate token before saving
                Op_WsMsg _wm = _ds.ValidateLoginToken(wLoginName, wToken);
                _msg.wSuccess = _wm.wSuccess;
                _msg.wMsg = _wm.wMsg;
                if (_msg.wSuccess) {
                    return (new OperateDS()).Logout(wLoginName, wType);
                }
            } catch (Exception ex) {
                _msg.ThrowException(ex);
            }
            return _msg;
        }

        [WebMethod]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public Op_WsMsg RegisterGCM(string pRegistrationID, string pAgentCodeIn, string pPwd) {
            return (new OperateDS()).RegisterGCM(pRegistrationID, pAgentCodeIn, pPwd);
        }

        [WebMethod]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public Op_WsMsg TestNotification(string pAgentCodeIn, long pRowID, string pPwd) {
            return (new OperateDS()).TestNotification(pAgentCodeIn, pRowID, pPwd);
        }

        [WebMethod]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public Op_WsMsg GetMarqueeMessage() {
            return (new OperateDS()).GetMarqueeMessage();
        }

        [WebMethod]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public Op_WsMsg ChangePassword(string pAgentCode, string pOldPwd, string pNewPwd) {
            return (new OperateDS()).ChangePassword(pAgentCode, pOldPwd, pNewPwd);
        }

        [WebMethod]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public Op_WsMsg ChangePasswordForBid(string pAgentCode, string pOldPwd, string pNewPwd) {
            return (new OperateDS()).ChangePasswordForBid(pAgentCode, pOldPwd, pNewPwd);
        }

        [WebMethod]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public Op_WsMsg ValidateDeviceAndVer(string wUuid, string wAppVersion) {
            return (new OperateDS()).ValidateDeviceAndVer(wUuid, wAppVersion);
        }

        [WebMethod]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public OP_UsrSummary GetOperateSummary(string pAgentCodeIn, DateTime pStart, DateTime pEnd, string wLoginName, string wToken) {
            OP_UsrSummary _msg = new OP_UsrSummary();
            try {
                OperateDS _ds = new OperateDS();
                // validate token before saving
                Op_WsMsg _wm = _ds.ValidateLoginToken(wLoginName, wToken);
                _msg.wSuccess = _wm.wSuccess;
                _msg.wMsg = _wm.wMsg;
                if (_msg.wSuccess) {
                    return (new OperateDS()).GetSummary(pAgentCodeIn, pStart, pEnd);
                }
            } catch (Exception ex) {
                _msg.ThrowException(ex);
            }
            return _msg;
        }

        [WebMethod]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public OP_ValidateLoginInfoMsg ValidateLoginToken(string pAgentCodeIn, string pToken, string pCompGroup, string pOperateCompRID) {
            OP_ValidateLoginInfoMsg _rtn = new OP_ValidateLoginInfoMsg();
            try {
                OperateDS _ds = new OperateDS();
                Op_WsMsg _rslt = _ds.ValidateLoginToken(pAgentCodeIn, pToken);
                long _compNo = -1;
                if (long.TryParse(pOperateCompRID, out _compNo)) {
                    if (_rslt.wSuccess) {
                        _rtn.wSuccess = true;
                        _rtn.wRemainCreditStr = (_ds.GetCompCredit(_compNo) / 10000).ToString("#,##0.####") + Lang.tenk;
                    }
                    _rtn.wMsg = _rslt.wMsg;
                }
                //_rtn = _rslt;
            } catch (Exception ex) {
                _rtn.ThrowException(ex);
            }

            return _rtn;
        }

        [WebMethod]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public OP_TranForBidList GetOperateTranForBidList(long pOperateCompRID, bool pIsLoadHistory, string wLoginName, string wToken) {
            OP_TranForBidList _msg = new OP_TranForBidList();
            try {
                OperateDS _ds = new OperateDS();
                // validate token before saving
                Op_WsMsg _wm = _ds.ValidateLoginToken(wLoginName, wToken);
                _msg.wSuccess = _wm.wSuccess;
                _msg.wMsg = _wm.wMsg;
                if (_msg.wSuccess) {
                    return (new OperateDS()).GetOperateTranForBidList(pOperateCompRID, pIsLoadHistory);
                }
            } catch (Exception ex) {
                _msg.ThrowException(ex);
            }
            return _msg;
        }

        [WebMethod]
        public OP_ActionUpdateReadStatusResult ActionUpdateReadStatus(long pOperateCompRID, long pOperateTranRID, bool pIsRead, string wLoginName, string wToken) {
            OP_ActionUpdateReadStatusResult _msg = new OP_ActionUpdateReadStatusResult();
            try {
                OperateDS _ds = new OperateDS();
                // validate token before saving
                Op_WsMsg _wm = _ds.ValidateLoginToken(wLoginName, wToken);
                _msg.wSuccess = _wm.wSuccess;
                _msg.wMsg = _wm.wMsg;

                if (_msg.wSuccess) {
                    return (new OperateDS()).ActionUpdateReadStatus(pOperateCompRID, pOperateTranRID, pIsRead);
                }
            } catch (Exception ex) {
                _msg.ThrowException(ex);
            }
            return _msg;
        }

        [WebMethod]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public OP_ActionTranBidResult ActionOperateTranBid(string pAgentCodeInBid, long pOperateCompRID, long pOperateTranRID, long pBidRatio, string pOperateCompPwd, string wLoginName, string wToken) {
            OP_ActionTranBidResult _msg = new OP_ActionTranBidResult();
            try {
                OperateDS _ds = new OperateDS();
                // validate token before saving
                Op_WsMsg _wm = _ds.ValidateLoginToken(wLoginName, wToken);
                _msg.wSuccess = _wm.wSuccess;
                _msg.wMsg = _wm.wMsg;
                if (_msg.wSuccess) {
                    return (new OperateDS()).ActionOperateTranBid(pAgentCodeInBid, pOperateCompRID, pOperateTranRID, pBidRatio, pOperateCompPwd);
                }
            } catch (Exception ex) {
                _msg.ThrowException(ex);
            }
            return _msg;
        }

        [WebMethod]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public OP_CustBetHistoryList GetOperateCustBetHistoryList(long pOperateTranRID, string wLoginName, string wToken) {
            OP_CustBetHistoryList _msg = new OP_CustBetHistoryList();
            try {
                OperateDS _ds = new OperateDS();
                // validate token before saving
                Op_WsMsg _wm = _ds.ValidateLoginToken(wLoginName, wToken);
                _msg.wSuccess = _wm.wSuccess;
                _msg.wMsg = _wm.wMsg;
                if (_msg.wSuccess) {
                    return (new OperateDS()).GetOperateCustBetHistoryList(pOperateTranRID);
                }
            } catch (Exception ex) {
                _msg.ThrowException(ex);
            }
            return _msg;
        }

        [WebMethod]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public OP_OperateTranDtlPhotoList GetOperateTranDtlPhotoList(long pOperateTranRID, string pLoginName, string pToken) {
            OP_OperateTranDtlPhotoList _msg = new OP_OperateTranDtlPhotoList();
            try {
                OperateDS _ds = new OperateDS();
                // validate token before saving
                Op_WsMsg _wm = _ds.ValidateLoginToken(pLoginName, pToken);
                _msg.wSuccess = _wm.wSuccess;
                _msg.wMsg = _wm.wMsg;
                if (_msg.wSuccess) {
                    return (new OperateDS()).GetOperateTranDtlPhotoList(pOperateTranRID);
                }
            } catch (Exception ex) {
                _msg.ThrowException(ex);
            }
            return _msg;
        }

        [WebMethod]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public OP_OperateTranDtlPhotoDataList GetOperateTranDtlPhoto(long pOperateTranDtlRID, int pSeqNo, string pLoginName, string pToken) {
            OP_OperateTranDtlPhotoDataList _msg = new OP_OperateTranDtlPhotoDataList();
            try {
                OperateDS _ds = new OperateDS();
                // validate token before saving
                Op_WsMsg _wm = _ds.ValidateLoginToken(pLoginName, pToken);
                _msg.wSuccess = _wm.wSuccess;
                _msg.wMsg = _wm.wMsg;
                if (_msg.wSuccess) {
                    return (new OperateDS()).GetOperateTranDtlPhoto(pOperateTranDtlRID, pSeqNo);
                }
            } catch (Exception ex) {
                _msg.ThrowException(ex);
            }
            return _msg;
        }

        [WebMethod]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public OP_TranList GetOperateTranList(string pAgentCodeIn, DateTime pStart, DateTime pEnd, string pLoginName, string pToken, string pShowCurrDataOnly, long pOperateComp) {
            OP_TranList _msg = new OP_TranList();
            try {
                OperateDS _ds = new OperateDS();
                // validate token before saving
                Op_WsMsg _wm = _ds.ValidateLoginToken(pLoginName, pToken);
                _msg.wSuccess = _wm.wSuccess;
                _msg.wMsg = _wm.wMsg;
                if (_msg.wSuccess) {
                    return (new OperateDS()).GetOperateTranList(pAgentCodeIn, pStart, pEnd, pShowCurrDataOnly, pOperateComp);
                }
            } catch (Exception ex) {
                _msg.ThrowException(ex);
            }
            return _msg;
        }

        [WebMethod]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public OP_CapitalList GetOperateCapitalList(string pAgentCodeIn, string pYearMth, string pLoginName, string pToken, long pOperateComp) {
            OP_CapitalList _msg = new OP_CapitalList();
            try {
                OperateDS _ds = new OperateDS();
                // validate token before saving
                Op_WsMsg _wm = _ds.ValidateLoginToken(pLoginName, pToken);
                _msg.wSuccess = _wm.wSuccess;
                _msg.wMsg = _wm.wMsg;
                if (_msg.wSuccess) {
                    return (new OperateDS()).GetOperateCapitalList(pAgentCodeIn, pYearMth, pOperateComp);
                }
            } catch (Exception ex) {
                _msg.ThrowException(ex);
            }
            return _msg;
        }

        [WebMethod]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public OP_NotificationList GetOperateNotificationList(string pAgentCodeIn, int pPageSize, int pPageNumber, DateTime? pStart, DateTime? pEnd, string pLoginName, string pToken, long? pSMSRID, long pOperateComp) {
            OP_NotificationList _msg = new OP_NotificationList();
            try {
                OperateDS _ds = new OperateDS();
                // validate token before saving
                Op_WsMsg _wm = _ds.ValidateLoginToken(pLoginName, pToken);
                _msg.wSuccess = _wm.wSuccess;
                _msg.wMsg = _wm.wMsg;
                if (_msg.wSuccess) {
                    return (new OperateDS()).GetOperateNotificationList(pAgentCodeIn, pPageSize, pPageNumber, pStart, pEnd, pSMSRID, pOperateComp);
                }
            } catch (Exception ex) {
                _msg.ThrowException(ex);
            }
            return _msg;
        }

        [WebMethod]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public OP_CompList GetCompList(string pAgentCodeIn, string pLoginName, string pToken) {
            OP_CompList _msg = new OP_CompList();
            try {
                OperateDS _ds = new OperateDS();
                // validate token before saving
                Op_WsMsg _wm = _ds.ValidateLoginToken(pLoginName, pToken);
                _msg.wSuccess = _wm.wSuccess;
                _msg.wMsg = _wm.wMsg;
                if (_msg.wSuccess) {
                    return (new OperateDS()).GetOperateCompList(pAgentCodeIn);
                }
            } catch (Exception ex) {
                _msg.ThrowException(ex);
            }
            return _msg;
        }

        [WebMethod]
        public string GetOperateTranReport(DateTime pStart, DateTime pEnd, string pAgentCodeIn, string pLoginName, string pToken, long pOperateComp) {
            try {
                OperateDS _ds = new OperateDS();
                // validate token
                Op_WsMsg _wm = _ds.ValidateLoginToken(pLoginName, pToken);
                //這裡缺少調用報表ActiveReport
                //if (_wm.wSuccess) {
                //    RollsMary.Ops.Api.ActiveReport _ar = new RollsMary.Ops.Api.ActiveReport();

                //    NameValueCollection _nvc = new NameValueCollection();
                //    _nvc["pOperateCompRID"] = pOperateComp.ToString();
                //    _nvc["pDirectOutput"] = "Y";
                //    _nvc["pType"] = "COMP";
                //    _nvc["pAgentCodeIn"] = pAgentCodeIn;
                //    _nvc["pFDate"] = DateTimeStringConvertion.DateTimeToString(pStart);
                //    _nvc["pTDate"] = DateTimeStringConvertion.DateTimeToString(pEnd);
                //    _nvc["pShowType"] = "S";

                //    _ar.ValCollect = _nvc;

                //    string _rtn = System.Convert.ToBase64String(_ar.ExportAtRptOperateCompWLReport());
                //    return _rtn;
                //}
            } catch (Exception ex) {
                return "";
            }

            return "";
        }

        [WebMethod]
        public string GetOperateCapitalReport(string pYearMth, string pAgentCodeIn, string pLoginName, string pToken, long pOperateComp) {
            try {
                OperateDS _ds = new OperateDS();
                // validate token
                Op_WsMsg _wm = _ds.ValidateLoginToken(pLoginName, pToken);

                //if (_wm.wSuccess) {
                //    RollsMary.Ops.Api.ActiveReport _ar = new RollsMary.Ops.Api.ActiveReport();

                //    NameValueCollection _nvc = new NameValueCollection();
                //    _nvc["pOperateCompRID"] = "0";//pOperateComp.ToString();
                //    _nvc["pAgentCodeIn"] = pAgentCodeIn;
                //    _nvc["pYearMth"] = pYearMth;
                //    _nvc["pDirectOutput"] = "Y";
                //    _nvc["pIntroduceMode"] = "1";

                //    _ar.ValCollect = _nvc;

                //    string _rtn = System.Convert.ToBase64String(_ar.ExportAtRptOperateCapitalTranMonthly());
                //    return _rtn;
                //}
            } catch (Exception ex) {
                return "";
            }

            return "";
        }

        [WebMethod]
        public OP_RouteList GetRouteList(string pUserID, string pPassword, string pLoginName, string pToken) {//, string pGameDay) {
            OP_RouteList _rtnList = new OP_RouteList();

            try {
                OperateDS _ds = new OperateDS();
                // validate token
                Op_WsMsg _wm = _ds.ValidateLoginToken(pLoginName, pToken);

                if (_wm.wSuccess) {
                    _rtnList = RequestRouteList(pUserID, pPassword);
                }
            } catch (Exception ex) {
                _rtnList.ThrowException(ex);
            }

            return _rtnList;
        }

        [WebMethod]
        public OP_RouteList RequestRouteList(string pUserID, string pPassword) {
            OP_RouteList _rtnList = new OP_RouteList();
            string _responseStr = string.Empty;

            try {
                string _endPoint = Util.GetWebConfigValue("RouteListURL");

                OP_RouteListRequestData _rrd = new OP_RouteListRequestData() {
                    wUserId = pUserID,
                    wPassword = pPassword
                    //wGameDay = pGameDay
                };

                string _params = "action=userRoadmapRecord&data=" + JsonConvert.SerializeObject(_rrd);

                byte[] bytes = Encoding.UTF8.GetBytes(_params);
                HttpWebRequest request = CreateWebRequest(_endPoint, bytes.Length);
                if (_endPoint.StartsWith("https")) {
                    ServicePointManager.ServerCertificateValidationCallback = delegate { return true; };
                    ServicePointManager.SecurityProtocol = SecurityProtocolType.Ssl3;
                    request.ProtocolVersion = HttpVersion.Version10;
                }
                using (var requestStream = request.GetRequestStream()) {
                    requestStream.Write(bytes, 0, bytes.Length);
                }

                HttpWebResponse _response = (HttpWebResponse)request.GetResponse();
                _responseStr = new StreamReader(_response.GetResponseStream()).ReadToEnd().ToString();

                _rtnList = JsonConvert.DeserializeObject<OP_RouteList>(_responseStr);

                string _routeURL = Util.GetWebConfigValue("RouteURL");

                _rtnList.wSuccess = _rtnList.m_type == 1;

                if (_rtnList.wSuccess) {
                    foreach (OP_RouteHist _r in _rtnList.wRecords) {
                        _r.wGunterLogin = pUserID;
                        _r.wRouteURL = _routeURL;
                    }
                }
            } catch (Exception ex) {
                //throw ex;
            }

            return _rtnList;
        }

        private HttpWebRequest CreateWebRequest(string endPoint, Int32 contentLength) {
            var request = (HttpWebRequest)WebRequest.Create(endPoint);

            request.Method = "POST";
            request.ContentLength = contentLength;
            request.ContentType = "application/x-www-form-urlencoded";
            request.KeepAlive = true;
            request.Timeout = 10000;

            return request;
        }

        [WebMethod]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public OP_CompCreditList GetCompCreditList(string pCompLst, string pLoginName, string pToken) {
            OP_CompCreditList _msg = new OP_CompCreditList();
            try {
                OperateDS _ds = new OperateDS();
                // validate token before saving
                Op_WsMsg _wm = _ds.ValidateLoginToken(pLoginName, pToken);
                _msg.wSuccess = _wm.wSuccess;
                _msg.wMsg = _wm.wMsg;
                if (_msg.wSuccess) {
                    return (new OperateDS()).GetOperateCompCreditList(pCompLst);
                }
            } catch (Exception ex) {
                _msg.ThrowException(ex);
            }
            return _msg;
        }
    }
}
