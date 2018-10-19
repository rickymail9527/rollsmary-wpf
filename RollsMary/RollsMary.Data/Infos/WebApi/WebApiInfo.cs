using AcsFabric.Data.Helper;
using Newtonsoft.Json;
using RollsMary.Data.DataContext.WebApiContext;
using RollsMary.Data.Helpers;
using RollsMary.Data.RequestModels.WebApi;
using RollsMary.Data.WS_CRM;
using RollsMary.Share;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using StackExchange.Redis;
using System;
using System.Collections.Generic;
using System.DirectoryServices;
using System.DirectoryServices.AccountManagement;
using System.IO;
using System.Linq;
using System.Net;
using System.Text;
using System.Text.RegularExpressions;
using System.Xml;
using System.Xml.Linq;


namespace RollsMary.Data.Infos.WebApi {
    public partial class WebApiInfo {
        public WebApiInfo() {
            InitSysInfo.Instance.Init();
        }
        private string connectionString = RollsMary.Data.Properties.Settings.Default.RollsMaryConnectionString;
        private string connectionString_rpt = RollsMary.Data.Properties.Settings.Default.RollsMaryRptConnectionString;
        private string connectionString_api = RollsMary.Data.Properties.Settings.Default.RollsMaryApiConnectionString;
        private string CRMConnectionString = RollsMary.Data.Properties.Settings.Default.CRMConnectionString;
        private string RedisConnectionString = AcsUtils.GetWebConfigValue("RedisConn");

        private string UOApiAddress() {

            //    = AcsUtils.GetWebConfigValue("UOProtocol") + "://" + AcsUtils.GetWebConfigValue("UOAddress");

            using (WebApiDataContext _dc = new WebApiDataContext(connectionString_rpt)) {
                _dc.CommandTimeout = AcsUtils.GetTimeoutTime();

                return _dc.GetSysTable_ByItemCode("UO_URL").Select(s => s.wValue).FirstOrDefault();
            }
        }

        private string UOAppAddress() {

            //= AcsUtils.GetWebConfigValue("UOAppProtocol") + "://" + AcsUtils.GetWebConfigValue("UOAppAddress");

            using (WebApiDataContext _dc = new WebApiDataContext(connectionString_rpt)) {
                _dc.CommandTimeout = AcsUtils.GetTimeoutTime();

                return _dc.GetSysTable_ByItemCode("UOAPP_URL").Select(s => s.wValue).FirstOrDefault() ?? "";
            }

        }


        private string __Default_LocationGrp = "mac01";

        public List<OP_GetAgent_ByKeyLstResult> OP_GetAgent_ByKeyLst(OP_GetAgent_ByKeyLstRt pRt, ref string pMsg) {
            List<OP_GetAgent_ByKeyLstResult> _rtnList = null;
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement _pXml;
                    string _pXmlStr = Transform.ToXML<RollsMary.Data.DataContext.OperateDbContext.GetEnquiryTranLogLstByIsSetLineGrpResult>(pRt._Lst).InnerXml;
                    _pXml = XElement.Parse(_pXmlStr);
                    _rtnList = _dc.OP_GetAgent_ByKeyLst(_pXml).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("OP_GetAgent_ByKeyLst", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }
        public List<OP_GetValue_GetEnquiryTranLogResult> OP_GetValue_GetEnquiryTranLog(OP_GetValue_ByTableCodeKeyListRt pRt, ref string pMsg) {
            List<OP_GetValue_GetEnquiryTranLogResult> _rtnList = null;
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement _pXml;
                    string _pXmlStr = Transform.ToXML<OpTableCodeKeyModel>(pRt.pOpTableKeyList).InnerXml;
                    _pXml = XElement.Parse(_pXmlStr);
                    _rtnList = _dc.OP_GetValue_GetEnquiryTranLog(_pXml).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("OP_GetValue_GetEnquiryTranLog", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public GetCustomer_ByRowID_WebApiResult GetCustomer_ByRowID(RollsMary.Data.RequestModels.GetByRowIdRt pRt, ref string pMsg) {
            GetCustomer_ByRowID_WebApiResult _rtn = null;
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetCustomer_ByRowID_WebApi(pRt.RowID).FirstOrDefault();
                }
                pMsg = "OK";
                return _rtn;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetCustomer_ByRowID", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public string ProcessRetrySCM(string pType, string pURL, string pPostData, long pRequestRid) {
            string _rtnCode = "";
            string _errMessage = "";
            string _rtn = "999";
            string _res = string.Empty;
            long _sessionID = 0;

            _res = Utils.PostDataToRESTSimple2(pURL, pPostData);
            if (!_res.StartsWith("[Err]")) {
                if (pType == "BUYCHIPONCE") {
                    ApiResponseObj _resObj = JsonConvert.DeserializeObject<ApiResponseObj>(_res);
                    _sessionID = _resObj.sessionId;
                }
                try {
                    using (WebApiDataContext _dc = new WebApiDataContext(connectionString)) {
                        UpdateTelebetDataForRetryRt pRt = new UpdateTelebetDataForRetryRt();
                        _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                        _dc.UpdateTelebetDataForRetry(pRequestRid, _sessionID, pType, ref _rtnCode, ref _errMessage);
                        _rtn = _rtnCode;
                    }

                } catch (Exception ex) {
                    string _postData = "pType=" + pType + "&pURL=" + pURL + "&pPostData=" + pPostData + "&pRequestRid=" + pRequestRid.ToString();
                    string _message = (ex.InnerException == null) ? "" : ex.InnerException.Message;
                    WriteApiLog(99, "ProcessRetrySCM", "", _postData, "O", "Rollex", "SPMessage: " + _errMessage + ", ex.InnerException.Message:" + _message + ", StackTrace:" + (ex.StackTrace ?? ""), 0, "C");
                }
            }
            if (_res.Contains("Bad Request.")) {
                _rtn = "0001";
            }
            return _rtn;
        }

        public long SetCustomer(SetCustomerRt pRt, ref int? pErrCode, ref string pMsg) {
            long? _rtnRowId = -1;
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;

                    string _pXMLStr = Transform.ToXML<GetCustomer_ByRowID_WebApiResult>(pRt.pCustomerData).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);

                    if (pRt.pUsrSMSTel_ByUserData != null) {
                        string _pXMLStr_UsrSMSTel_ByUser = Transform.ToXML<GetUsrSMSTel_ByUser_WebApiResult>(pRt.pUsrSMSTel_ByUserData, "DataSet", "UsrSMSTelRecord").InnerXml;
                        pXML.Add(XElement.Parse(_pXMLStr_UsrSMSTel_ByUser));
                    }


                    _dc.SetCustomer(pXML, pRt.bActionType, pRt.bMainCompNo, pRt.bNonceToken, 'N', ref _rtnRowId, ref pErrCode, ref pMsg);
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnRowId ?? -1;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetCustomer", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public long NewTelebetCustomer(SetCustomerRt pRt, ref int? pErrCode, ref string pMsg) {
            long? _rtnRowId = -1;
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    //wTelbCustomer 電投客人
                    foreach (var row in pRt.pCustomerData) {
                        SymCryptography _symCrpt = new SymCryptography(SymCryptography.ServiceProviderEnum.AES);
                        _symCrpt.Salt = Lang.wSalt;
                        Random _rnd1 = new Random(Environment.TickCount + System.Diagnostics.Process.GetCurrentProcess().Id);
                        if (row.wIsSetPassword == "Y") {
                            //byte[] _rndByte = new byte[4];
                            int _rndInt;
                            int _genCount = 0;
                            string _actionCode = "";
                            string _encrptActionCode = "";
                            _rndInt = _rnd1.Next(100000, 999999);
                            _actionCode = _rndInt.ToString();
                            _genCount = _genCount + 1;
                            // Check Existed
                            _encrptActionCode = _symCrpt.Encrypt(_actionCode);
                            row.wTelbPw = _encrptActionCode;

                        }
                        if (row.wIsSetShadowPw == "Y") {
                            string _shadowPw = _rnd1.Next(100000, 999999).ToString();
                            row.wTelbShadowLoginPw = _symCrpt.Encrypt(_shadowPw);
                        }
                        GetSysTable_ByItemCodeResult _sendSmsResult = _dc.GetSysTable_ByItemCode("IS_ENABLE_SMS_AGENT_WEBPW").FirstOrDefault();
                        string _sendSMSRight = _sendSmsResult != null ? _sendSmsResult.wValue : "";
                    }
                    string _pXMLStr = Transform.ToXML<GetCustomer_ByRowID_WebApiResult>(pRt.pCustomerData).InnerXml;
                    string _pXMLStr_UsrSMSGroupSet_Telb = Transform.ToXML<GetUsrSMSGroupSet_WebApiResult>(pRt.pUsrSMSGroupSetData, "DataSet", "UsrSMSGroupSetRecord").InnerXml;
                    string _pXMLStr_UsrSMSTel_ByUser = Transform.ToXML<GetUsrSMSTel_ByUser_WebApiResult>(pRt.pUsrSMSTel_ByUserData, "DataSet", "UsrSMSTelRecord").InnerXml;

                    pXML = XElement.Parse(_pXMLStr);
                    pXML.Add(XElement.Parse(_pXMLStr_UsrSMSGroupSet_Telb));
                    pXML.Add(XElement.Parse(_pXMLStr_UsrSMSTel_ByUser));

                    _dc.SetCustomer(pXML, 'I', pRt.bMainCompNo, pRt.bNonceToken, 'Y', ref _rtnRowId, ref pErrCode, ref pMsg);
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnRowId ?? -1;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("NewTelebetCustomer", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetUsrSMSTel_ByUser_WebApiResult> GetUsrSMSTel_ByUser_WebApi(GetUsrSMS_WebApiRt pRt, ref string pMsg) {
            List<GetUsrSMSTel_ByUser_WebApiResult> _rtnList = null;
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetUsrSMSTel_ByUser_WebApi(pRt.pAgentCodeIn, pRt.pCustomerRid).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetAgentBySmartCardResult> GetAgentBySmartCard(GetAgentBySmartCardRt pRt, ref string pMsg) {
            List<GetAgentBySmartCardResult> _rtnList = null;
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetAgentBySmartCard(pRt.pCardNo).ToList();

                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetAgentBySmartCard", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetLookUpByTypeByActiveResult> GetLookUpByTypeByActive(GetLookUpByTypeByActiveRt pRt, ref string pMsg) {
            List<GetLookUpByTypeByActiveResult> _rtnList = null;
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetLookUpByTypeByActive(pRt.pType, pRt.pCode).ToList();

                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetLookUpByTypeByActive", _ex);
                throw new Exception(_ex.Message);
            }
        }


        public long SetLookUp(SetLookUpRt pRt, ref int? pErrCode, ref string pMsg) {
            long? _rtnRowId = -1;
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetLookUpByTypeByActiveResult>(pRt.pData).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _dc.SetLookUp(pXML, pRt.bActionType, pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg);
                }
                //pMsg = string.IsNullOrEmpty(pMsg) ? "OK" : pMsg;
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnRowId ?? -1;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetLookUp", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetForeignGameSiteResult> GetForeignGameSite(RollsMary.Data.RequestModels.GetByRowIdRt pRt, ref string pMsg) {
            List<GetForeignGameSiteResult> _rtnList = null;
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetForeignGameSite(pRt.RowID).ToList();

                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetForeignGameSite", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetForeignTranDtlResult> GetForeignTranDtl(GetForeignTranDtlRt pRt, ref string pMsg) {
            List<GetForeignTranDtlResult> _rtnList = null;
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetForeignTranDtl(pRt.pAgentCodeIn, pRt.pLocation, pRt.pForeignTourNo).ToList();

                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetForeignTranDtl", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetForeignTranDtlInOutResult> GetForeignTranDtlInOut(GetForeignTranDtlInOutRt pRt, ref string pMsg) {
            List<GetForeignTranDtlInOutResult> _rtnList = null;
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetForeignTranDtlInOut(pRt.pCustExtID, pRt.pForeignTourNo).ToList();

                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetForeignTranDtlInOut", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetForeignTranSettleByTourNoResult> GetForeignTranSettleByTourNo(GetForeignTranSettleByTourNoRt pRt, ref string pMsg) {
            List<GetForeignTranSettleByTourNoResult> _rtnList = null;
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetForeignTranSettleByTourNo(pRt.pForeignTourNo).ToList();

                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetForeignTranSettleByTourNo", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public long SetForeignTour(SetForeignTourRt pRt, ref int? pErrCode, ref string pMsg) {
            long? _rtnRowId = -1;
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = XElement.Parse(pRt.pXMLCustomerInfo);
                    _dc.SetForeignTour(pRt.pTourNo, pRt.pTourType, pRt.pGameSite, pRt.pAgentCodeIn, pRt.pStartDate, pRt.pTourRemark, pXML, ref pErrCode, ref pMsg);
                }
                //pMsg = string.IsNullOrEmpty(pMsg) ? "OK" : pMsg;//直接返回结果，这里不需要再给Ok赋值，假如成功的话，pMsg="3"
                //if (pErrCode == 0) {
                //    pMsg = "OK";
                //}
                return _rtnRowId ?? -1;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetForeignTour", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCRMAgentPhotoResult> GetCRMAgentPhoto(GetEmptyRt pRt, ref string pMsg) {
            List<GetCRMAgentPhotoResult> _rtnList = null;
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetCRMAgentPhoto(pRt.bPageNum, pRt.bPageSize).ToList();

                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetCRMAgentPhoto", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCRMAgentPhotoByAgentCodeResult> GetCRMAgentPhotoByAgentCode(GetCRMAgentPhotoByAgentCodeRt pRt, ref string pMsg) {
            List<GetCRMAgentPhotoByAgentCodeResult> _rtnList = null;
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetCRMAgentPhotoByAgentCode(pRt.pAgentCode).ToList();
                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetCRMAgentPhotoByAgentCode", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCRMMonthlyRollingWinLossResult> GetCRMMonthlyRollingWinLoss(GetCRMMonthlyRollingWinLossRt pRt, ref string pMsg) {
            List<GetCRMMonthlyRollingWinLossResult> _rtnList = null;
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetCRMMonthlyRollingWinLoss(pRt.pAgentCodeIn, pRt.pYear, pRt.pMonth).ToList();
                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetCRMMonthlyRollingWinLoss", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCRMRollingResult> GetCRMRolling(GetCRMAgentCodeInRt pRt, ref string pMsg) {
            List<GetCRMRollingResult> _rtnList = null;
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetCRMRolling(pRt.pAgentCodeIn).ToList();
                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetCRMRolling", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCRMRollingPeriodResult> GetCRMRollingPeriod(GetCRMAgentYearRt pRt, ref string pMsg) {
            List<GetCRMRollingPeriodResult> _rtnList = null;
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetCRMRollingPeriod(pRt.pAgentCodeIn, pRt.pFYearMth, pRt.pTYearMth).ToList();
                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetCRMRollingPeriod", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCRMCommissionResult> GetCRMCommission(GetCRMCommissionRt pRt, ref string pMsg) {
            List<GetCRMCommissionResult> _rtnList = null;
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetCRMCommission(pRt.pAgentCodeIn, pRt.pYearMth).ToList();
                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetCRMCommission", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCRMExpensePeriodResult> GetCRMExpensePeriod(GetCRMAgentYearRt pRt, ref string pMsg) {
            List<GetCRMExpensePeriodResult> _rtnList = null;
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetCRMExpensePeriod(pRt.pAgentCodeIn, pRt.pFYearMth, pRt.pTYearMth).ToList();
                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetCRMExpensePeriod", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCRMSavingPeriodResult> GetCRMSavingPeriod(GetCRMAgentYearRt pRt, ref string pMsg) {
            List<GetCRMSavingPeriodResult> _rtnList = null;
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetCRMSavingPeriod(pRt.pAgentCodeIn, pRt.pFYearMth, pRt.pTYearMth).ToList();
                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetCRMSavingPeriod", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCRMMarkerHistoryResult> GetCRMMarkerHistory(GetCRMAgentYearRt pRt, ref string pMsg) {
            List<GetCRMMarkerHistoryResult> _rtnList = null;
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetCRMMarkerHistory(pRt.pAgentCodeIn, pRt.pFYearMth, pRt.pTYearMth).ToList();
                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetCRMMarkerHistory", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCRMLikeAccountResult> GetCRMLikeAccount(GetCRMAgentCodeInRt pRt, ref string pMsg) {
            List<GetCRMLikeAccountResult> _rtnList = null;
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetCRMLikeAccount(pRt.pAgentCodeIn).ToList();
                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetCRMLikeAccount", _ex);
                throw new Exception(_ex.Message);
            }
        }

        /// <summary>
        ///與Operate有關，當 營運不是用New Db Flow時，讀取這個sp,
        ///當營運用New Db Flow時, 用GetSettlePeriod_ByYearMth_WebApi Join Operate
        /// </summary>
        /// <param name="pRt"></param>
        /// <param name="pMsg"></param>
        /// <returns></returns>
        public List<GetCRMOperateOrForeignPeriodResult> GetCRMOperateOrForeignPeriod(GetCRMOperateOrForeignPeriodRt pRt, ref string pMsg) {
            List<GetCRMOperateOrForeignPeriodResult> _rtnList = new List<GetCRMOperateOrForeignPeriodResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    bool _isOperateNewDbFlow = false;
                    _isOperateNewDbFlow = _dc.GetSysTable_ByItemCode("IS_OPERATE_NEW_DB_FLOW").Select(r => r.wValue).FirstOrDefault() == "Y";
                    //營運，並且是用New Db Flow(Operate table 在Rollsmary_Operate)
                    if (pRt.pType == "Y" && _isOperateNewDbFlow) {

                        List<GetSettlePeriod_ByYearMth_WebApiResult> _spList = GetSettlePeriod_ByYearMth_WebApi(
                                    new GetSettlePeriod_ByYearMth_WebApiRt() { pFYearMth = pRt.pFYearMth, pTYearMth = pRt.pTYearMth }, ref pMsg);
                        if (_spList != null && _spList.Count > 0) {
                            WS_OPDB.OperateDbSoapClient _client = new WS_OPDB.OperateDbSoapClient();
                            List<WS_OPDB.OPDB_GetCRMOperateOrForeignPeriod_ByAgentCodeInResult> _opList = _client.OPDB_GetCRMOperateOrForeignPeriod_ByAgentCodeIn(new WS_OPDB.OPDB_GetCRMOperateOrForeignCountPeriod_ByAgentCodeInRt() { pAgentCodeIn = pRt.pAgentCodeIn }, ref pMsg).ToList();
                            if (_opList != null && _opList.Count > 0) {
                                _rtnList.AddRange(_opList.Where(s => _spList.Where(p => p.wPeriodCodeIn.Trim() == s.wPeriodCodeIn.Trim()).Count() > 0).Select(s => s.CastWithPropertyNames<GetCRMOperateOrForeignPeriodResult>()).ToList());
                            }
                        }
                    } else {
                        //不是Db flow(Operate table在Rollsmary)
                        _rtnList = _dc.GetCRMOperateOrForeignPeriod(pRt.pAgentCodeIn, pRt.pFYearMth, pRt.pTYearMth, pRt.pType).ToList();
                    }

                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    //_rtnList = _dc.GetCRMOperateOrForeignPeriod(pRt.pAgentCodeIn, pRt.pFYearMth, pRt.pTYearMth, pRt.pType).ToList();
                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetCRMOperateOrForeignPeriod", _ex);
                throw new Exception(_ex.Message);
            }
        }
        /// <summary>
        /// spq.GetCRMOperateOrForeignCountPeriod Join mSettlePeriod部分
        /// </summary>
        public List<GetSettlePeriod_ByYearMth_WebApiResult> GetSettlePeriod_ByYearMth_WebApi(GetSettlePeriod_ByYearMth_WebApiRt pRt, ref string pMsg) {
            List<GetSettlePeriod_ByYearMth_WebApiResult> _rtnList = null;
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetSettlePeriod_ByYearMth_WebApi(pRt.pFYearMth, pRt.pTYearMth).ToList();
                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetSettlePeriod_ByYearMth_WebApi", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCRMMarkerResult> GetCRMMarker(GetCRMAgentCodeInRt pRt, ref string pMsg) {
            List<GetCRMMarkerResult> _rtnList = null;
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetCRMMarker(pRt.pAgentCodeIn).ToList();
                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetCRMMarker", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCRMMarketingAgentSummaryResult> GetCRMMarketingAgentSummary(GetCRMMarketingAgentSummaryRt pRt, ref string pMsg) {
            List<GetCRMMarketingAgentSummaryResult> _rtnList = null;
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetCRMMarketingAgentSummary(pRt.pAgentCodeIns).ToList();
                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetCRMMarketingAgentSummary", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCRMMarketingAgentResult> GetCRMMarketingAgent(GetCRMMarketingAgentRt pRt, ref string pMsg) {
            List<GetCRMMarketingAgentResult> _rtnList = null;
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetCRMMarketingAgent(pRt.pName, pRt.pMatchTarget, pRt.pMoreThan, pRt.pLessThan, pRt.pCondition, pRt.pFromDate, pRt.pToDate, pRt.pShowSubLevel).ToList();
                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetCRMMarketingAgent", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCRMAgentCreditResult> GetCRMAgentCredit(GetCRMAgentCodeInRt pRt, ref string pMsg) {
            List<GetCRMAgentCreditResult> _rtnList = null;
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetCRMAgentCredit(pRt.pAgentCodeIn).ToList();
                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetCRMAgentCredit", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetAgentRemittanceTranPeriodResult> GetAgentRemittanceTranPeriod(GetCRMAgentYearRt pRt, ref string pMsg) {
            List<GetAgentRemittanceTranPeriodResult> _rtnList = null;
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetAgentRemittanceTranPeriod(pRt.pAgentCodeIn, pRt.pFYearMth, pRt.pTYearMth).ToList();
                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetAgentRemittanceTranPeriod", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCRMPlaceCntResult> GetCRMPlaceCnt(GetCRMPlaceCntRt pRt, ref string pMsg) {
            List<GetCRMPlaceCntResult> _rtnList = null;
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetCRMPlaceCnt(pRt.pCompNo, pRt.pCageCodeIn, pRt.pYearMth).ToList();
                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetCRMPlaceCnt", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetAgentAssistanceResult> GetAgentAssistance(GetCRMAgentCodeInRt pRt, ref string pMsg) {
            List<GetAgentAssistanceResult> _rtnList = null;
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetAgentAssistance(pRt.pAgentCodeIn).ToList();
                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetAgentAssistance", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCRMPayMethodHistoryResult> GetCRMPayMethodHistory(GetCRMPayMethodHistoryRt pRt, ref string pMsg) {
            List<GetCRMPayMethodHistoryResult> _rtnList = null;
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetCRMPayMethodHistory(pRt.pAgentCodeIn, pRt.pFDate, pRt.pTDate).ToList();
                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetCRMPayMethodHistory", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetFoodDrinkBalByDrinkGrpResult> GetFoodDrinkBalByDrinkGrp(GetFoodDrinkBalByDrinkGrpRt pRt, ref string pMsg) {
            List<GetFoodDrinkBalByDrinkGrpResult> _rtnList = null;
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetFoodDrinkBalByDrinkGrp(pRt.pAgentCodeIn, pRt.pCompNo, pRt.pYearMth, pRt.pLocationGrp).ToList();
                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetFoodDrinkBalByDrinkGrp", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetAgentSummary_ByAgentCodeResult> GetAgentSummary_ByAgentCode(GetAgentSummary_ByAgentCodeRt pRt, ref string pMsg) {
            List<GetAgentSummary_ByAgentCodeResult> _rtnList = null;
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetAgentSummary_ByAgentCode(pRt.pAgentCode, pRt.pYear, pRt.pMonth, pRt.pCardCodeIn, pRt.pShowCommDrink, pRt.pLocation, pRt.pCurrCode).ToList();
                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetAgentSummary_ByAgentCode", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetSettleItemSet_AgentResult> GetSettleItemSet_Agent(GetSettleItemSet_AgentRt pRt, ref string pMsg) {
            List<GetSettleItemSet_AgentResult> _rtnList = null;
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetSettleItemSet_Agent(pRt.pAgentCode, pRt.pYearMth).ToList();
                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetSettleItemSet_Agent", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetRollingLatest3MonthsResult> GetRollingLatest3Months(GetRollingLatest3MonthsRt pRt, ref string pMsg) {
            List<GetRollingLatest3MonthsResult> _rtnList = new List<GetRollingLatest3MonthsResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    if (_dc.GetSysTable_ByItemCode("IS_OPERATE_NEW_DB_FLOW").Select(s => s.wValue).FirstOrDefault() == "Y") {
                        List<GetAgentCodeIn_For_GetRollingLatest3MonthsResult> _valueResult = _dc.GetAgentCodeIn_For_GetRollingLatest3Months(pRt.pAgentCode, pRt.pIncludeChildAgents).ToList();
                        if (_valueResult != null && _valueResult.Count > 0) {
                            string _pXMLStr = Transform.ToXML<GetAgentCodeIn_For_GetRollingLatest3MonthsResult>(_valueResult).InnerXml;
                            XmlElement _pXml = Transform.ToXmlElement(XElement.Parse(_pXMLStr));
                            WS_OPDB.OPDB_GetValue_GetRollingLatest3MonthsRt _valueRt = new WS_OPDB.OPDB_GetValue_GetRollingLatest3MonthsRt() {
                                pXML = _pXml
                            };
                            WS_OPDB.OperateDbSoapClient _ops = new WS_OPDB.OperateDbSoapClient();
                            List<WS_OPDB.OPDB_GetValue_GetRollingLatest3MonthsResult> _valueLst = _ops.OPDB_GetValue_GetRollingLatest3Months(_valueRt, ref pMsg).ToList();
                            if (pMsg == "OK") {
                                _pXMLStr = Transform.ToXML<WS_OPDB.OPDB_GetValue_GetRollingLatest3MonthsResult>(_valueLst).InnerXml;
                                XElement _pValueXML = XElement.Parse(_pXMLStr);
                                _rtnList = _dc.GetRollingLatest3Months(pRt.pAgentCode, pRt.pIncludeChildAgents, _pValueXML).ToList();
                            }
                        }
                    } else {
                        _rtnList = _dc.GetRollingLatest3Months(pRt.pAgentCode, pRt.pIncludeChildAgents, null).ToList();
                    }

                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetRollingLatest3Months", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public decimal? GetExpenseOsCreditByCard(GetExpenseOsCreditByCardRt pRt, ref int? pErrCode, ref string pMsg) {
            decimal? _rtn = null;
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _dc.GetExpenseOsCreditByCard(pRt.pCompNo, pRt.pCageCodeIn, pRt.pCardNo, pRt.pType, pRt.pYearMth, pRt.pExpDatetime, pRt.pExpType, pRt.pExpense, ref _rtn, ref pErrCode, ref pMsg);
                }
                return _rtn;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetExpenseOsCreditByCard", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetAgentRemarkHis_ForCRMResult> GetAgentRemarkHis_ForCRM(GetAgentRemarkHis_ForCRMRt pRt, ref string pMsg) {
            List<GetAgentRemarkHis_ForCRMResult> _rtnList = null;
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetAgentRemarkHis_ForCRM(pRt.pAgentCode, pRt.pLocation, pRt.pForCompNo).ToList();
                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetAgentRemarkHis_ForCRM", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetExpTranByRowId_ForCRMResult> GetExpTranByRowId_ForCRM(GetExpTranByRowId_ForCRMRt pRt, ref string pMsg) {
            List<GetExpTranByRowId_ForCRMResult> _rtnList = null;
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetExpTranByRowId_ForCRM(pRt.pRowId, pRt.pReferId).ToList();
                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetExpTranByRowId_ForCRM", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public int CheckCompNoAndAgentCodeIn(CompNoAndAgentCodeInRt pRt, ref int pErrCode, ref string pMsg) {
            int _rtn = -1;
            try {
                int? _errCode = null;
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.CheckCompNoAndAgentCodeIn(pRt.pCompNo, pRt.pAgentCodeIn, ref _errCode, ref pMsg);
                    return _rtn;
                }
                pErrCode = _errCode ?? 0;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("CheckCompNoAndAgentCodeIn", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCompShift_ByCompAndDateTimeResult> GetCompShift_ByCompAndDateTime(CompNoDateTimeRt pRt, ref string pMsg) {
            List<GetCompShift_ByCompAndDateTimeResult> _rtnList = null;
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetCompShift_ByCompAndDateTime(pRt.pCompNo, pRt.pDateTime).ToList();
                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetCompShift_ByCompAndDateTime", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetSettlePeriod_ByCompAndDateTimeResult> GetSettlePeriod_ByCompAndDateTime(CompNoDateTimeRt pRt, ref string pMsg) {
            List<GetSettlePeriod_ByCompAndDateTimeResult> _rtnList = null;
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetSettlePeriod_ByCompAndDateTime(pRt.pCompNo, pRt.pCageCodeIn, pRt.pDateTime).ToList();
                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetSettlePeriod_ByCompAndDateTime", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public int CheckMonthEndExist(CheckMonthEndExistRt pRt, ref int? pIsMonthEndExist, ref string pMsg) {
            int _rtn = -1;
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.CheckMonthEndExist(pRt.pAgentCodeIn, pRt.pPeriodCodeIn, pRt.pLocationGrp, ref pIsMonthEndExist);
                    pMsg = "OK";
                    return _rtn;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("CheckMonthEndExist", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public int GetPeriodCodeIn(GetPeriodCodeInRt pRt, ref string pPreiodCodeIn, ref string pMsg) {
            int _rtn = -1;
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetPeriodCodeIn(pRt.pMainCompNo, pRt.pCompNo, pRt.bCageCodeIn, pRt.pFromCRM, pRt.pInputDate, pRt.pInputTime, ref pPreiodCodeIn);
                    pMsg = "OK";
                    return _rtn;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetPeriodCodeIn", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetSysTable_ByItemCodeResult> GetSysTable_ByItemCode(GetSysTable_ByItemCodeRt pRt, ref string pMsg) {
            List<GetSysTable_ByItemCodeResult> _rtnList = null;
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetSysTable_ByItemCode(pRt.pItemCode).ToList();
                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetSysTable_ByItemCode", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public bool GetIsOperateNewDbFlow(ref string pMsg) {
            string _isOperateNewDbFlowItemCode = "IS_OPERATE_NEW_DB_FLOW";
            GetSysTable_ByItemCodeResult _result = null;
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _result = _dc.GetSysTable_ByItemCode(_isOperateNewDbFlowItemCode).FirstOrDefault();
                    pMsg = "OK";
                    if (pMsg != null && _result.wValue == "Y") {
                        return true;
                    } else {
                        return false;
                    }
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetIsOperateNewDbFlow", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public long SetAgentAssistance(SetAgentAssistanceRt pRt, ref int? pErrCode, ref string pMsg) {
            long? _rtnRowId = -1;
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetAgentAssistanceResult>(pRt.pData).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _dc.SetAgentAssistance(pXML, pRt.bActionType, pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg);
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnRowId ?? -1;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetAgentAssistance", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCompany_ByCompNoResult> GetCompany_ByCompNo(CompNoAndAgentCodeInRt pRt, ref string pMsg) {
            List<GetCompany_ByCompNoResult> _rtnList = null;
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetCompany_ByCompNo(pRt.pCompNo).ToList();
                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetCompany_ByCompNo", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCRMAgentResult> GetCRMAgent(GetCRMAgentRt pRt, ref string pMsg) {
            List<GetCRMAgentResult> _rtnList = null;
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetCRMAgent(pRt.pShowAuthorize, pRt.pAgentCode).ToList();
                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetCRMAgent", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetAgent_ForCaliApiResult> GetAgent_ForCaliApi(GetAgent_ForCaliApiRt pRt, ref string pMsg) {
            List<GetAgent_ForCaliApiResult> _rtnList = null;
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetAgent_ForCaliApi(pRt.pSunAgentCodeIn, pRt.pAgentCode, pRt.pImportRid, pRt.pType, pRt.pAgentCodeMap).ToList();
                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetAgent_ForCaliApi", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public GetAgent_ByKeyResult ForInsertUpdAgent(ForInsertAgentRt pRt, ref int? pErrCode, ref string pMsg) {
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    List<GetAgent_ForCaliApiResult> _lst = new List<GetAgent_ForCaliApiResult>();
                    _lst.Add(pRt.pAgentData);
                    string _pXMLStr = Transform.ToXML<GetAgent_ForCaliApiResult>(_lst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    var agentCodeIn = pRt.pAgentData.wAgentCodeIn;

                    if (pRt.bActionType == 'I') {
                        var obj = _dc.mAgentInsert("", ref pErrCode, ref pMsg, pRt.bMainCompNo, pXML, false).FirstOrDefault();
                        agentCodeIn = (obj != null) ? obj.wAgentCodeIn : string.Empty;
                    } else {
                        _dc.mAgentUpdate("", ref pErrCode, ref pMsg, pRt.bMainCompNo, pRt.bActionType.ToString(), pXML, false);
                    }

                    if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                        pMsg = "OK";
                    }

                    return _dc.GetAgent_ByKey(agentCodeIn).FirstOrDefault();
                }
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("ForInsertUpdAgent", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public int SynRecToOthLineGrp(SynRecToOthLineGrpRt pRt, ref int? pErrCode, ref string pMsg) {
            int _rtn = -1;
            try {
                using (RollsMary.Data.DataContext.AgentContext.AgentDataContext _dc = new RollsMary.Data.DataContext.AgentContext.AgentDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    //_rtn = _dc.SynRecToOthLineGrp(pRt.pCompMainNo, pRt.pTableName, pRt.pRowId, pRt.pActionType, pRt.pAgentLineGrp, pRt.pSyncType, pRt.pIsPostNow, ref pErrCode, ref pMsg);
                    XElement _pXML = null;
                    string _pXMLStr = Transform.ToXML<SynRecToOthLineGrpRt>(new List<SynRecToOthLineGrpRt>() { pRt }).InnerXml;
                    _pXML = XElement.Parse(_pXMLStr);

                    _rtn = _dc.SetQueProcs("SYOTHGRP", _pXML, ref pErrCode, ref pMsg);
                    return _rtn;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SynRecToOthLineGrp", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetUOAPP_AgentResult> GetUOAPP_Agent(GetUOAPP_AgentRt pRt, ref string pMsg) {
            List<GetUOAPP_AgentResult> _rtnList = null;
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetUOAPP_Agent(pRt.pAgentCodeIn, pRt.pAgentCode, pRt.pUpdDt).ToList();
                    pMsg = "SUCCESS";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetUOAPP_Agent", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCustomerByAgentCodeInResult> GetCustomerByAgentCodeIn(GetCustomerByAgentCodeInRt pRt, ref string pMsg) {
            List<GetCustomerByAgentCodeInResult> _rtnList = null;
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetCustomerByAgentCodeIn(pRt.pAgentCodeIn, pRt.pRollTranNo, pRt.pGroup, pRt.pPageSize, pRt.pPageNum).ToList();
                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetCustomerByAgentCodeIn", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetAgentByLineGrpResult> GetAgentByLineGrp(GetAgentByLineGrpRt pRt, ref string pMsg) {
            List<GetAgentByLineGrpResult> _rtnList = null;
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetAgentByLineGrp(pRt.pLineGrp, pRt.pUserRid, pRt.pFromIPadUserRid).ToList();
                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetAgentByLineGrp", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCageByCompNoLstResult> GetCageByCompNoLst(GetCageByCompNoLstRt pRt, ref string pMsg) {
            List<GetCageByCompNoLstResult> _rtnList = null;
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetCageByCompNoLst(pRt.pCompNo).ToList();
                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetCageByCompNoLst", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCompShiftV2Result> GetCompShiftV2(GetCompShiftV2Rt pRt, ref string pMsg) {
            List<GetCompShiftV2Result> _rtnList = null;
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetCompShiftV2(pRt.pCompMainNo, pRt.pCompNo, pRt.pCageCodeIn, pRt.pCreateRec, pRt.pLineGrp, pRt.pAutoCreate).ToList();
                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetCompShiftV2", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetVLineAgentListResult> GetVLineAgentList(GetVLineAgentListRt pRt, ref string pMsg) {
            List<GetVLineAgentListResult> _rtnList = null;
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetVLineAgentList(pRt.pAgentCode, pRt.pShowDtl, pRt.bPageSize, pRt.bPageNum).ToList();
                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetVLineAgentList", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetVLineAgentSummaryResult> GetVLineAgentSummary(GetVLineAgentSummaryRt pRt, ref string pMsg) {
            List<GetVLineAgentSummaryResult> _rtnList = null;
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetVLineAgentSummary(pRt.pAgentCode, pRt.pSubAgentCode, pRt.pYearMonth).ToList();
                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetVLineAgentSummary", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetVLineIouSummaryResult> GetVLineIouSummary(GetVLineIouSummaryRt pRt, ref string pMsg) {
            List<GetVLineIouSummaryResult> _rtnList = null;
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetVLineIouSummary(pRt.pAgentCode, pRt.bPageSize, pRt.bPageNum).ToList();
                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetVLineIouSummary", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetVLineCageIOUDetailResult> GetVLineCageIOUDetail(GetVLineCageIOUDetailRt pRt, ref string pMsg) {
            List<GetVLineCageIOUDetailResult> _rtnList = null;
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetVLineCageIOUDetail(pRt.pCompNo, pRt.pPageSize, pRt.pPageNum).ToList();
                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetVLineCageIOUDetail", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetVLineAgentIOUDetailResult> GetVLineAgentIOUDetail(GetVLineAgentIOUDetailRt pRt, ref string pMsg) {
            List<GetVLineAgentIOUDetailResult> _rtnList = null;
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetVLineAgentIOUDetail(pRt.pAgentCode, pRt.pFromDate, pRt.pToDate, pRt.bPageSize, pRt.bPageNum).ToList();
                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetVLineAgentIOUDetail", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetVLineRollingSummaryResult> GetVLineRollingSummary(GetVLineRollingSummaryRt pRt, ref string pMsg) {
            List<GetVLineRollingSummaryResult> _rtnList = null;
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetVLineRollingSummary(pRt.pAgentCode, pRt.pYearMonth, pRt.bPageSize, pRt.bPageNum).ToList();
                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetVLineRollingSummary", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetVLineCageRollingDtlResult> GetVLineCageRollingDtl(GetVLineCageRollingDtlRt pRt, ref string pMsg) {
            List<GetVLineCageRollingDtlResult> _rtnList = null;
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetVLineCageRollingDtl(pRt.pCompNo, pRt.pYearMonth, pRt.bPageSize, pRt.bPageNum).ToList();
                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetVLineCageRollingDtl", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetVLineRollingTranDtlResult> GetVLineRollingTranDtl(GetVLineRollingTranDtlRt pRt, ref string pMsg) {
            List<GetVLineRollingTranDtlResult> _rtnList = null;
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetVLineRollingTranDtl(pRt.pTranNo, pRt.pFromDate, pRt.pToDate, pRt.bPageSize, pRt.bPageNum).ToList();
                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetVLineRollingTranDtl", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetVLineWinlossLstResult> GetVLineWinlossLst(GetVLineWinlossLstRt pRt, ref string pMsg) {
            List<GetVLineWinlossLstResult> _rtnList = null;
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetVLineWinlossLst(pRt.pAgentCode, pRt.pCompNo, pRt.pTranNo, pRt.pYearMonth, pRt.bPageSize, pRt.bPageNum).ToList();
                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetVLineWinlossLst", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetVLineExpenseLstResult> GetVLineExpenseLst(GetVLineExpenseLstRt pRt, ref string pMsg) {
            List<GetVLineExpenseLstResult> _rtnList = null;
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetVLineExpenseLst(pRt.pYearMonth, pRt.pFromDate, pRt.pToDate, pRt.bPageSize, pRt.bPageNum).ToList();
                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetVLineExpenseLst", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetVLineChipDepositSummaryResult> GetVLineChipDepositSummary(GetVLineChipDepositSummaryRt pRt, ref string pMsg) {
            List<GetVLineChipDepositSummaryResult> _rtnList = null;
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetVLineChipDepositSummary(pRt.bPageSize, pRt.bPageNum).ToList();
                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetVLineChipDepositSummary", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetVLineChipDepositDetailResult> GetVLineChipDepositDetail(GetVLineChipDepositDetailRt pRt, ref string pMsg) {
            List<GetVLineChipDepositDetailResult> _rtnList = null;
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetVLineChipDepositDetail(pRt.pAgentCode, pRt.pCompNo, pRt.pYearMonth, pRt.pFromDate, pRt.pToDate, pRt.bPageSize, pRt.bPageNum).ToList();
                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetVLineChipDepositDetail", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetVLineSyncLogResult> GetVLineSyncLog(GetVLineSyncLogRt pRt, ref string pMsg) {
            List<GetVLineSyncLogResult> _rtnList = null;
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetVLineSyncLog(pRt.pFailOnly, pRt.bPageSize, pRt.bPageNum, pRt.pStatus, pRt.pFromDate, pRt.pToDate).ToList();
                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetVLineSyncLog", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetVLineSyncLogUpdateResult> GetVLineSyncLogUpdate(GetVLineSyncLogUpdateRt pRt, ref string pMsg) {
            List<GetVLineSyncLogUpdateResult> _rtnList = null;
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetVLineSyncLogUpdate(pRt.pRowIDs, pRt.pStatus).ToList();
                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetVLineSyncLogUpdate", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetVLineMasterCodeLookupResult> GetVLineMasterCodeLookup(GetVLineMasterCodeLookupRt pRt, ref string pMsg) {
            List<GetVLineMasterCodeLookupResult> _rtnList = null;
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetVLineMasterCodeLookup(pRt.pType).ToList();
                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetVLineMasterCodeLookup", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetAgentByCodeNullableResult> GetAgentByCodeNullable(GetAgentByCodeNullableRt pRt, ref string pMsg) {
            List<GetAgentByCodeNullableResult> _rtnList = null;
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetAgentByCodeNullable(pRt.pAgentCode, pRt.pLineGrp).ToList();
                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetAgentByCodeNullable", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetAgentByRowIDResult> GetAgentByRowID(RollsMary.Data.RequestModels.GetByRowIdRt pRt, ref string pMsg) {
            List<GetAgentByRowIDResult> _rtnList = null;
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetAgentByRowID(pRt.RowID).ToList();

                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetAgentByRowID", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetAgentSummary_AmountByCageResult> GetAgentSummary_AmountByCageByAgentCode(GetAgentSummary_AmountByCageByAgentCodeRt pRt, ref string pMsg) {
            int? _rtnCode = 0;
            string _errMessage = string.Empty;
            string _isMthEndExist = "N";
            List<GetAgentSummary_AmountByCageResult> _rtn = new List<GetAgentSummary_AmountByCageResult>();
            List<SetMthEndInfoResult> _rtn_MthEndInfo = new List<SetMthEndInfoResult>();
            try {
                GetAgentByAgentCodeStatusTypeResult _agent = null;
                //
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString)) {
                    _agent = _dc.GetAgentByAgentCodeStatusType(pRt.pAgentCode).FirstOrDefault();
                    if (_agent != null) {
                        //Call Month end sp to calculate                                                
                        _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                        //_dc.GetMthEndInfo(10, pRt.pYearMth, _agent.wAgentCodeIn, "", "H", "N", "N", "1", "", 0, 0, null, 1000000000, ref _rtnCode, ref _errMessage);
                        _rtn_MthEndInfo = _dc.SetMthEndInfo(10, pRt.pYearMth, _agent.wAgentCodeIn, "", "H", "Y", "Y", "1", "ALL", 1, 0, null, 1000001713, ref _rtnCode, ref _errMessage).ToList();

                        if (_rtn_MthEndInfo.Count() > 0)
                            _isMthEndExist = "Y";
                        using (WebApiDataContext _dc_rpt = new WebApiDataContext(connectionString)) {
                            //Get Data from eSettleTran_TryRun
                            _rtn = _dc_rpt.GetAgentSummary_AmountByCage(_agent.wAgentCodeIn, pRt.pYearMth.Substring(0, 4), pRt.pYearMth.Substring(4, 2), "", _isMthEndExist, "", "", pRt.pShowPlaceInfo).ToList();
                        }

                        pMsg = "OK";
                    }
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetAgentSummary_AmountByCageByAgentCode", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public List<GetCurrList_AllResult> GetCurrList_All(string pCurrCode, string pToCurrCode, string pYearMth, string pLineGrp, ref string pMsg) {
            string _errMessage = string.Empty;
            List<GetCurrList_AllResult> _rtn = new List<GetCurrList_AllResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtn = _dc.GetCurrList_All(pCurrCode, pToCurrCode, pYearMth, pLineGrp).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetCurrList_All", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public List<GetAgentSummary_AmountByCageResult> GetCuuAgentSummary_AmountByCageByAgentCode(GetAgentSummary_AmountByCageByAgentCodeRt pRt, ref string pMsg) {
            int? _rtnCode = 0;
            string _errMessage = string.Empty;
            string _isMthEndExist = "N";
            List<GetAgentSummary_AmountByCageResult> _rtn = new List<GetAgentSummary_AmountByCageResult>();
            List<SetMthEndInfoResult> _rtn_MthEndInfo = new List<SetMthEndInfoResult>();
            try {
                GetAgentByAgentCodeStatusTypeResult _agent = null;
                //
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString)) {
                    _agent = _dc.GetAgentByAgentCodeStatusType(pRt.pAgentCode).FirstOrDefault();
                    if (_agent != null) {
                        //Call Month end sp to calculate                                                
                        _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                        //_dc.GetMthEndInfo(10, pRt.pYearMth, _agent.wAgentCodeIn, "", "H", "N", "N", "1", "", 0, 0, null, 1000000000, ref _rtnCode, ref _errMessage);
                        _rtn_MthEndInfo = _dc.SetMthEndInfo(10, pRt.pYearMth, _agent.wAgentCodeIn, "", "H", "Y", "Y", "1", "ALL", 1, 0, null, 1000001713, ref _rtnCode, ref _errMessage).ToList();

                        if (_rtn_MthEndInfo.Count() > 0)
                            _isMthEndExist = "Y";
                        using (WebApiDataContext _dc_rpt = new WebApiDataContext(connectionString)) {
                            //Get Data from eSettleTran_TryRun
                            _rtn = _dc_rpt.GetAgentSummary_AmountByCage(_agent.wAgentCodeIn, pRt.pYearMth.Substring(0, 4), pRt.pYearMth.Substring(4, 2), "", _isMthEndExist, "", "", pRt.pShowPlaceInfo).ToList();
                        }

                        pMsg = "OK";
                    }
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetAgentSummary_AmountByCageByAgentCode", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public List<GetAgentCardByCardNoResult> GetAgentCardByCardNo(GetAgentCardByCardNoRt pRt, ref string pMsg) {
            try {
                var _lst = new List<GetAgentCardByCardNoResult>();
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _lst = _dc.GetAgentCardByCardNo(pRt.pCardNo).ToList();
                    pMsg = "OK";
                }
                return _lst;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetAgentCardByCardNo", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCompanyLineGrpResult> GetCompanyLineGrp() {
            try {
                var _lst = new List<GetCompanyLineGrpResult>();
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                    _lst = _dc.GetCompanyLineGrp().ToList();
                }
                return _lst;
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetCompanyLineGrp", _ex);
                throw new Exception(_ex.Message);
            }
        }
        public List<GetTelbCustLoginResult> GetTelbCustLogin(GetTelbCustLoginRt pRt, ref string pMsg) {
            List<GetTelbCustLoginResult> _rtnList = null;
            string _redisChecked = "NOCACHE";
            string _redisKey = string.Empty;
            string _redisValue = string.Empty;

            //Redis
            try {
                //Redis, update value
                using (ConnectionMultiplexer _redis = ConnectionMultiplexer.Connect(RedisConnectionString)) {
                    IDatabase _redisDB = _redis.GetDatabase();

                    _redisKey = string.Format("TB_LOGIN_{0}", pRt.pTelbCustId);
                    if (_redisDB.KeyExists(_redisKey)) {
                        _redisValue = _redisDB.StringGet(_redisKey);
                        if (pRt.pTelbPw.Equals(_redisValue)) {
                            _redisChecked = "TRUE";
                        } else {
                            _redisChecked = "FALSE";
                            // return fali, dont need to chk db
                        }
                    }
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("REDIS", _ex);
            }

            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetTelbCustLogin(pRt.pTelbCustId, pRt.pTelbPw, pRt.pbyPassLogin[0], pRt.pPlatform).ToList();

                    //Redis - Mainly prevent invalid login case
                    try {
                        using (ConnectionMultiplexer _redis = ConnectionMultiplexer.Connect(RedisConnectionString)) {
                            IDatabase _redisDB = _redis.GetDatabase();

                            if (_rtnList.Select(q => q.wCustomerRid ?? 0).FirstOrDefault() > 0 && _redisChecked.Equals("TRUE")) {
                                _redisKey = "TB_LOGIN_WCF_CORRECT";
                            } else if (_rtnList.Select(q => q.wCustomerRid ?? 0).FirstOrDefault() <= 0 && _redisChecked.Equals("FALSE")) {
                                _redisKey = "TB_LOGIN_WCF_CORRECT";
                            } else if (_redisChecked.Equals("NOCACHE")) {
                                _redisKey = "TB_LOGIN_WCF_NOCACHE";
                                if (_rtnList.Select(q => q.wCustomerRid ?? 0).FirstOrDefault() > 0) {
                                    _redisDB.StringSet(string.Format("TB_LOGIN_{0}", pRt.pTelbCustId), pRt.pTelbPw);
                                }
                            } else {
                                _redisKey = "TB_LOGIN_WCF_INCORRECT";
                                AcsUtils.WriteEvtLog("REDIS", JsonConvert.SerializeObject(pRt) + Environment.NewLine + Environment.NewLine + string.Format("Redis: {0}", _redisValue));
                            }
                            _redisDB.StringIncrement(_redisKey, 1);
                            _redis.Dispose();
                        }
                    } catch (Exception _ex) {
                        AcsUtils.WriteEvtLog("REDIS", _ex);
                    }

                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetTelbCustLogin", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetMAgentByAgentCodeResult> GetMAgentByAgentCode(GetMAgentByAgentCodeRt pRt, ref string pMsg) {
            List<GetMAgentByAgentCodeResult> _rtnList = null;
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetMAgentByAgentCode(pRt.pAgentCode).ToList();

                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetMAgentByAgentCode", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCustomerByTelbCustId_WebApiResult> GetCustomerByTelbCustId_WebApi(GetCustomerByTelbCustId_WebApiRt pRt, ref string pMsg) {
            List<GetCustomerByTelbCustId_WebApiResult> _rtnList = null;
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetCustomerByTelbCustId_WebApi(pRt.pCustId).ToList();

                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetCustomerByTelbCustId_WebApi", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetTelBCustomerByAgentCodeInResult> GetTelBCustomerByAgentCodeIn(RollsMary.Data.RequestModels.GetByKeyRt pRt, ref string pMsg) {
            List<GetTelBCustomerByAgentCodeInResult> _rtnList = null;
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetTelBCustomerByAgentCodeIn(pRt.pAgentCodeIn).ToList();

                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetTelBCustomerByAgentCodeIn", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public UpdateTelbCustCreditResult UpdateTelbCustCredit(UpdateTelbCustCreditRt pRt, ref string pMsg) {
            UpdateTelbCustCreditResult _rtnList = null;
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.UpdateTelbCustCredit(pRt.pAgentCodeIn, pRt.pTelbCustRid, pRt.pCreditAmt).FirstOrDefault();

                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("UpdateTelbCustCredit", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetChipTranByAgentCodeCageResult> GetChipTranByAgentCodeCage(GetChipTranByAgentCodeCageRt pRt, ref string pMsg) {
            var _rtnList = new List<GetChipTranByAgentCodeCageResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetChipTranByAgentCodeCage(pRt.pAgentCode, pRt.pCompNo, pRt.pType, pRt.pYearMth).ToList();
                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetChipTranByAgentCodeCage", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetIOUTranByAgentCodeCageResult> GetIOUTranByAgentCodeCage(GetIOUTranByAgentCodeCageRt pRt, ref string pMsg) {
            var _rtnList = new List<GetIOUTranByAgentCodeCageResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetIOUTranByAgentCodeCage(pRt.pAgentCode, pRt.pCompNo, pRt.pYearMth).ToList();
                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetIOUTranByAgentCodeCage", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetRollTranDtlByAgentCodeCageResult> GetRollTranDtlByAgentCodeCage(GetRollTranDtlByAgentCodeCageRt pRt, ref string pMsg) {
            var _rtnList = new List<GetRollTranDtlByAgentCodeCageResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetRollTranDtlByAgentCodeCage(pRt.pAgentCode, pRt.pCompNo, pRt.pYearMth).ToList();
                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetRollTranDtlByAgentCodeCage", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetExpTranByAgentCodeCageResult> GetExpTranByAgentCodeCage(GetExpTranByAgentCodeCageRt pRt, ref string pMsg) {
            var _rtnList = new List<GetExpTranByAgentCodeCageResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetExpTranByAgentCodeCage(pRt.pAgentCode, pRt.pCompNo, pRt.pCageCodeIn, pRt.pYearMth).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetExpTranByAgentCodeCage", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetBFExpenseResult> GetBFExpense(GetBFExpenseRt pRt, ref string pMsg) {
            var _rtnList = new List<GetBFExpenseResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetBFExpense(pRt.pCompNo, pRt.pCageCodeIn, pRt.pYearMth, pRt.pAgentCodeIn, pRt.pItemGrp, pRt.pExcludeCurMthEnd_InstSettle, pRt.pIsSHRMode, pRt.pLocation, "").ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetBFExpense", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetAgentCommDrinkDtlResult> GetAgentCommDrinkDtlByAgentCode(GetAgentCommDrinkDtlByAgentCodeRt pRt, ref string pMsg) {
            var _rtnList = new List<GetAgentCommDrinkDtlResult>();
            try {
                string _agentCodeIn = string.Empty;
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    var _agent = _dc.GetAgentByAgentCodeStatusType(pRt.pAgentCode).FirstOrDefault();
                    if (_agent != null) {
                        _agentCodeIn = _agent.wAgentCodeIn;
                    }
                    if (string.IsNullOrEmpty(pRt.pYearMth)) {
                        pRt.pYearMth = GetCurrShiftYearMth();
                    }
                }
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtnList = _dc.GetAgentCommDrinkDtl(pRt.pCompNo, pRt.pYearMth, _agentCodeIn, "", "", "", "", "").ToList();
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetAgentCommDrinkDtlByAgentCode", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public string GetCurrShiftYearMth() {
            string _yearMth = string.Empty;
            using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                _dc.GetCurrShiftYearMth(ref _yearMth);
            }
            return _yearMth;
        }


        /// <param name="pRt">可空</param>
        public List<GetActiveAgentCardResult> GetActiveAgentCard(GetActiveAgentCardRt pRt, ref string pMsg) {
            var _rtnList = new List<GetActiveAgentCardResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetActiveAgentCard().ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetActiveAgentCard", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetAgentByAgentCodeOnlyResult> GetAgentByAgentCodeOnly(GetAgentByAgentCodeOnlyRt pRt, ref string pMsg) {
            var _rtnList = new List<GetAgentByAgentCodeOnlyResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetAgentByAgentCodeOnly(pRt.pAgentCode, pRt.pLineGrp).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetAgentByAgentCodeOnly", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetAgentByAgentCodeResult> GetAgentByAgentCode(GetAgentByAgentCodeRt pRt, ref string pMsg) {
            var _rtnList = new List<GetAgentByAgentCodeResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetAgentByAgentCode(pRt.pLineGrp, pRt.pAgentCode, pRt.pAgentCodeIn, pRt.pCompNo, pRt.pUserRid, pRt.pIncludeTerminate, pRt.pLocation).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetAgentByAgentCode", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetAgentByAgentCode_WebApiResult> GetAgentByAgentCode_WebApi(GetAgentByAgentCodeRt pRt, ref string pMsg) {
            var _rtnList = new List<GetAgentByAgentCode_WebApiResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetAgentByAgentCode_WebApi(pRt.pLineGrp, pRt.pAgentCode, pRt.pAgentCodeIn, pRt.pCompNo, pRt.pUserRid, pRt.pIncludeTerminate, pRt.pLocation).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetAgentByAgentCode_WebApi", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public void Telb_SetAgentPassword(Telb_SetAgentPasswordRt pRt, ref string pReturnCode, ref int? pErrCode, ref string pMsg) {
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _dc.Telb_SetAgentPassword(pRt.pAgentCodeIn, pRt.pOldWebPassword, pRt.pNewWebPassword, ref pReturnCode, ref pErrCode, ref pMsg);
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("Telb_SetAgentPassword", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public GetAgent_ByKeyResult SetAgentUpdate(SetAgentUpdateRt pRt, ref int? __errorCode, ref string __errMsg) {
            using (WebApiDataContext _dc = new WebApiDataContext(connectionString)) {
                _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                var currentmAgent = pRt.pAgentLstData[0];

                XElement pXML = null;
                string _pXMLStr = Transform.ToXML<GetAgent_ByKeyResult>(pRt.pAgentLstData).InnerXml;
                pXML = XElement.Parse(_pXMLStr);

                var agentCodeIn = pRt.pAgentLstData[0].wAgentCodeIn;
                bool _success = _dc.SetAgentUpdate("", ref __errorCode, ref __errMsg, pRt.bMainCompNo, pRt.bActionType.ToString(), pXML, true, null, null) >= 0;
                if (!_success) {
                    _dc.WriteErrorLog(pRt.bMainCompNo, pRt.bMainCompNo, "MAgentUpdate", __errMsg, ref __errorCode, ref __errMsg);
                }
                /* Cancel CRM2011 Old API 20160323
                _dc.WriteApiLog(pRt.bMainCompNo, "updateMAgent", "", "", "O", "RollsMary", "", 0, currentmAgent.RowID, "O", null, "", ref __errorCode, ref __errMsg);
                */

                if (__errorCode == 0) {
                    __errMsg = "OK";
                }

                var row = _dc.GetAgent_ByKey(agentCodeIn).FirstOrDefault();


                return row;
            }
        }

        public List<GetTableResult> GetTable(GetTableRt pRt, ref string pMsg) {
            var _rtnList = new List<GetTableResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetTable(pRt.pCompNo, string.Empty, pRt.pTableCName, pRt.pRoomCName, pRt.pStatus, pRt.pPageSize, pRt.pPageNumber).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetTable", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetCompany_ByCompNoResult> GetCompany_ByCompNo(GetCompany_ByCompNoRt pRt, ref string pMsg) {
            var _rtnList = new List<GetCompany_ByCompNoResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetCompany_ByCompNo(pRt.pCompNo).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetCompany_ByCompNo", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public void Add_ErrorLog(int pMainCompNo, int pCompNo, string pFormID, string pError, bool pGenRid = true) {
            int? _errCode = 0;
            string _errMessage = "";
            using (WebApiDataContext _dc = new WebApiDataContext(connectionString)) {
                _dc.WriteErrorLog(pMainCompNo, pCompNo, pFormID, pError, ref _errCode, ref _errMessage);
            }
        }

        private void WriteApiLog(int pCompNo, string pApiName, string pQueryStr, string pPostData, string pTranType, string pSrc, string pResponse, Int64? pReferRID, string pStatus = "O", DateTime? pActionDt = null, string pType = "") {
            int? _errCode = 0;
            string _errMessage = "";
            using (WebApiDataContext _dc = new WebApiDataContext(connectionString)) {
                _dc.WriteApiLog(pCompNo, pApiName, pQueryStr, pPostData, pTranType, pSrc, pResponse, 0, pReferRID, pStatus, pActionDt, pType, ref _errCode, ref _errMessage);
            }
        }

        public ApiUOResult Process_AgentCard(Process_AgentCardRt pRt) {

            ApiUOResult _rtn = new ApiUOResult() { wResponseCode = "1" };
            string _errCode = "";
            string _errMsg = "";
            string _repsonseCode = "1";
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _dc.Process_AgentCard(pRt.pTxId, pRt.pCompNo, pRt.pCardNo, pRt.pShopName, pRt.pInternalTx, pRt.pCardType, pRt.pTxTime,
                            pRt.pTxYear, pRt.pTxMonth, pRt.pTotalPrice, pRt.pCompsumptionType, pRt.pExpCategory, pRt.pCurrCode, pRt.bMainCompNo,
                            pRt.pCustName, pRt.pAuthorizer_CRM, pRt.pProductCategory, pRt.pProductDetail,
                            ref _errCode, ref _errMsg, ref _repsonseCode);
                    _rtn.wErrorCode = _errCode;
                    _rtn.wMessage = _errMsg;
                    _rtn.wResponseCode = _repsonseCode;
                    if (_repsonseCode == "1")
                        _rtn.wTxID = "1";
                }
            } catch (Exception _ex) {
                _rtn.wResponseCode = "0";
                _rtn.wErrorCode = "1000";
                _rtn.wMessage = "Unhandled Error: " + _ex.Message;
            }
            return _rtn;
        }

        public ApiUOResult Process_AgentCardOperate(string pAgentCode, string pCardNo, string pCardType, string pMethod, string pReceived) {
            string _responseCode, _errorCode, _message;
            _responseCode = _errorCode = _message = "";
            ApiUOResult _rtn = new ApiUOResult();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString)) {
                    var _q = _dc.GetAgentByCode_UoOperate(pAgentCode).ToList();
                    if (!_q.Any()) {
                        _responseCode = "0"; _errorCode = "1001"; _message = "Agent Code Not Found";
                        goto addresult;
                    }
                    string _agentCodeIn = _q.FirstOrDefault().wAgentCodeIn;
                    if (string.IsNullOrEmpty(_agentCodeIn)) {
                        _responseCode = "0"; _errorCode = "1001"; _message = "Agent Code Not Found";
                        goto addresult;
                    }
                    if (string.IsNullOrEmpty(pCardNo) || string.IsNullOrEmpty(pCardType) || string.IsNullOrEmpty(pMethod)) {
                        _responseCode = "0"; _errorCode = "1002"; _message = "Parameter Missing";
                        goto addresult;
                    }
                    string _errMsg = "";
                    int? _mainComp = 0;
                    int? _rtnCode = 0;
                    _dc.GetMainCompNo(null, __Default_LocationGrp, ref _mainComp);
                    _mainComp = _mainComp ?? 0;
                    //mAgentCard _agentCard;
                    List<GetAgentCard_V2Result> _lst = new List<GetAgentCard_V2Result>();
                    SetAgentCardRt _rt = new SetAgentCardRt();
                    _rt.bMainCompNo = 99;
                    _rt.wLst = _lst;
                    GetAgentCard_V2Result _agentCard = new GetAgentCard_V2Result();
                    if (pMethod == "C") { // Create                
                        List<GetAgentCard_V2Result> _qAgentCard = GetAgentCard_V2(0, "", pCardNo, "", "");
                        if (_qAgentCard.Where(q => q.wStatus == 'A').Any()) {
                            _responseCode = "0"; _errorCode = "1005"; _message = "Card Exists";
                            goto addresult;
                        } else if (_qAgentCard.Where(q => q.wStatus == 'T' && q.wAgentCodeIn == _agentCodeIn).Any()) {
                            _agentCard = _qAgentCard.Where(q => q.wStatus == 'T').FirstOrDefault();
                            _agentCard.wStatus = 'A';
                            _agentCard.wUpdBy = 1000001557;
                            _agentCard.wUpdDt = DateTime.UtcNow.AddHours(8);
                            _rt.bActionType = 'U';
                            _lst.Add(_agentCard);
                            UpdateMAgentCard(_rt, ref _rtnCode, ref _errMsg);
                        } else {
                            char _permission = 'N';
                            if (pCardType == "3") _permission = 'Y';

                            _agentCard.wAgentCodeIn = _agentCodeIn;
                            _agentCard.wCompNo = _mainComp;
                            _agentCard.wCardNo = pCardNo;
                            _agentCard.wType = pCardType;
                            _agentCard.wShowComm = _permission;
                            _agentCard.wShowDeposit = _permission;
                            _agentCard.wShowDepositCard = _permission;
                            _agentCard.wShowDrink = _permission;
                            _agentCard.wShowExp = _permission;
                            _agentCard.wShowIOU = _permission;
                            _agentCard.wShowIOU_DnLv = _permission;
                            _agentCard.wShowRoll = _permission;
                            _agentCard.wShowRoll_DnLv = _permission;
                            _agentCard.wIsReceive = (pReceived ?? "").FirstOrDefault();
                            _agentCard.wCreditAmt = 0;
                            _agentCard.wExpireDate = null;
                            _agentCard.wStatus = 'A';
                            _agentCard.wUpdBy = 1000001557;
                            _agentCard.wUpdDt = DateTime.UtcNow.AddHours(8);
                            _rt.bActionType = 'I';
                            _lst.Add(_agentCard);
                            InsertMAgentCard(_rt, ref _rtnCode, ref _errMsg);
                        }

                    } else if (pMethod == "A" || pMethod == "D") {    // Edit or Delete               
                        _agentCard = GetAgentCard_V2(0, _agentCodeIn, pCardNo, pCardType, "A").FirstOrDefault();
                        if (_agentCard == null) {
                            _responseCode = "0"; _errorCode = "1003"; _message = "Card Number Not Found";
                            goto addresult;
                        }
                        if (pMethod == "A") {
                            char _permission = 'N';
                            if (pCardType == "3") _permission = 'Y';
                            _agentCard.wAgentCodeIn = _agentCodeIn;
                            _agentCard.wCardNo = pCardNo;
                            _agentCard.wType = pCardType;
                            _agentCard.wShowComm = _permission;
                            _agentCard.wShowDeposit = _permission;
                            _agentCard.wShowDepositCard = _permission;
                            _agentCard.wShowDrink = _permission;
                            _agentCard.wShowExp = _permission;
                            _agentCard.wShowIOU = _permission;
                            _agentCard.wShowIOU_DnLv = _permission;
                            _agentCard.wShowRoll = _permission;
                            _agentCard.wShowRoll_DnLv = _permission;
                            _agentCard.wUpdBy = 1000001557;
                            _agentCard.wUpdDt = DateTime.UtcNow.AddHours(8);
                            _lst.Add(_agentCard);
                            _rt.bActionType = 'U';
                            UpdateMAgentCard(_rt, ref _rtnCode, ref _errMsg);
                        } else {
                            _agentCard.wStatus = 'T';
                            _agentCard.wUpdBy = 1000001557;
                            _agentCard.wUpdDt = DateTime.UtcNow.AddHours(8);
                            _lst.Add(_agentCard);
                            _rt.bActionType = 'U';
                            UpdateMAgentCardNoUpdateUO(_rt, ref _rtnCode, ref _errMsg);
                            //DeleteMAgentCard(_agentCard);
                        }
                    }
                    _responseCode = "1";
                    addresult:
                    _rtn.wResponseCode = _responseCode;
                    _rtn.wErrorCode = _errorCode;
                    _rtn.wMessage = _message;
                    //_apiResult.DrinkCollect.Add(new apiUOAgentDrinkLst());

                }
            } catch (Exception _ex) {
                _rtn.wResponseCode = "0";
                _rtn.wErrorCode = "1000";
                _rtn.wMessage = "Unhandled Error: " + _ex.Message;
            }
            return _rtn;

        }

        public void UpdateMAgentCard(SetAgentCardRt pRt, ref int? errCode, ref string errMsg) {
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString)) {
                    XElement _pXML = null;
                    string _XMLStr = Transform.ToXML<GetAgentCard_V2Result>(pRt.wLst).InnerXml;
                    _pXML = XElement.Parse(_XMLStr);
                    //進行更新操作
                    _dc.SetAgentCard(_pXML, pRt.bActionType, pRt.bMainCompNo, "", ref errCode, ref errMsg);

                    GetAgentCard_V2Result _currentmAgentCard = pRt.wLst.FirstOrDefault();
                    DateTime? lastUpdDt = GetAgentCard_V2(0, _currentmAgentCard.wCardCodeIn, "", "", "").FirstOrDefault().wUpdDt;
                    //this.ObjectContext.mAgentCard.Where(q => q.wCardCodeIn == _currentmAgentCard.wCardCodeIn).FirstOrDefault().wUpdDt;
                    GetAgentCard_V2Result _vwAgentCard = new GetAgentCard_V2Result();
                    if (!string.IsNullOrEmpty(_currentmAgentCard.wAgentCodeIn)) {
                        if (GetAgentCard_V2(_currentmAgentCard.RowID, "", "", "", "").Any()) {
                            _vwAgentCard = GetAgentCard_V2(_currentmAgentCard.RowID, "", "", "", "").FirstOrDefault();
                        }
                    }

                    // Sync to UO (Card Info)
                    String _consumption_method = "";
                    if (_currentmAgentCard.wCreditType == "SOLE")
                        _consumption_method = "D";
                    else if (_currentmAgentCard.wCreditType == "SHARE")
                        _consumption_method = "S";
                    else
                        _consumption_method = "N";
                    Dictionary<string, string> _dict = new Dictionary<string, string>(){
                    {"system_id","ACSRollex"},
                    {"license_key","42e1b32782cf58bc453499d5177c6c7d"},
                    {"card_no", _currentmAgentCard.wCardNo},
                    {"pri_card_no", _vwAgentCard.wMainCardNo},
                    {"card_type", _currentmAgentCard.wType},
                    {"first_name", _currentmAgentCard.wCName_First},
                    {"last_name", _currentmAgentCard.wCName_Last},
                    {"e_first_name", _currentmAgentCard.wEName_First},
                    {"e_last_name", _currentmAgentCard.wEName_Last},
                    {"birthday", (_currentmAgentCard.wBirthDay!=null)?_currentmAgentCard.wBirthDay.Value.ToString(ConstantString.STR_DATE):""},
                    {"id_no", _currentmAgentCard.wIdNo},
                    {"tel_num", _currentmAgentCard.wTelNo},
                    {"tel_country_code", _currentmAgentCard.wTelCountryCode},
                    {"agent_code", _vwAgentCard.wAgentCode},
                    {"parent_agent_code", _vwAgentCard.wMainAgentCode},
                    {"credit", (_currentmAgentCard.wCreditAmt??0).ToString()},
                    {"consumption_method", _consumption_method},
                    {"casino_id", "99"},
                    {"action", "2"}
                };

                    string _response = PostDataToRESTSimple(UOApiAddress() + "/rest/agent_card.php", _dict, "agent_card", _currentmAgentCard.RowID, false);

                    //WriteApiLog(99, "updateMemberCard", "", "", "O", "RollsMary", "", _currentmAgentCard.RowID);  -- Cancel CRM2011 Old API 20160323

                    //Sync To UOApp (Main Card's Agent Info)
                    if (_currentmAgentCard.wType == "3") {
                        if (UOAppAddress() != "") {
                            GetAgentByCodeInResult _agent = _dc.GetAgentByCodeIn(_currentmAgentCard.wAgentCodeIn).FirstOrDefault();

                            _dict = new Dictionary<string, string>(){
                                {"acsid", _agent.wAgentCodeIn},
                                {"AgentType", _agent.wType},
                                {"AgentCode", _agent.wAgentCode},
                                {"CardNo", _currentmAgentCard.wStatus=='A'?_currentmAgentCard.wCardNo:string.Empty},
                                {"AgentCName", _agent.wCName},
                                {"AgentEName", _agent.wEName},
                                {"Sex", _agent.wSex.ToString()},
                                {"Nationality", _agent.wNationality},
                                {"AccountTypeName", ""},
                                {"BirthDate", _agent.wBirthDate == null? "":_agent.wBirthDate.Value.ToString(ConstantString.STR_DATE)},
                                {"Tel", ""},
                                {"IdCardNo", _agent.wIDNo},
                                {"IdCardType", _agent.wIDType},
                                {"ActionType", "U"},
                                {"Status", _agent.wStatus == 'A'?"A":"D"},
                            };

                            PostDataToRESTSimple(UOAppAddress() + "CustomerData/CustomerInformation", _dict, "UOAppAgent", _agent.RowID, false);
                        }
                    }
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("UpdateMAgentCard", _ex);
                throw new Exception(_ex.Message);
            }
        }

        private void InsertMAgentCard(SetAgentCardRt pRt, ref int? errCode, ref string errMsg) {
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString)) {
                    XElement _pXML = null;
                    string _XMLStr = Transform.ToXML<GetAgentCard_V2Result>(pRt.wLst).InnerXml;
                    _pXML = XElement.Parse(_XMLStr);
                    //進行插入操作
                    _dc.SetAgentCard(_pXML, pRt.bActionType, pRt.bMainCompNo, "", ref errCode, ref errMsg);
                    GetAgentCard_V2Result _mAgentCard = pRt.wLst.FirstOrDefault();

                    // WriteApiLog(99, "updateMemberCard", "", "", "O", "RollsMary", "", _mAgentCard.RowID);  -- Cancel CRM2011 Old API 20160323
                    //Sync To UOApp
                    if (_mAgentCard.wType == "3") {
                        if (UOAppAddress() != "") {
                            GetAgentByCodeInResult _agent = _dc.GetAgentByCodeIn(_mAgentCard.wAgentCodeIn).FirstOrDefault();

                            Dictionary<string, string> _dict = new Dictionary<string, string>(){
                                {"acsid", _agent.wAgentCodeIn},
                                {"AgentType", _agent.wType},
                                {"AgentCode", _agent.wAgentCode},
                                {"CardNo", _mAgentCard.wCardNo},
                                {"AgentCName", _agent.wCName},
                                {"AgentEName", _agent.wEName},
                                {"Sex", _agent.wSex.ToString()},
                                {"Nationality", _agent.wNationality},
                                {"AccountTypeName", ""},
                                {"BirthDate", _agent.wBirthDate == null? "":_agent.wBirthDate.Value.ToString(ConstantString.STR_DATE)},
                                {"Tel", ""},
                                {"IdCardNo", _agent.wIDNo},
                                {"IdCardType", _agent.wIDType},
                                {"ActionType", "U"},
                                {"Status", _agent.wStatus == 'A'?"A":"D"},
                            };

                            PostDataToRESTSimple(UOAppAddress() + "CustomerData/CustomerInformation", _dict, "UOAppAgent", _agent.RowID, false);
                        }
                    }
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("InsertMAgentCard", _ex);
                throw new Exception(_ex.Message);
            }
        }

        private void UpdateMAgentCardNoUpdateUO(SetAgentCardRt pRt, ref int? errCode, ref string errMsg) {
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString)) {
                    XElement _pXML = null;
                    string _XMLStr = Transform.ToXML<GetAgentCard_V2Result>(pRt.wLst).InnerXml;
                    _pXML = XElement.Parse(_XMLStr);
                    //進行更新操作
                    _dc.SetAgentCard(_pXML, pRt.bActionType, pRt.bMainCompNo, "", ref errCode, ref errMsg);
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("UpdateMAgentCardNoUpdateUO", _ex);
                throw new Exception(_ex.Message);
            }
        }

        private string PostDataToRESTSimple(string endPoint, Dictionary<string, string> paramters, string pApiName = "", Int64? pReferRID = null, bool? pIsNow = true, DateTime? pActionDt = null, string pApiLogType = "") {
            //SKIP API TO VLine first
            if (pApiName.StartsWith("v")) return "";

            string _responseStr = string.Empty;
            var populatedEndPoint = Utils.CreateFormattedPostRequest(paramters);
            byte[] bytes = Encoding.UTF8.GetBytes(populatedEndPoint);
            int _timeout = 5000;
            string _isLive = "";

            int.TryParse(Utils.GetConfigValue("smsTimeOut"), out _timeout);
            _isLive = Utils.GetConfigValue("IsLive");

            if ((pIsNow ?? false) && _isLive == "Y") {
                try {
                    HttpWebRequest _request = Utils.CreateWebRequest(endPoint, bytes.Length);
                    _request.Timeout = _timeout;
                    if (endPoint.StartsWith("https")) {
                        ServicePointManager.ServerCertificateValidationCallback = delegate { return true; };
                        ServicePointManager.SecurityProtocol = SecurityProtocolType.Ssl3;
                        _request.ProtocolVersion = HttpVersion.Version10;
                    }
                    using (var requestStream = _request.GetRequestStream()) {
                        requestStream.Write(bytes, 0, bytes.Length);
                    }

                    HttpWebResponse _response = (HttpWebResponse)_request.GetResponse();
                    _responseStr = new StreamReader(_response.GetResponseStream()).ReadToEnd().ToString();
                } catch (Exception ex) {
                    _responseStr = "[Err]" + ex.Message + "\r\n" + ex.StackTrace + "\r\n" + _responseStr;
                }
            }

            WriteApiLog(99, pApiName, endPoint, populatedEndPoint.ToString(), "O", "RollsMary", String.Empty, pReferRID, ((pIsNow ?? false) || _isLive != "Y") ? "C" : "O", pActionDt, pApiLogType);

            return _responseStr;
        }

        public List<spqGetEliteCustInfoResult> GetEliteCustInfo(GetEliteCustInfoRt pRt, ref string pMsg) {
            var _rtnList = new List<spqGetEliteCustInfoResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtnList = _dc.spqGetEliteCustInfo(pRt.pEliteCodeIn, pRt.pCardNum, pRt.pCName, pRt.pEName, pRt.pID, pRt.pPhone, ref pMsg).ToList();
                    _rtnList.ForEach(i => {
                        if (i.wCardNum == null)
                            i.wCardNum = "";
                        if (i.wEliteCodeIn == null)
                            i.wEliteCodeIn = "";
                    });
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetEliteCustInfo", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<spqGetUOAgentTranferToResult> GetUOAgentTranferTo(GetUOAgentTranferToRt pRt, ref string pMsg) {
            var _rtnList = new List<spqGetUOAgentTranferToResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtnList = _dc.spqGetUOAgentTranferTo(pRt.pAgentCodeIn, pRt.pLatestMonth).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetUOAgentTranferTo", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<spqGetEliUoEliteMemberSummaryResult> GetEliUoEliteMemberSummary(GetEliUoEliteMemberSummaryRt pRt, ref string pMsg) {
            var _rtnList = new List<spqGetEliUoEliteMemberSummaryResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtnList = _dc.spqGetEliUoEliteMemberSummary(pRt.pEliteCodeIn).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetEliUoEliteMemberSummary", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        //public List<spqGetEliUoEliteMemberSummaryResult> GetEliUoEliteMemberSummary(GetEliUoEliteMemberSummaryRt pRt, ref string pMsg) {
        //    var _rtnList = new List<spqGetEliUoEliteMemberSummaryResult>();
        //    try {
        //        using (WebApiDataContext _dc = new WebApiDataContext(connectionString)) {
        //            _rtnList = _dc.spqGetEliUoEliteMemberSummary(pRt.pEliteCodeIn).ToList();
        //            pMsg = "OK";
        //        }
        //    }
        //    catch (Exception _ex) {
        //        pMsg = _ex.Message;
        //        AcsUtils.WriteEvtLog("　", _ex);
        //        throw new Exception(_ex.Message);
        //    }
        //    return _rtnList;
        //}

        public List<spqGetEliUoRollingSummaryResult> GetEliUoEliteRollingSummary(GetEliUoEliteRollingSummaryRt pRt, ref string pMsg) {
            var _rtnList = new List<spqGetEliUoRollingSummaryResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtnList = _dc.spqGetEliUoRollingSummary(pRt.pAgentCodeIn, pRt.pEliteCodeIn, pRt.pYearMth).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetEliUoEliteRollingSummary", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<spqGetEliUoRollingCompanySummaryResult> GetEliUoEliteRollingCompanySummary(GetEliUoEliteRollingCompanySummaryRt pRt, ref string pMsg) {
            var _rtnList = new List<spqGetEliUoRollingCompanySummaryResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtnList = _dc.spqGetEliUoRollingCompanySummary(pRt.pAgentCodeIn, pRt.pEliteCodeIn, pRt.pYearMth).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetEliUoEliteRollingCompanySummary", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;

        }
        public List<spqGetEliUoRollingListResult> GetEliUoEliteRollingList(GetEliUoEliteRollingListRt pRt, ref string pMsg) {
            var _rtnList = new List<spqGetEliUoRollingListResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtnList = _dc.spqGetEliUoRollingList(pRt.pAgentCodeIn, pRt.pEliteCodeIn, pRt.pYearMth, pRt.pCompNo).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetEliUoEliteRollingList", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<spqGetEliUoWinLossSummaryResult> GetEliUoEliteWinLossSummary(GetEliUoEliteWinLossSummaryRt pRt, ref string pMsg) {
            var _rtnList = new List<spqGetEliUoWinLossSummaryResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtnList = _dc.spqGetEliUoWinLossSummary(pRt.pAgentCodeIn, pRt.pEliteCodeIn, pRt.pYearMth).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetEliUoEliteWinLossSummary", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<spqGetEliUoWinLossListResult> GetEliUoEliteWinLossList(GetEliUoEliteWinLossListRt pRt, ref string pMsg) {
            var _rtnList = new List<spqGetEliUoWinLossListResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtnList = _dc.spqGetEliUoWinLossList(pRt.pAgentCodeIn, pRt.pEliteCodeIn, pRt.pYearMth).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetEliUoEliteWinLossList", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<spqGetEliUoExpenseSummaryResult> GetEliUoEliteExpenseSummary(GetEliUoEliteExpenseSummaryRt pRt, ref string pMsg) {
            var _rtnList = new List<spqGetEliUoExpenseSummaryResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtnList = _dc.spqGetEliUoExpenseSummary(pRt.pEliteCodeIn, pRt.pAgentCodeIn, pRt.pYearMth).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetEliUoEliteExpenseSummary", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<spqGetEliUoExpenseGroupSummaryResult> GetEliUoEliteExpenseGroupSummary(GetEliUoEliteExpenseGroupSummaryRt pRt, ref string pMsg) {
            var _rtnList = new List<spqGetEliUoExpenseGroupSummaryResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtnList = _dc.spqGetEliUoExpenseGroupSummary(pRt.pEliteCodeIn, pRt.pAgentCodeIn, pRt.pYearMth).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetEliUoEliteExpenseGroupSummary", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<spqGetEliUoExpenseListResult> GetEliUoEliteExpenseList(GetEliUoEliteExpenseListRt pRt, ref string pMsg) {
            var _rtnList = new List<spqGetEliUoExpenseListResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtnList = _dc.spqGetEliUoExpenseList(pRt.pEliteCodeIn, pRt.pAgentCodeIn, pRt.pYearMth, pRt.pBonusPtType, pRt.pExpType).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetEliUoEliteExpenseList", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<spqGetEliUoEliteSummary_AmountResult> GetEliUoEliteSummary_Amount(GetEliUoEliteSummary_AmountRt pRt, ref string pMsg) {
            var _rtnList = new List<spqGetEliUoEliteSummary_AmountResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtnList = _dc.spqGetEliUoEliteSummary_Amount(pRt.pEliteCodeIn).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetEliUoEliteSummary_Amount", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<spqGetEliUoGiftListResult> GetEliUoEliteGiftList(GetEliUoEliteGiftListRt pRt, ref string pMsg) {
            var _rtnList = new List<spqGetEliUoGiftListResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtnList = _dc.spqGetEliUoGiftList(pRt.pEliteCodeIn).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetEliUoEliteGiftList", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<spqGetEliUoCustomerIOUPerCompanyResult> GetEliUoEliteCustomerIOUPerCompany(GetEliUoEliteCustomerIOUPerCompanyRt pRt, ref string pMsg) {
            var _rtnList = new List<spqGetEliUoCustomerIOUPerCompanyResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtnList = _dc.spqGetEliUoCustomerIOUPerCompany(pRt.pEliteCodeIn, pRt.pData).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetEliUoEliteCustomerIOUPerCompany", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<spqGetEliUoCustomerIOUListResult> GetEliUoCustomerIOUList(GetEliUoCustomerIOUListRt pRt, ref string pMsg) {
            var _rtnList = new List<spqGetEliUoCustomerIOUListResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtnList = _dc.spqGetEliUoCustomerIOUList(pRt.pEliteCodeIn, pRt.pCompNo, pRt.pDate).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetEliUoCustomerIOUList", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetUsrByActionCodeResult> GetUsrByActionCode(GetUsrByActionCodeRt pRt, ref string pMsg) {
            var _rtnList = new List<GetUsrByActionCodeResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetUsrByActionCode(pRt.pActionCode).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetUsrByActionCode", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetUOAPP_UsrResult> GetUOAPP_Usr(ref string pMsg) {
            var _rtnList = new List<GetUOAPP_UsrResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    //_dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetUOAPP_Usr().ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetUOAPP_Usr", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<spqGetUoIOUSummaryResult> GetUoIouSummary(GetUoIouSummaryRt pRt, ref string pMsg) {
            var _rtnList = new List<spqGetUoIOUSummaryResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    //_dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.spqGetUoIOUSummary(pRt.pAgentCodeIn, pRt.pType, pRt.pDate, pRt.pCompNo, pRt.pCurrCode, pRt.pLocationGrp).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetUoIouSummary", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<spqGetUoSpecialIOUSummaryResult> GetUoSpIouSummary(GetUoSpIouSummaryRt pRt, ref string pMsg) {
            var _rtnList = new List<spqGetUoSpecialIOUSummaryResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    //_dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.spqGetUoSpecialIOUSummary(pRt.pAgentCodeIn, pRt.pType, pRt.pDate, pRt.pCompNo, pRt.pIOUType, pRt.pCurrCode, pRt.pLocationGrp).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetUoSpIouSummary", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<spqGetUoCompanyIouSummaryResult> GeUoCompanyIouSummary(GeUoCompanyIouSummaryRt pRt, ref string pMsg) {
            var _rtnList = new List<spqGetUoCompanyIouSummaryResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    //_dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.spqGetUoCompanyIouSummary(pRt.pDate, pRt.pAgentCodeIn, pRt.pType, pRt.pCurrCode, pRt.pLocationGrp).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GeUoCompanyIouSummary", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<spqGetUoAgentPenaltyLstResult> GetUoAgentPenaltyLst(GetUoAgentPenaltyLstRt pRt, ref string pMsg) {
            var _rtnList = new List<spqGetUoAgentPenaltyLstResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    //_dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.spqGetUoAgentPenaltyLst(pRt.pAgentCodeIn, pRt.pDateTime, pRt.pCurrCode, pRt.pLocationGrp).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetUoAgentPenaltyLst", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<spqGetUoIOURecordHisResult> GetUoIOURecordHis(GetUoIOURecordHisRt pRt, ref string pMsg) {
            var _rtnList = new List<spqGetUoIOURecordHisResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    //_dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.spqGetUoIOURecordHis(pRt.pRefNo).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetUoIOURecordHis", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<spqGetUoIOUByCageByAgentResult> GetUoAgentIouList(GetUoAgentIouListRt pRt, ref string pMsg) {
            var _rtnList = new List<spqGetUoIOUByCageByAgentResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    //_dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.spqGetUoIOUByCageByAgent(pRt.pAgentCodeIn, pRt.pCompNo, pRt.pDate, pRt.pCurrCode, pRt.pLocationGrp).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetUoAgentIouList", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<spqGetUoBorrowerIouRecordResult> GetUoBorrowerIouRecord(GetUoXRt pRt, ref string pMsg) {
            var _rtnList = new List<spqGetUoBorrowerIouRecordResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    //_dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.spqGetUoBorrowerIouRecord(pRt.pAgentCodeIn, pRt.pRefNo, pRt.pCompNo, pRt.pCurrCode, pRt.pLocationGrp).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetUoBorrowerIouRecord", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<spqGetUoSpecialIOUByCageByAgentResult> GetUoAgentSpIouList(GetUoXRt pRt, ref string pMsg) {
            var _rtnList = new List<spqGetUoSpecialIOUByCageByAgentResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    //_dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.spqGetUoSpecialIOUByCageByAgent(pRt.pAgentCodeIn, pRt.pCompNo, pRt.pDate, pRt.pType, pRt.pCurrCode, pRt.pLocationGrp).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetUoAgentSpIouList", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<spqGetUoBorrowerSpecialIouRecordResult> GetUoBorrowerSpIouRecord(GetUoXRt pRt, ref string pMsg) {
            var _rtnList = new List<spqGetUoBorrowerSpecialIouRecordResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    //_dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.spqGetUoBorrowerSpecialIouRecord(pRt.pAgentCodeIn, pRt.pRefNo, pRt.pCompNo, pRt.pType, pRt.pCurrCode, pRt.pLocationGrp).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetUoBorrowerSpIouRecord", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetUoChipTranByAgentCodeCageResult> GetUoChipTranByAgentCodeCage(GetUoXRt pRt, ref string pMsg) {
            var _rtnList = new List<GetUoChipTranByAgentCodeCageResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    //_dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetUoChipTranByAgentCodeCage(pRt.pAgentCodeIn, pRt.pType, pRt.pDate, pRt.pCurrCode, pRt.pLocationGrp).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetUoChipTranByAgentCodeCage", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetUoChipTranByRowIDResult> GetUoChipTranByRowID(GetUoXRt pRt, ref string pMsg) {
            var _rtnList = new List<GetUoChipTranByRowIDResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    //_dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetUoChipTranByRowID(pRt.pRowID).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetUoChipTranByRowID", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetEIOUTranByIouRefResult> GetEIOUTranByIouRef(GetUoXRt pRt, ref string pMsg) {
            var _rtnList = new List<GetEIOUTranByIouRefResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    //_dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetEIOUTranByIouRef(pRt.pRefNo).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetEIOUTranByIouRef", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetUoCapitalTranByAgentCodeInByDateResult> GetUoCapitalTranByAgentCodeInByDate(GetUoXRt pRt, ref string pMsg) {
            var _rtnList = new List<GetUoCapitalTranByAgentCodeInByDateResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    //_dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetUoCapitalTranByAgentCodeInByDate(pRt.pAgentCodeIn, pRt.pType, pRt.pDate, pRt.pCurrCode, pRt.pLocationGrp).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetUoCapitalTranByAgentCodeInByDate", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetUoCapitalTranByRowIDResult> GetUoCapitalTranByRowID(GetUoXRt pRt, ref string pMsg) {
            var _rtnList = new List<GetUoCapitalTranByRowIDResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    //_dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetUoCapitalTranByRowID(pRt.pRowID).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetUoCapitalTranByRowID", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<spqGetUoRollingByYearMthResult> GetUoAgentRollingByYearMth(GetUoXRt pRt, ref string pMsg) {
            var _rtnList = new List<spqGetUoRollingByYearMthResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    //_dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.spqGetUoRollingByYearMth(pRt.pAgentCodeIn, pRt.pYear, pRt.pMth, pRt.pCurrCode, pRt.pLocationGrp).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetUoAgentRollingByYearMth", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<spqGetUoRollingWinLossByYearMthResult> GetUoRollingWinLossByYearMth(GetUoXRt pRt, ref string pMsg) {
            var _rtnList = new List<spqGetUoRollingWinLossByYearMthResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    //_dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.spqGetUoRollingWinLossByYearMth(pRt.pAgentCodeIn, pRt.pYearMth, pRt.pCompNo, pRt.pCurrCode, pRt.pLocationGrp).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetUoRollingWinLossByYearMth", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetCompanyResult> GetCompany(GetCompanyRt pRt, ref string pMsg) {
            var _rtnList = new List<GetCompanyResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    //_dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetCompany(pRt.pLocation, pRt.pPageSize, pRt.pPageNum, pRt.pCName).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetCompany", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<spqGetUoAgentDrinkSummaryResult> GetUoBonusPointSummary(GetUoXRt pRt, ref string pMsg) {
            var _rtnList = new List<spqGetUoAgentDrinkSummaryResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    //_dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.spqGetUoAgentDrinkSummary(pRt.pAgentCodeIn, pRt.pYearMth, pRt.pBonusPtType, pRt.pCurrCode, pRt.pLocationGrp).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetUoBonusPointSummary", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetUoExpTranByAgentCodeInYearMthResult> GetUoExpTranByAgentCodeInYearMth(GetUoXRt pRt, ref string pMsg) {
            var _rtnList = new List<GetUoExpTranByAgentCodeInYearMthResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    //_dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetUoExpTranByAgentCodeInYearMth(pRt.pAgentCodeIn, pRt.pYearMth, pRt.pDrinkGroup).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetUoExpTranByAgentCodeInYearMth", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<spqGetUoBFExpenseResult> GetUoCollectedBonusPoint(GetUoXRt pRt, ref string pMsg) {
            var _rtnList = new List<spqGetUoBFExpenseResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    //_dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.spqGetUoBFExpense(0, pRt.pYearMth, pRt.pAgentCodeIn, "DRINK").ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetUoCollectedBonusPoint", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetUoCompanyByDrinkGrpResult> GetUoCompanyByDrinkGrp(GetUoXRt pRt, ref string pMsg) {
            var _rtnList = new List<GetUoCompanyByDrinkGrpResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    //_dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetUoCompanyByDrinkGrp(pRt.pDrinkGroup).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetUoCompanyByDrinkGrp", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<spqGetUoCompCommDrinkDtlByAgentResult> GetUoCompCommByAgent(GetUoXRt pRt, ref string pMsg) {
            var _rtnList = new List<spqGetUoCompCommDrinkDtlByAgentResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    //_dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.spqGetUoCompCommDrinkDtlByAgent(pRt.pCompNo, pRt.pYearMth, pRt.pAgentCodeIn, pRt.pType, pRt.pCurrCode, pRt.pLocationGrp).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetUoCompCommByAgent", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetUoCompeExpTranByAgentCodeInYearMthResult> GetUoCompeExpTranByAgentCodeInYearMth(GetUoXRt pRt, ref string pMsg) {
            var _rtnList = new List<GetUoCompeExpTranByAgentCodeInYearMthResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    //_dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetUoCompeExpTranByAgentCodeInYearMth(pRt.pAgentCodeIn, pRt.pYearMth, pRt.pCompNo).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetUoCompeExpTranByAgentCodeInYearMth", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<spqGetUoAgentCommByCompResult> GetUoAgentCommByComp(GetUoXRt pRt, ref string pMsg) {
            var _rtnList = new List<spqGetUoAgentCommByCompResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    //_dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.spqGetUoAgentCommByComp(pRt.pCompNo, pRt.pYearMth, pRt.pAgentCodeIn, pRt.pDnAgentCodeIn, pRt.pCurrCode, pRt.pLocationGrp).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetUoAgentCommByComp", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<spqGetUoAgentSummary_IOURollByCageResult> GetUoIouRollList(GetUoXRt pRt, ref string pMsg) {
            var _rtnList = new List<spqGetUoAgentSummary_IOURollByCageResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    //_dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.spqGetUoAgentSummary_IOURollByCage(pRt.pAgentCode, pRt.pCurrCode, pRt.pLocationGrp).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetUoIouRollList", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<spqGetUoSubAgentIncomeResult> GetUoSubAgentIncome(GetUoXRt pRt, ref string pMsg) {
            var _rtnList = new List<spqGetUoSubAgentIncomeResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    //_dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.spqGetUoSubAgentIncome(pRt.pAgentCode, pRt.pCurrCode, pRt.pLocationGrp).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetUoSubAgentIncome", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<spqGetUoSubAgentInfoResult> GetUoSubAgentInfo(GetUoXRt pRt, ref string pMsg) {
            var _rtnList = new List<spqGetUoSubAgentInfoResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    //_dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.spqGetUoSubAgentInfo(pRt.pAgentCodeIn, pRt.pSearchKey, pRt.pOrderKey).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetUoSubAgentInfo", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetAgentPhotoByAgentCodeInResult> GetAgentPhotoByAgentCodeIn(GetUoXRt pRt, ref string pMsg) {
            var _rtnList = new List<GetAgentPhotoByAgentCodeInResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    //_dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetAgentPhotoByAgentCodeIn(pRt.pAgentCodeIn).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetAgentPhotoByAgentCodeIn", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<spqGetUoAgentTreeResult> GetUoAgentTree(GetUoXRt pRt, ref string pMsg) {
            var _rtnList = new List<spqGetUoAgentTreeResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    //_dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.spqGetUoAgentTree(pRt.pAgentCodeIn, pRt.pDnAgentCodeIn, pRt.pYearMth).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetUoAgentTree", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<spqGetUoRollingByAgentResult> GetUoRollingByAgent(GetUoXRt pRt, ref string pMsg) {
            var _rtnList = new List<spqGetUoRollingByAgentResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _dc.CommandTimeout = Params.DelayTimeMax;
                    _rtnList = _dc.spqGetUoRollingByAgent(pRt.pAgentCodeIn, pRt.pYearMth, pRt.pType, pRt.pCompNo, pRt.pCurrCode, pRt.pLocationGrp).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetUoRollingByAgent", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public decimal GetUoAgentCardBal(GetUoXRt pRt, ref string pMsg) {
            decimal? _result = 0;
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    //_dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _dc.GetUoAgentCardBal(pRt.pAgentCodeIn, ref _result);
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetUoAgentCardBal", _ex);
                throw new Exception(_ex.Message);
            }
            return _result ?? 0;
        }

        public string GetUoAgentCodeIn(GetUoXRt pRt, ref string pMsg) {
            string _result = string.Empty;
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    //_dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _dc.GetUoAgentCodeIn(pRt.pAgentCode, pRt.pType, ref _result);
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetUoAgentCodeIn", _ex);
                throw new Exception(_ex.Message);
            }
            return _result;
        }

        public List<spqGetUOAgentTranferToResult> GetUOAgentTranferTo(GetUoXRt pRt, ref string pMsg) {
            var _rtnList = new List<spqGetUOAgentTranferToResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    //_dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.spqGetUOAgentTranferTo(pRt.pAgentCodeIn, pRt.pLastMonth).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetUOAgentTranferTo", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetUoCusWinLossResult> GetUoCusWinLoss(GetUoXRt pRt, ref string pMsg) {
            var _rtnList = new List<GetUoCusWinLossResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    //_dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetUoCusWinLoss(pRt.pAgentCodeIn, pRt.pDate, pRt.pCurrCode, pRt.pLocationGrp).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetUoCusWinLoss", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<spqGetUoAgentSummary_AmountResult> GeUoAgentSummary_Amount(GetUoXRt pRt, ref string pMsg) {
            var _rtnList = new List<spqGetUoAgentSummary_AmountResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    //_dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.spqGetUoAgentSummary_Amount(pRt.pAgentCodeIn, pRt.pCurrCode, pRt.pLocationGrp, pRt.pLocation).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GeUoAgentSummary_Amount", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetUoAgentRollWinLossDetailResult> GetUoAgentRollWinLossDetail(GetUoXRt pRt, ref string pMsg) {
            var _rtnList = new List<GetUoAgentRollWinLossDetailResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    //_dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetUoAgentRollWinLossDetail(pRt.pYearMth, pRt.pTranNo).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetUoAgentRollWinLossDetail", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<spqGetUoSubAgentInfoDtlResult> GetUoSubAgentInfoDtl(GetUoXRt pRt, ref string pMsg) {
            var _rtnList = new List<spqGetUoSubAgentInfoDtlResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    //_dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.spqGetUoSubAgentInfoDtl(pRt.pAgentCodeIn, pRt.pLocation).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetUoSubAgentInfoDtl", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public ApiUOResult Process_AgentEatValue(string pCardNo, string pYearMonth) {
            ApiUOResult _rtn = new ApiUOResult();
            if (string.IsNullOrEmpty(pCardNo)) {
                _rtn.wResponseCode = "0"; _rtn.wErrorCode = "1001"; _rtn.wMessage = "Card Number Not Provided";
            }
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {

                    var _ac = _dc.GetAgent_ForEat(pCardNo).ToList();
                    if (!_ac.Any()) {
                        _rtn.wResponseCode = "0"; _rtn.wErrorCode = "1002"; _rtn.wMessage = "Card Number Not Found";
                    } else {
                        string _agentCodeIn = _ac.FirstOrDefault().wAgentCodeIn;
                        List<GetAgentCommDrinkResult> _q = _dc.GetAgentCommDrink(0, pYearMonth, _agentCodeIn, "", "Y", "Y", "Y", "", "").ToList<GetAgentCommDrinkResult>();
                        if (_q.Any()) {
                            List<GetAgentCommDrinkResult> _commDrinkLst = _q.ToList();
                            _rtn.DrinkCollect = new List<ApiUOAgentDrinkLst>();
                            foreach (GetAgentCommDrinkResult _commDrink in _commDrinkLst) {
                                _rtn.DrinkCollect.Add(new ApiUOAgentDrinkLst() {
                                    wAgentCode = _commDrink.wAgentCode,
                                    wAgentCodeIn = _commDrink.wAgentCodeIn,
                                    wCompNo = _commDrink.wCompNo ?? 0,
                                    wYear = pYearMonth.Substring(0, 4),
                                    wMonth = pYearMonth.Substring(4, 2),
                                    wCommAmt = (_commDrink.wComm ?? 0), // - (_commDrink.wExpenseC??0),
                                    wDrinkAmt = (_commDrink.wBFDrinkShare ?? 0) + //(_commDrink.wBFDrinkNonShare ?? 0) + 
                                                (_commDrink.wDrinkShare ?? 0),// + (_commDrink.wDrinkNonShare ?? 0),
                                    wExpAmt = _commDrink.wExpense ?? 0,
                                    wExpenseC = _commDrink.wExpenseC ?? 0
                                });
                            }
                        }
                        _rtn.wResponseCode = "1";
                    }
                }
            } catch (Exception e) {
                _rtn.wResponseCode = "0";
                _rtn.wErrorCode = "1000";
                _rtn.wMessage = "Unhandled Error: " + e.Message;
            }

            return _rtn;
        }

        public ApiUOResult Process_GetYongValue(string pCardNo, string pYearMonth) {
            ApiUOResult _rtn = new ApiUOResult();
            if (string.IsNullOrEmpty(pCardNo)) {
                _rtn.wResponseCode = "0"; _rtn.wErrorCode = "1001"; _rtn.wMessage = "Card Number Not Provided";
            }
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {

                    if (!GetAgentCard_V2(0, "", pCardNo, "", "A").Any()) {
                        _rtn.wResponseCode = "0"; _rtn.wErrorCode = "1002"; _rtn.wMessage = "Card Number Not Found";
                    } else {
                        GetAgentCard_V2Result _agentCard = GetAgentCard_V2(0, "", pCardNo, "", "A").FirstOrDefault();

                        decimal _tempCredit = 0;
                        string _year = pYearMonth.Substring(0, 4);
                        string _month = pYearMonth.Substring(4, 2);
                        var _qTempCredit = _dc.GetAgentCardCreditTran(_agentCard.wCardCodeIn, _year, _month);
                        if (_qTempCredit.Any()) {
                            _tempCredit = _qTempCredit.FirstOrDefault().wCreditAmt ?? 0;
                        }

                        _rtn.wCommAmt = (_agentCard.wCreditAmt ?? 0) + _tempCredit;
                        List<GetAgentCommDrinkResult> _q = _dc.GetAgentCommDrink(0, pYearMonth, _agentCard.wAgentCodeIn, "", "Y", "Y", "Y", "", "").ToList<GetAgentCommDrinkResult>();
                        if (_q.Any()) {
                            List<GetAgentCommDrinkResult> _commDrinkLst = _q.ToList();
                            foreach (GetAgentCommDrinkResult _commDrink in _commDrinkLst) {
                                _rtn.wCommAmt += (_commDrink.wComm ?? 0) + (_commDrink.wBFDrinkShare ?? 0) + (_commDrink.wDrinkShare ?? 0) - (_commDrink.wExpense ?? 0) - (_commDrink.wExpenseC ?? 0);
                            }
                        }
                        _rtn.wResponseCode = "1";
                    }
                }
            } catch (Exception e) {
                _rtn.wResponseCode = "0";
                _rtn.wErrorCode = "1000";
                _rtn.wMessage = "Unhandled Error: " + e.Message;
            }

            return _rtn;
        }

        public ApiUOResult Process_GetXiaoFeiByCardNo(string pCardNo, string pYearMonth) {
            ApiUOResult _rtn = new ApiUOResult();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {

                    if (!GetAgentCard_V2(0, "", pCardNo, "", "A").Any()) {
                        _rtn.wResponseCode = "0"; _rtn.wErrorCode = "1003"; _rtn.wMessage = "Card Not Found";
                    } else {
                        string _agentCodeIn = GetAgentCard_V2(0, "", pCardNo, "", "A").FirstOrDefault().wAgentCodeIn;
                        //Get Expense List And Sync to UO
                        var _expLst = _dc.GetExpForXiaoFeng(pYearMonth, pCardNo).ToList();
                        if (_expLst.Any()) {
                            foreach (GetExpForXiaoFengResult _exp in _expLst)
                                PostExpTran_ToUO(_exp, RecOperate.Ins);
                        }

                        _rtn.wResponseCode = "1";
                    }
                }
            } catch (Exception e) {
                _rtn.wResponseCode = "0";
                _rtn.wErrorCode = "1000";
                _rtn.wMessage = "Unhandled Error: " + e.Message;
            }


            return _rtn;
        }

        private string PostExpTran_ToUO(GetExpForXiaoFengResult pRec, RecOperate pOperation) {
            string _result = "";
            System.Net.WebClient _wc = new System.Net.WebClient();
            // Action
            int _action = 1;
            if (pOperation == RecOperate.Upd) _action = 2;
            if (pOperation == RecOperate.Del) _action = 3;
            // Card No (Main Card - 3)
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString)) {

                    if (!GetAgentCard_V2(0, pRec.wAgentCodeIn, "", "3", "A").Any()) {
                        return _result;
                    }
                    string _cardNo = GetAgentCard_V2(0, pRec.wAgentCodeIn, "", "3", "A").FirstOrDefault().wCardNo;
                    // Exp Type
                    string _expType = "";
                    var _expLst = _dc.GetExpenseByCode(pRec.wExpTypeCode).ToList();
                    if (_expLst.Any()) {
                        _expType = _expLst.FirstOrDefault().wCName;
                    }
                    // Year, Month
                    int _year = Convert.ToInt32(pRec.wYearMth.Substring(0, 4));
                    int _month = Convert.ToInt32(pRec.wYearMth.Substring(4, 2));
                    // Comp Mapping
                    string _mapCompNo = _dc.GetCompany_ByCompNo(pRec.wCompNo).ToList().FirstOrDefault().wMapCompNo.ToString();
                    //
                    //_cardNo = "1680268800033456"; //test
                    Dictionary<string, string> _dict = new Dictionary<string, string>(){
                    {"system_id","ACSRollex"},
                    {"license_key","42e1b32782cf58bc453499d5177c6c7d"},
                    {"action", _action.ToString()},
                    {"tx_id", pRec.wTranNo},
                    {"card_no", _cardNo},
                    {"type_str", _expType},
                    {"sub_type_str", pRec.wExpCName},
                    {"tx_time", Convert.ToDateTime(pRec.wCurDateTime).ToString(ConstantString.STR_DATETIME)},
                    {"tx_year", _year.ToString()},
                    {"tx_month", _month.ToString()},
                    {"amount", pRec.wUnit.ToString()},
                    {"unit_price", pRec.wPrice.ToString()},
                    {"total_price", pRec.wAmount.ToString()},
                    {"remarks", pRec.wRemark},
                    {"casino_id", _mapCompNo},
                    {"uptodate_eatvalue", "0"},
                };

                    _result = PostDataToRESTSimple(UOApiAddress() + "/rest/ticket_room_tx.php", _dict, "ticket_room_tx", pRec.RowID, false);
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("PostExpTran_ToUO", _ex);
                throw new Exception(_ex.Message);
            }
            return _result;
        }

        public ApiUOResult Process_UpdateCardNo(string pCardNo, string pOldCardNo, string pType, string pReceived) {
            ApiUOResult _rtn = new ApiUOResult();
            if (string.IsNullOrEmpty(pOldCardNo)) {
                _rtn.wResponseCode = "0"; _rtn.wErrorCode = "1001"; _rtn.wMessage = "Card Number Not Provided";
            } else {
                try {
                    using (WebApiDataContext _dc = new WebApiDataContext(connectionString)) {
                        List<GetAgentCard_V2Result> _lst = new List<GetAgentCard_V2Result>();
                        SetAgentCardRt _rt = new SetAgentCardRt();
                        _rt.bMainCompNo = 99;
                        _rt.wLst = _lst;
                        List<GetAgentCard_V2Result> _qAgentCard = GetAgentCard_V2(0, "", pOldCardNo, pType, "A");
                        if (_qAgentCard.Count == 0) {
                            _rtn.wResponseCode = "0"; _rtn.wErrorCode = "1002"; _rtn.wMessage = "Card Number Not Found";
                        } else {
                            GetAgentCard_V2Result _agentCard = _qAgentCard.FirstOrDefault();
                            _agentCard.wCardNo = pCardNo;
                            _agentCard.wIsReceive = (pReceived ?? "").FirstOrDefault();
                            _agentCard.wUpdDt = DateTime.UtcNow.AddHours(8);
                            _rt.bActionType = 'U';
                            _lst.Add(_agentCard);
                            int? _errCode = 0;
                            string _errMsg = "";
                            UpdateMAgentCardNoUpdateUO(_rt, ref _errCode, ref _errMsg);
                            _rtn.wResponseCode = "1";
                            _rtn.wTxID = "1";
                        }
                    }
                } catch (Exception e) {
                    _rtn.wResponseCode = "0";
                    _rtn.wErrorCode = "1000";
                    _rtn.wMessage = "Unhandled Error: " + e.Message;
                }
            }
            return _rtn;
        }

        public ApiUOResult Process_UpdateCardInfo(string pCardNo, string pPriCardNo, string pCardType, string pFirstName, string pLastName,
            string pEFirstName, string pELastName, string pBirthday, string pIdNo, string pTelCountryCode, string pTelNum) {
            ApiUOResult _rtn = new ApiUOResult() { wResponseCode = "0" };
            DateTime _birthday = new DateTime(1990, 1, 1);
            if (string.IsNullOrEmpty(pCardNo)) {
                _rtn.wErrorCode = "1001"; _rtn.wMessage = "Card Number Not Provided";
            }
            try {

                using (WebApiDataContext _dc = new WebApiDataContext(connectionString)) {
                    List<GetAgentCard_V2Result> _qAgentCard = GetAgentCard_V2(0, "", pCardNo, pCardType, "A");
                    List<GetAgentCard_V2Result> _qAgentPriCard = GetAgentCard_V2(0, "", pPriCardNo, "3", "A");


                    if (!string.IsNullOrEmpty(pBirthday) && !DateTime.TryParse(pBirthday, out _birthday)) {
                        _rtn.wErrorCode = "1004"; _rtn.wMessage = "Birthday is not a date value";
                    } else if (_qAgentCard == null || _qAgentCard.Count == 0) {
                        _rtn.wErrorCode = "1002"; _rtn.wMessage = "Card Number Not Found";
                    } else if (pCardType == "6" && (_qAgentPriCard == null || _qAgentPriCard.Count == 0)) {
                        _rtn.wErrorCode = "1003"; _rtn.wMessage = "Main Card Number Not Found";
                    } else {
                        GetAgentCard_V2Result _agentCard = _qAgentCard.FirstOrDefault();
                        GetAgentCard_V2Result _mainCard = _qAgentPriCard.FirstOrDefault();
                        _agentCard.wCardNo = pCardNo;
                        if (pCardType == "6" && _mainCard != null) _agentCard.wMainCardCodeIn = _mainCard.wCardCodeIn;
                        _agentCard.wCName_First = pFirstName;
                        _agentCard.wCName_Last = pLastName;
                        _agentCard.wEName_First = pEFirstName;
                        _agentCard.wEName_Last = pELastName;
                        _agentCard.wBirthDay = _birthday;
                        _agentCard.wIdNo = pIdNo;
                        _agentCard.wTelCountryCode = pTelCountryCode;
                        _agentCard.wTelNo = pTelNum;

                        //mCompany _mainComp = ObjectContext.mCompany.Where(q => q.wMain == 1).FirstOrDefault();
                        // For UO 
                        List<GetAgentCard_V2Result> _lst = new List<GetAgentCard_V2Result>();
                        SetAgentCardRt _rt = new SetAgentCardRt();
                        _rt.bMainCompNo = 99;
                        _rt.wLst = _lst;
                        _rt.bActionType = 'U';
                        _lst.Add(_agentCard);
                        int? _errCode = 0;
                        string _errMsg = "";
                        UpdateMAgentCardNoUpdateUO(_rt, ref _errCode, ref _errMsg);

                        _rtn.wResponseCode = "1";
                        _rtn.wTxID = "1";
                    }
                }
            } catch (Exception e) {
                _rtn.wResponseCode = "0";
                _rtn.wErrorCode = "1000";
                _rtn.wMessage = "Unhandled Error: " + e.Message;
            }

            return _rtn;
        }

        public ApiUOResult Process_PrepaidContactUpdate(string pCardNo, string pAreaCode, string pMobilePhone) {
            ApiUOResult _rtn = new ApiUOResult();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString)) {
                    List<GetAgentCard_V2Result> _qAgentCard = GetAgentCard_V2(0, "", pCardNo, "", "A");
                    if (_qAgentCard == null || _qAgentCard.Count == 0) {
                        _rtn.wResponseCode = "0"; _rtn.wErrorCode = "1002"; _rtn.wMessage = "Card Number Not Found";
                    } else {
                        GetAgentCard_V2Result _agentCard = _qAgentCard.FirstOrDefault();
                        _agentCard.wTelCountryCode = pAreaCode;
                        _agentCard.wTelNo = pMobilePhone;
                        SetAgentCardRt _rt = new SetAgentCardRt();
                        List<GetAgentCard_V2Result> _lst = new List<GetAgentCard_V2Result>();
                        _rt.bMainCompNo = 99;
                        _rt.wLst = _lst;
                        _rt.bActionType = 'U';
                        _lst.Add(_agentCard);
                        int? _errCode = 0;
                        string _errMsg = "";
                        UpdateMAgentCardNoUpdateUO(_rt, ref _errCode, ref _errMsg);
                        _rtn.wResponseCode = "1";
                        _rtn.wTxID = "1";
                    }
                }
            } catch (Exception e) {
                _rtn.wResponseCode = "0";
                _rtn.wErrorCode = "1000";
                _rtn.wMessage = "Unhandled Error: " + e.Message;
            }

            return _rtn;
        }

        public ApiUOResult Process_KeyCodeCheck(string pCardNo) {
            ApiUOResult _rtn = new ApiUOResult();
            if (string.IsNullOrEmpty(pCardNo)) {
                _rtn.wResponseCode = "0"; _rtn.wErrorCode = "1001"; _rtn.wMessage = "Card Number Not Provided";
            }
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    if (!GetAgentCard_V2(0, "", pCardNo, "", "A").Any()) {
                        _rtn.wResponseCode = "0"; _rtn.wErrorCode = "1002"; _rtn.wMessage = "Card Number Not Found";
                    } else {
                        decimal? _wStoreChip = 0;
                        decimal? _wStoreCashChip = 0;
                        _dc.GetStoreChipByCard(pCardNo, ref _wStoreChip, ref _wStoreCashChip);
                        _rtn.wStoreChip = _wStoreChip;
                        _rtn.wStoreCashChip = _wStoreCashChip;
                        _rtn.wResponseCode = "1";

                    }
                }
            } catch (Exception e) {
                _rtn.wResponseCode = "0";
                _rtn.wErrorCode = "1000";
                _rtn.wMessage = "Unhandled Error: " + e.Message;
            }

            return _rtn;
        }

        public List<GetAgentByCodeInResult> GetAgentByCodeIn(string pAgentCodeIn) {
            List<GetAgentByCodeInResult> _rtn = new List<GetAgentByCodeInResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtn = _dc.GetAgentByCodeIn(pAgentCodeIn).ToList();
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetAgentByCodeIn", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public List<GetSettleTranByAgentCodeInYearMthResult> GetSettleTranByAgentCodeInYearMth(string pAgentCodeIn, string pYearMth) {
            List<GetSettleTranByAgentCodeInYearMthResult> _rtn = new List<GetSettleTranByAgentCodeInYearMthResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtn = _dc.GetSettleTranByAgentCodeInYearMth(pAgentCodeIn, pYearMth).ToList();
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetSettleTranByAgentCodeInYearMth", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        private List<GetAgentCard_V2Result> GetAgentCard_V2(long? RowId = 0, string pAgentCodeIn = "", string pCardNo = "", string pType = "", string pStatus = "") {
            List<GetAgentCard_V2Result> _rtn = new List<GetAgentCard_V2Result>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtn = _dc.GetAgentCard_V2(RowId, pAgentCodeIn, pCardNo, pType, pStatus).ToList();
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetAgentCard_V2", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public void GetCustomerLoginSeqNo(string pAgentCodeIn, long? _rtn) {

            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString)) {
                    _dc.spaGetCustomerLoginSeqNo(pAgentCodeIn, ref _rtn);
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetCustomerLoginSeqNo", _ex);
                throw new Exception(_ex.Message);
            }

        }

        public long SetExpTran(SetExpTranRt pRt, ref int? pErrCode, ref string pMsg) {
            long? _rtnRowId = -1;
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetExpTranByRowId_ForCRMResult>(pRt.pData).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _dc.SetExpTran(pXML, pRt.bActionType, pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg);
                }
                //pMsg = string.IsNullOrEmpty(pMsg) ? "OK" : pMsg;
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnRowId ?? -1;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetExpTran", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<spqGetRolling3MthByLoctionGrpResult> GetRolling3MthByLoctionGrp(GetRolling3MthByLoctionGrpRt pRt, ref string pMsg) {
            var _rtnList = new List<spqGetRolling3MthByLoctionGrpResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    //_dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.spqGetRolling3MthByLoctionGrp(pRt.pAgentCodeIn, pRt.pYearMth).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetRolling3MthByLoctionGrp", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public Int64 spaGetRowID(int pCompNo, string pTableName, int pNoOfRecord, ref long rtn) {
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString)) {
                    long? _rtn = 0;
                    _dc.spaGetRowID(pCompNo, pTableName, pNoOfRecord, ref _rtn);
                    rtn = _rtn ?? 0;
                    return rtn;
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetRowID", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public decimal GetCurrRate(string pCurrCode, string pToCurrCode = "HKD", bool pIsWarning = true) {

            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    decimal? _rtn = 0;
                    _dc.GetCurrRate(pCurrCode, pToCurrCode, pIsWarning, ref _rtn);
                    _rtn = _rtn ?? 0;
                    if (_rtn == -1) {
                        throw new Exception("Lang.msgInfoNotCurrCode");
                    }
                    return (decimal)_rtn;
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetRowID", _ex);
                throw new Exception(_ex.Message);
            }
        }



        public List<GetAgentChipsByCageWithCompNoResult> GetAgentChipsByCageWithCompNo(GetAgentChipsByCageWithCompNoRt pRt, ref string pMsg) {
            List<GetAgentChipsByCageWithCompNoResult> _rtnList = new List<GetAgentChipsByCageWithCompNoResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtnList = _dc.GetAgentChipsByCageWithCompNo(pRt.pAgentCodeIn, pRt.pCompNo, pRt.pCurrCode).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetAgentChipsByCageWithCompNo", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetCapitalTran_WebApiResult> GetCapitalTran_WebApi(GetCapitalTran_WebApiRt pRt, ref string pMsg) {
            List<GetCapitalTran_WebApiResult> _rtnList = new List<GetCapitalTran_WebApiResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtnList = _dc.GetCapitalTran_WebApi(pRt.pAgentCodeIn, pRt.pType, pRt.pStatus, pRt.pTranType, pRt.pRefNo, pRt.pCurrCode, pRt.pCompLocationGrp).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetCapitalTran_WebApi", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetCapitalTran_Base_ByRowIDResult> GetCapitalTran_Base_ByRowID(RollsMary.Data.RequestModels.GetByRowIdRt pRt, ref string pMsg) {
            List<GetCapitalTran_Base_ByRowIDResult> _rtnList = null;
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetCapitalTran_Base_ByRowID(pRt.RowID).ToList();

                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetCapitalTran_Base_ByRowID", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetAgent_CompStoreCardResult> GetAgent_CompStoreCard(GetAgent_CompStoreCardRt pRt, ref string pMsg) {
            List<GetAgent_CompStoreCardResult> _rtnList = new List<GetAgent_CompStoreCardResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtnList = _dc.GetAgent_CompStoreCard(pRt.pCompNo).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetAgent_CompStoreCard", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;

        }

        public List<GetAgentByAgentCode_ForApiResult> GetAgentByAgentCode_ForApi(string pAgentCode) {
            List<GetAgentByAgentCode_ForApiResult> _rtn = new List<GetAgentByAgentCode_ForApiResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtn = _dc.GetAgentByAgentCode_ForApi(pAgentCode).ToList();
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetAgentByAgentCode_ForApi", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public List<GetMUser_WebApiResult> GetMUser(GetMUser_WebApiRt pRt, ref string pMsg) {
            List<GetMUser_WebApiResult> _rtnList = null;
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetMUser_WebApi(pRt.pStatus, pRt.pRoleCd, pRt.pLineGrp).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetMUser", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetMUser_WebApiResult> GetMUserByUsrId(GetMUser_WebApiRt pRt, ref string pMsg) {
            List<GetMUser_WebApiResult> _rtnList = null;
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetMUser_WebApi(pRt.pStatus, pRt.pRoleCd, pRt.pLineGrp).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetMUserByUsrId", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public string WS_CRM_IsExpenseExist(string _referID) {
            try {
                SCCRMAPISoapClient _wsCRM = new RollsMary.Data.WS_CRM.SCCRMAPISoapClient();
                return _wsCRM.IsExpenseExist("<expense><id>" + _referID + "</id></expense>");
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetAgentByAgentCode_ForApi", _ex);
                throw new Exception(_ex.Message);
            }
        }




        #region Telebet
        public GetAgent_ByKeyResult GetAgent_ByKey(GetAgent_ByKeyRt pRt, ref string pMsg) {
            GetAgent_ByKeyResult _rtn = null;
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetAgent_ByKey(pRt.pAgentCodeIn).FirstOrDefault();

                    pMsg = "Success";
                    return _rtn;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetAgent_ByKey", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public string Process_TelebetMovement(string pAction, string pLogType, string pRollType, string pOperateType, string pTelbCustId, long pSessionID, long pRollTranID, decimal pRolling, int? pCompNo, string pCageCodeIn, string pCreditType, string pTelSMS, string pCurrCode, string pRtnStatus, string pRtnResponse, ref string pRtnTelSMS) {
            string _rtnCode = "";
            string _errMessage = "";
            long? _rtnRequestRid = 0;
            long? _rtnSessionID = 0;

            int? _errCode = 0;
            bool _chkExtNo = false;
            long? _rtnRowID = 0;
            int _extNo = 0;
            XElement pXML = null;
            string _pXMLStr = "";
            string _isLive = "";
            string _testTelbExtNo = "";
            string _postData = "";
            List<GetCustomerTelebetLogResult> _lst = new List<GetCustomerTelebetLogResult>();

            _isLive = Utils.GetConfigValue("IsLive");
            _testTelbExtNo = Utils.GetConfigValue("TestTelbExtNo");

            using (WebApiDataContext _dc = new WebApiDataContext(connectionString)) {
                var _results = _dc.ActionTelebetMovement(pAction[0], pLogType, pOperateType, pTelbCustId, pSessionID, pRollTranID, pRolling, pCompNo, pCageCodeIn, pCreditType, null, pTelSMS, pCurrCode, null, pRtnResponse, 1000000001, null, "Y", ref _rtnCode, ref _errMessage, ref _rtnRequestRid, ref _rtnSessionID);
                var _cageLog = _dc.GetCustomerTelebetLog(null, pTelbCustId, "CAGE", pRollTranID, null, null, null).OrderByDescending(o => o.wCurDateTime).FirstOrDefault();
                long _custRid = _dc.GetCustomerByTelbCustId(pTelbCustId).FirstOrDefault().RowID;
                var _custLog = _dc.GetCustomerTelebetLog(null, null, null, null, pSessionID, "CUSTLOG", null).FirstOrDefault();

                switch (pLogType) {
                    case "PLAYEXIT":
                        //SEND sms
                        //AddSMSRequestToApiLog("Exit", _custRid);

                        if (_isLive == "Y" || _testTelbExtNo == "Y") {
                            // 離場CLEAR ExtNo
                            Int32.TryParse(_custLog.wExtNo, out _extNo);
                            _chkExtNo = CallTelebetExtNo(_extNo, "00000000", _cageLog.RowID, _cageLog.wCompNo ?? 0, _cageLog.wCageCodeIn ?? "");
                            //_cageLog.wExtNo = _custLog.wExtNo = null;
                        }

                        if (!_chkExtNo) {
                            _rtnCode = "7042";
                        }
                        //_pXMLStr = Transform.ToXML<GetCustomerTelebetLogResult>(new List<GetCustomerTelebetLogResult>() { _cageLog, _custLog }).InnerXml;
                        //pXML = XElement.Parse(_pXMLStr);

                        //_dc.SetCustomerTelebetLog(pXML, 'U', pCompNo, "", ref _errCode, ref _errMessage);
                        _postData = "pAction=" + pAction + "&pLogType=" + pLogType + "&pOperateType=" + pOperateType + "&pCustId=" + pTelbCustId + "&pSessionId=" + pSessionID + "&pRollTranId=" + pRollTranID
                                    + "&pRolling=" + pRolling + "&pCompNo=" + pCompNo + "&pCreditType=" + pCreditType + "&pCustomerRid=&pTelSMS=" + pTelSMS + "&pCurrCode=" + pCurrCode + "&pRtnStatus=" + pRtnStatus
                                    + "&pIsLive=" + _isLive + "&pTestTelbExtNo=" + _testTelbExtNo + "&pExtNo=" + _extNo;

                        WriteApiLog(99, "Telebet_API_PlayExit", pLogType, _postData, "O", "RollsMary", pRtnResponse, 0, "C");
                        pRtnTelSMS = "";

                        break;
                    case "BUYCHIP":
                        if (_rtnCode == "0001") {
                            _lst = _dc.GetCustomerTelebetLog(null, null, null, null, pSessionID, null, null).ToList();
                            string[] _types = { "BUYCHIP", "BUYCHIPONCE" };
                            _lst = _lst.Where(w => w.wRequestStatus != 'F' && _types.Contains(w.wType)).ToList();
                            int _requestCount = _lst.Count();
                            int _retryCount = 0;
                            while (!_chkExtNo && _retryCount < 30) {
                                _retryCount += 1;
                                if (_requestCount == 1) {
                                    // New request
                                    if (_isLive == "Y" || _testTelbExtNo == "Y") {
                                        _extNo = GetTelebetExtNo(pCompNo ?? 0, pCageCodeIn);
                                    } else {
                                        Random _r = new Random();
                                        _extNo = _r.Next(5000, 6000);
                                    }
                                    _cageLog.wExtNo = _custLog.wExtNo = _extNo.ToString();
                                    pRtnTelSMS = (string.IsNullOrEmpty(pTelSMS)) ? _lst.FirstOrDefault().wTelSMS : pTelSMS;

                                } else if (_requestCount > 1) {
                                    // Add capital request
                                    _cageLog.wExtNo = _lst.OrderBy(o => o.wCurDateTime).FirstOrDefault().wExtNo ?? "0";
                                }
                                _pXMLStr = Transform.ToXML<GetCustomerTelebetLogResult>(new List<GetCustomerTelebetLogResult>() { _cageLog, _custLog }).InnerXml;
                                pXML = XElement.Parse(_pXMLStr);
                                _dc.SetCustomerTelebetLog(pXML, 'U', pCompNo ?? 0, "", ref _errCode, ref _errMessage);

                                if ((_isLive == "Y" || _testTelbExtNo == "Y") && _requestCount == 1) {
                                    List<GetCustomerTelebetLogUsingExtNoResult> _logUsingExtNoList = _dc.GetCustomerTelebetLogUsingExtNo(pCompNo).Where(w => w.wExtNo == _extNo.ToString()).ToList();

                                    if (_logUsingExtNoList.Count == 1) {
                                        _chkExtNo = CallTelebetExtNo(_extNo, pTelSMS, _cageLog.RowID, _cageLog.wCompNo ?? 0, _cageLog.wCageCodeIn);

                                    }
                                } else {
                                    _chkExtNo = true;
                                }
                            }

                            if (!_chkExtNo) {
                                _rtnCode = "7042";
                            }

                            // Update bplay
                            var _log = _dc.GetCustomerTelebetLog(null, pTelbCustId, "CAGE", null, pSessionID, "BUYCHIP", "I").OrderByDescending(o => o.wCurDateTime).FirstOrDefault();

                            if (_log != null) {
                                string _bPlaySessionId = _log.wSessionID + "_" + _log.RowID;
                                string _logSessionId = (_log.wSessionID ?? -1).ToString() + "_";
                                var _bplay = _dc.GetBPlayTranByTelbSessionID(_logSessionId).FirstOrDefault();
                                if (_bplay != null) {
                                    _bplay.wTelbSessionID = _bPlaySessionId;

                                    _pXMLStr = Transform.ToXML<GetBPlayTranByTelbSessionIDResult>(new List<GetBPlayTranByTelbSessionIDResult>() { _bplay }).InnerXml;
                                    pXML = XElement.Parse(_pXMLStr);

                                    _dc.SetBPlayTran(pXML, 'U', pCompNo, "", 'N', ref _rtnRowID, ref _errCode, ref _errMessage);
                                }
                            }
                            _postData = "pAction=" + pAction + "&pLogType=" + pLogType + "&pOperateType=" + pOperateType + "&pCustId=" + pTelbCustId + "&pSessionId=" + pSessionID + "&pRollTranId=" + pRollTranID
                                   + "&pRolling=" + pRolling + "&pCompNo=" + pCompNo + "&pCreditType=" + pCreditType + "&pCustomerRid=&pTelSMS=" + pTelSMS + "&pCurrCode=" + pCurrCode + "&pRtnStatus=" + pRtnStatus
                                   + "&pIsLive=" + _isLive + "&pTestTelbExtNo=" + _testTelbExtNo + "&pExtNo=" + _extNo;

                            WriteApiLog(99, "Telebet_API_BuyChip", pLogType, _postData, "O", "RollsMary", pRtnResponse, 0, "C");
                        }
                        break;
                }
            }
            return _rtnCode;
        }

        public int GetTelebetExtNo(int pCompNo, string pCageCodeIn) {
            int _rnd = 0;
            try {
                List<GetTelebetCompSet_WebApiResult> _telebetCompSetList = new List<GetTelebetCompSet_WebApiResult>();
                //List<GetSysTableResult> _extNoLst = new List<GetSysTableResult>();
                int _min = 0;
                int _max = 0;
                string _minMaxStr = "";
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _telebetCompSetList = _dc.GetTelebetCompSet_WebApi(pCompNo, pCageCodeIn, "").ToList();
                    if (_telebetCompSetList.Any()) {
                        _minMaxStr = _telebetCompSetList.Select(s => s.wExtNo).FirstOrDefault() ?? "";
                        //_extNoLst = _dc.GetSysTable().Where(q => q.wItemCode.StartsWith("Telebet_ExtNoByCompNo")).ToList();
                        //string _minMaxStr = _extNoLst.Where(q => q.wValue.Substring(0, 2) == pCompNo.ToString()).FirstOrDefault().wValue;

                        string[] split = _minMaxStr.Split(new Char[] { ',' });
                        _min = Convert.ToInt32(split[0]);
                        _max = Convert.ToInt32(split[1]);
                        if (_min == 0 && _max == 0) {
                            _rnd = 0;
                        } else {
                            List<GetCustomerTelebetLogUsingExtNoResult> _logUsingExtNoList = _dc.GetCustomerTelebetLogUsingExtNo(pCompNo).ToList();

                            var range = Enumerable.Range(_min, _max).Where(i => !_logUsingExtNoList.Select(s => s.wExtNo).Contains(i.ToString()));
                            var rand = new System.Random();
                            int index = rand.Next(0, (_max - _min) - _logUsingExtNoList.Count);
                            _rnd = range.ElementAt(index);
                        }
                    }
                }
                return _rnd;
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetTelebetExtNo", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public GetCustomerTelebetLogResult GetCustomerTelebetLog(long pSessionID) {
            DateTime _curDateTime = DateTime.UtcNow.AddHours(8);
            GetCustomerTelebetLogResult _logData = new GetCustomerTelebetLogResult();
            using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                _logData = _dc.GetCustomerTelebetLog(null, null, null, null, pSessionID, "CUSTLOG", null).FirstOrDefault();
            }

            return _logData;
        }

        public bool CallTelebetExtNo(int pExtNo, string pTelSMS, long pRequestRid, int pCompNo, string pCageCodeIn) {
            /*
                CallTelebetExtNo(1234, "+85312345678");
                CallTelebetExtNo(1234, "+8612345678");
                CallTelebetExtNo(1234, "+852-12345678");
            */
            bool _rtn = false;
            string _allowNewTelbPhoneMapping = "N";
            string _syncURL = "";

            XElement _dataXML = new XElement("X", "X");
            Dictionary<string, string> _dict = new Dictionary<string, string>();
            using (WebApiDataContext _dc = new WebApiDataContext(connectionString)) {
                _allowNewTelbPhoneMapping = _dc.GetSysTable_WebApi("ALLOW_NEW_TELB_EXTNO", pCompNo).Select(s => s.wValue).FirstOrDefault() ?? "";

                if (_allowNewTelbPhoneMapping == "Y") {
                    //_syncURL = _dc.GetSysTable_WebApi("New_Telebet_ExtNo_URL", pCompNo).Select(s => s.wValue).FirstOrDefault() ?? "";
                    _syncURL = _dc.GetTelebetCompSet_WebApi(pCompNo, pCageCodeIn, "").Select(s => s.wExtNoMappingURL).FirstOrDefault() ?? "";
                } else {
                    _syncURL = StaticSysInfo.mSysTable.Where(q => q.wType == "SYS" && q.wItemCode == "Telebet_ExtNo_URL").First().wValue ?? string.Empty;
                }
            }
            string _res = string.Empty;
            string _prefixCode = string.Empty;

            /*
                pfx = 08539 (如果澳門電話，代表電話會經澳門Call Manager 打出)
                pfx = 00639 (如果澳門以外地區電話，代表電話會經馬尼拉Call Manager 打出)

                [dnis] Rollex pass 電話號碼時，要幫忙轉轉format

                (澳門電話remove +853-)
                dnis = +853-62660111 => 62660111                

                (其他地區電話 replace “+” + <country code> to “00” + <country code>)
                dnis = +852-66663333 => 0085266663333
                dnis = +86-1301234567 => 00861301234567
                dnis = +63-62660111 => 62660111 **** remove +63
            */

            try {
                // Set tel format, replace +85391234567 to +853-91234567
                List<int?> _dialCodeLst = StaticSysInfo.mCountry.Select(q => q.wDialCode).ToList<int?>();
                Regex _regex = new Regex(@"\+(" + string.Join("|", _dialCodeLst.ToArray()) + ")");
                string _dialCode = "";
                foreach (Match match in _regex.Matches(pTelSMS)) {
                    _dialCode = match.Value;
                    pTelSMS = pTelSMS.Replace(match.Value, match.Value + "-");
                    pTelSMS = pTelSMS.Replace("--", "-");
                }
                pTelSMS = pTelSMS.Replace(" ", "");
                pTelSMS = pTelSMS.Replace(_dialCode + "-", "");
                _dialCode = _dialCode.Replace("+", "");
                _prefixCode = "900" + _dialCode;
                /*                
                if (pTelSMS.IndexOf("+852-") != -1) {   // Found, is HK
                    _prefixCode = "08529";
                    pTelSMS = pTelSMS.Replace("+852-", "");
                } else if (pTelSMS.IndexOf("+853-") != -1) {   // Found, is Macau
                    _prefixCode = "08539";
                    pTelSMS = pTelSMS.Replace("+853-", "");
                } else {
                    _prefixCode = "00639";
                    if (pTelSMS.IndexOf("+63-") != -1) {   // Found, is Philip
                        pTelSMS = pTelSMS.Replace("+63-", "");
                    } else {
                        pTelSMS = pTelSMS.Replace("+", "00");
                        pTelSMS = pTelSMS.Replace("-", "");
                    }
                }
                */
                _dict.Add("tp", pExtNo.ToString() ?? "");
                _dict.Add("dnis", pTelSMS.ToString() ?? "");
                _dict.Add("pfx", _prefixCode.ToString() ?? "");
                // retry 3 time
                int _count = 3;
                for (int i = 0; i < _count; i++) {
                    if (_allowNewTelbPhoneMapping == "Y") {
                        _res = Utils.GetResponse(_syncURL, Utils.CreateFormattedPostRequest(_dict), 60000);
                    } else {
                        _res = Utils.PostDataToRESTSimple2(_syncURL, Utils.CreateFormattedPostRequest(_dict));
                    }
                    if (!_res.Contains("timed out")) {
                        break;
                    }
                }

                if (_allowNewTelbPhoneMapping == "Y") {
                    PhoneMappingDataModel _data = new PhoneMappingDataModel();
                    _data = JsonConvert.DeserializeObject<PhoneMappingDataModel>(_res);
                    _rtn = _data.status.Equals("OK");
                } else {
                    _rtn = _res.StartsWith("1");
                }
            } catch (Exception ex) {
                Add_ErrorLog(0, 0, "TelebetExtNo", "pExtNo: " + pExtNo + ", " + "pTelSMS: " + pTelSMS + ", " +
                                "prefix: " + _prefixCode + ", error: " + (ex.InnerException.Message ?? "") + ", StackTrace:" + (ex.StackTrace ?? ""));
                _rtn = false;
            }
            WriteApiLog(99, "TelebetExtNo", _syncURL, Utils.CreateFormattedPostRequest(_dict), "O", "Suncity", _res, pRequestRid, "C");

            return _rtn;
        }

        public List<GetTelbCustSummaryResult> GetTelbCustSummary(GetTelbCustSummaryRt pRt, ref string pMsg) {
            List<GetTelbCustSummaryResult> _rtnList = null;
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetTelbCustSummary(pRt.pAgentCodeIn, pRt.pCustId, pRt.pUpLvlCustomerRid, pRt.pStatus, pRt.pLastUpdateFm, pRt.pLastUpdateTo, pRt.pPlatform, pRt.bPageNum, pRt.bPageSize).ToList();

                    pMsg = "Success";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetTelbCustSummary", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetTelebCustListResult> GetTelebCustList(GetTelebCustListRt pRt, ref string pMsg) {
            List<GetTelebCustListResult> _rtnList = null;
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetTelebCustList(pRt.pAgentCodeIn, pRt.pCustId, pRt.pCustCName, pRt.pStatus, pRt.pLastUpdateFm, pRt.pLastUpdateTo, pRt.bPageNum, pRt.bPageSize).ToList();

                    pMsg = "Success";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetTelebCustList", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetTelebCustListByCustIDResult> GetTelebCustListByCustID(GetTelebCustListRt pRt, ref string pMsg) {
            List<GetTelebCustListByCustIDResult> _rtnList = null;
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetTelebCustListByCustID(pRt.pAgentCodeIn, pRt.pCustId, pRt.pCustCName, pRt.pStatus, pRt.pLastUpdateFm, pRt.pLastUpdateTo, pRt.pPlatform, pRt.bPageNum, pRt.bPageSize).ToList();

                    pMsg = "Success";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetTelebCustListByCustID", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetTelebetFundTranResult> GetTelebetFundTran(GetTelebetFundTranRt pRt, ref string pMsg) {
            List<GetTelebetFundTranResult> _rtnList = null;
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetTelebetFundTran(pRt.pAgentCodeIn, pRt.pUpLvlCustomerRid, pRt.pTelbCustomerID, pRt.pFundType, pRt.pFundActionType, pRt.pFromDate, pRt.pToDate, pRt.pPlatform, pRt.bPageNum, pRt.bPageSize).ToList();

                    pMsg = "Success";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetTelebetFundTran", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetTelebetCustBalResult> GetTelebetCustBal(GetTelebetCustBalRt pRt, ref string pMsg) {
            List<GetTelebetCustBalResult> _rtnList = null;
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetTelebetCustBal(pRt.pAgentCodeIn, pRt.pCustomerRid, pRt.pType, pRt.pPlatform).ToList();

                    pMsg = "Success";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetTelebetCustBal", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetTelbCustWinLossTranResult> GetTelbCustWinLossTran(GetTelbCustWinLossTranRt pRt, ref string pMsg) {
            List<GetTelbCustWinLossTranResult> _rtnList = null;
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetTelbCustWinLossTran(pRt.pAgentCodeIn, pRt.pUpLvlCustomerRid, pRt.pTelbCustomerID, pRt.pFundType, pRt.pFundActionType, pRt.pFromDate, pRt.pToDate, pRt.pPlatform, pRt.bPageNum, pRt.bPageSize).ToList();

                    pMsg = "Success";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetTelebetCustBal", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCustomerWalletInfo_WebApiResult> GetCustomerWalletInfo_WebApi(GetCustomerWalletInfo_WebApiRt pRt, ref string pMsg) {
            List<GetCustomerWalletInfo_WebApiResult> _rtnList = null;
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetCustomerWalletInfo_WebApi(pRt.pAgentCodeIn, pRt.pCustomerRid, pRt.pCurrCode, pRt.pType).ToList();

                    pMsg = "Success";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetCustomerWalletInfo_WebApi", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetTelebetReserveRollingLstResult> GetTelebetReserveRollingLst(string pCustomerID, string pAgentCodeIn, string pPlatform, int pPageNumber, int pPageSize, ref string pMsg) {
            List<GetTelebetReserveRollingLstResult> _rtnList = null;
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtnList = _dc.GetTelebetReserveRollingLst(pCustomerID, pAgentCodeIn, pPlatform, pPageNumber, pPageSize).ToList();

                    pMsg = "Success";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetTelebetReserveRollingLst", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetTelebetReserveRollingLstByIdResult> GetTelebetReserveRollingLstById(string pCustomerID, string pPlatform, ref string pMsg) {
            List<GetTelebetReserveRollingLstByIdResult> _rtnList = null;
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtnList = _dc.GetTelebetReserveRollingLstById(pCustomerID, pPlatform).ToList();

                    pMsg = "Success";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetTelebetReserveRollingLstById", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetTelebetCompResult> GetTelebetComp(ref string pMsg) {
            List<GetTelebetCompResult> _rtnList = null;
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtnList = _dc.GetTelebetComp().ToList();

                    pMsg = "Success";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetTelebetComp", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetTelebetCompSet_WebApiResult> GetTelebetCompSet_WebApi(int pCompNo, string pCageCodeIn, string pZoneCD, ref string pMsg) {
            List<GetTelebetCompSet_WebApiResult> _rtnList = null;
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtnList = _dc.GetTelebetCompSet_WebApi(pCompNo, pCageCodeIn, pZoneCD).ToList();

                    pMsg = "Success";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetTelebetCompSet_WebApi", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetTelebetCustAvailCreditResult> GetTelebetCustAvailCredit(GetTelebetCustAvailCreditRt pRt, ref string pMsg) {
            List<GetTelebetCustAvailCreditResult> _rtnList = null;
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetTelebetCustAvailCredit(pRt.pCustomerRid).ToList();

                    pMsg = "Success";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetTelebetCustAvailCredit", _ex);
                throw new Exception(_ex.Message);
            }
        }
        public List<GetAgent_WebApiResult> GetAgent_WebApi(string pAgentCodeIn, string pFilterStr, char? pStatus, int pPageNum, int pPageSize, ref string pMsg) {
            List<GetAgent_WebApiResult> _rtnList = null;
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtnList = _dc.GetAgent_WebApi(pAgentCodeIn, pFilterStr, pStatus, pPageNum, pPageSize).ToList();

                    pMsg = "Success";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetAgent_WebApi", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetUsr_WebApiResult> GetUsr_WebApi(long? pRowID, string pFilterStr, string pStatus, int pPageNum, int pPageSize, ref string pMsg) {
            List<GetUsr_WebApiResult> _rtnList = null;
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtnList = _dc.GetUsr_WebApi(pRowID, pFilterStr, pStatus, pPageNum, pPageSize).ToList();

                    pMsg = "Success";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetUsr_WebApi", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public void GetTelbAgentCreditByAgentCodeIn(string pAgentCodeIn, ref decimal? pAgentCreditAmt) {
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _dc.GetTelbAgentCreditByAgentCodeIn(pAgentCodeIn, ref pAgentCreditAmt);
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetTelbAgentCreditByAgentCodeIn", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetAgentBalResult> GetAgentBal(string pAgentCodeIn, int pCompNo, string pCurrCode) {
            try {
                List<GetAgentBalResult> _rtn = new List<GetAgentBalResult>();
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtn = _dc.GetAgentBal(pAgentCodeIn, pCompNo, pCurrCode).ToList();
                }
                return _rtn;
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetAgentBal", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCountryCodeResult> GetCountryCode(ref string pMsg) {
            List<GetCountryCodeResult> _rtnList = null;
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtnList = _dc.GetCountryCode().ToList();

                    pMsg = "Success";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetCountryCode", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public string CheckTelebetLogReserveRolling(string pActionType, string pTelbCustId, long? pTelebetLogRid, DateTime? pReserveRollingTime) {
            string _rtnCode = "0001";
            DateTime _curDateTime = DateTime.UtcNow.AddHours(8);
            using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                if (pActionType == "A") {
                    List<GetCustomerTelebetLogResult> _reservationData = _dc.GetCustomerTelebetLog(null, pTelbCustId, null, null, null, "RESERVATION", "I").OrderByDescending(o => o.wCurDateTime).ToList();
                    if (_reservationData.Any()) {
                        _rtnCode = "7047";
                    }
                    _reservationData = _dc.GetCustomerTelebetLog(null, pTelbCustId, null, null, null, "BUYCHIP", "I").OrderByDescending(o => o.wCurDateTime).ToList();
                    if (_reservationData.Any()) {
                        _rtnCode = "7043";
                    }
                    _reservationData = _dc.GetCustomerTelebetLog(null, pTelbCustId, null, null, null, "BUYCHIPONCE", "I").OrderByDescending(o => o.wCurDateTime).ToList();
                    if (_reservationData.Any()) {
                        _rtnCode = "7043";
                    }
                } else if (pActionType == "U" || pActionType == "C") {
                    var _reservationData = _dc.GetCustomerTelebetLog(pTelebetLogRid, null, null, null, null, null, null).OrderByDescending(o => o.wCurDateTime).FirstOrDefault();
                    if (_reservationData != null) {
                        if (_reservationData.wRequestStatus == 'F') {
                            _rtnCode = "7046";
                        }
                    } else {
                        _rtnCode = "1070";
                    }
                }

                if (pActionType != "C") {
                    if (pReserveRollingTime < _curDateTime) {
                        _rtnCode = "1067";
                    } else if (pReserveRollingTime.Value.Date > _curDateTime.AddDays(1).Date) {
                        _rtnCode = "1068";
                    }
                }
            }

            return _rtnCode;
        }

        public List<GetCustomerTelebetLogResult> GetReserveRollingData(string pTelbCustId) {
            DateTime _curDateTime = DateTime.UtcNow.AddHours(8);
            List<GetCustomerTelebetLogResult> _reservationData = new List<GetCustomerTelebetLogResult>();
            using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                _reservationData = _dc.GetCustomerTelebetLog(null, pTelbCustId, null, null, null, "RESERVATION", "I").OrderByDescending(o => o.wCurDateTime).ToList();
            }

            return _reservationData;
        }

        public void Process_TelebetReservation(WriteCustTelebetLogRt pRt, ref long? pRtnCode, ref string pMsg) {
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString)) {
                    _dc.WriteCustTelebetLog(pRt.pRowID, pRt.pDate, pRt.pShift, pRt.pCurDateTime,
                                            pRt.pAgentCodeIn, pRt.pCustomerID, pRt.pSessionID, pRt.pRollTranID,
                                            pRt.pType, pRt.pRequestStatus, pRt.pRollingStatus, pRt.pResponse,
                                            pRt.pRolling, pRt.pExtNo, pRt.pCompNo, pRt.pCageCodeIn, pRt.pOperateType,
                                            pRt.pCallBackStatus, pRt.pCreditType, pRt.pCustomerRid, pRt.pTelSMS,
                                            pRt.pCurrCode, pRt.pUpdBy, pRt.pInProgress, pRt.pActivationDt, pRt.pReservationRid,
                                            pRt.pTelbCreditAvaliable, pRt.pTelbCreditType, pRt.pTelbCashType, pRt.pTelbNotifyAgent,
                                            pRt.pTelbBPlayRatio, pRt.pRemark, pRt.pIsAddCapital, pRt.pIsVoiceCall,
                                            ref pRtnCode, ref pMsg);
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("Process_TelebetReservation", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public void Process_TelebetGameOpCustLogin(TelebetGameOpCustLoginRt pRt, ref string pRtnCustID, ref string pRtnCode, ref string pMsg) {
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString)) {
                    _dc.TelebetGameOpCustLogin(pRt.pthirdPartyCompCode, pRt.pthirdPartyUserID, pRt.pthirdPartyUserDesc, pRt.pthirdPartyUserTelSms, ref pRtnCustID, ref pRtnCode, ref pMsg);
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("Process_TelebetGameOpCustLogin", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public void Process_TelebetGameOpFundInOut(TelebetGameOpFundInOutRt pRt, ref string pRtnCustID, ref string pRtnCode, ref string pMsg) {
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString)) {
                    _dc.TelebetGameOpFundInOut(pRt.pSessionID, pRt.pTranNo, pRt.pActionType, pRt.pthirdPartyCompCode, pRt.pthirdPartyUserID, pRt.pCurrCode, pRt.pAmount, ref pRtnCustID, ref pRtnCode, ref pMsg);
                }

            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("Process_TelebetGameOpFundInOut", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public void Process_TelebetPointInOut(TelebetPointInOutRt pRt, ref string pRtnCode, ref string pMsg) {
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString)) {
                    _dc.TelebetPointInOut(pRt.pTranNo, pRt.pActionType, pRt.pAgentCodeIn, pRt.pTelbCustomerID, pRt.pCurrCode, pRt.pAmount, pRt.pUpLvlCustomerRid, ref pRtnCode, ref pMsg);
                }

            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("Process_TelebetPointInOut", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public void Process_TelebetWinLossInOut(TelebetWinLossInOutRt pRt, ref string pRtnCode, ref string pMsg) {
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString)) {
                    _dc.TelebetWinLossInOut(pRt.pSessionID, pRt.pTranNo, pRt.pActionType, pRt.pAgentCodeIn, pRt.pTelbCustomerID, pRt.pCurrCode, pRt.pAmount, ref pRtnCode, ref pMsg);
                }

            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("Process_TelebetWinLossInOut", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public void Process_TelebetLiveWinLossInOut(TelebetLiveWinLossInOutRt pRt, ref string pRtnCode, ref string pMsg) {
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString)) {
                    _dc.TelebetLiveWinLossInOut(pRt.pTranNo, pRt.pActionType, pRt.pAgentCodeIn, pRt.pTelbCustomerID, pRt.pCurrCode, pRt.pAmount, pRt.pRollingAmt, ref pRtnCode, ref pMsg);
                }

            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("Process_TelebetCustWalletInOut", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public void AddSMSRequestToApiLog(string pSMSType, long pCustomerRid) {
            string _smsProviderUrl = StaticSysInfo.mSysTable.Where(q => q.wType == "SYS" && q.wItemCode == "SMS_TELB_PROVIDER_URL").First().wValue ?? string.Empty;
            Dictionary<string, string> _dictInt = new Dictionary<string, string>();

            // Internal SMS
            _dictInt.Add("systemId", "ACSRollex");
            _dictInt.Add("licenseKey", "4f59dbc7-f478-46a7-8090-cecd80532b0a");
            _dictInt.Add("apiName", "SendTelebetSMS");
            _dictInt.Add("smsType", pSMSType);
            _dictInt.Add("customerRid", pCustomerRid.ToString());

            string populatedEndPoint = Utils.CreateFormattedPostRequest(_dictInt);
            WriteApiLog(33, "sms_TelbRequest", _smsProviderUrl, populatedEndPoint.ToString(), "O", "Rollex", String.Empty, pCustomerRid, "O", DateTime.UtcNow.AddHours(8), "");

        }

        public void SetGunnerType_Telebet(SetGunnerType_TelebetRt pRt, ref int? pRtnCode, ref string pMsg) {
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString)) {
                    _dc.Telb_SetGunnerType(pRt.pSessionID, pRt.pRollTranID, pRt.pIsSCGunner, ref pRtnCode, ref pMsg);
                }

            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetGunnerType_Telebet", _ex);
                throw new Exception(_ex.Message);
            }
        }

        /*
        public TelebetFundTranResponseObj Process_TelebetBoFoPayFundIn(string pAgentCodeIn, string pBofoPayTranNo, decimal pBofoPayAmt) {
            TelebetFundTranResponseObj _obj = new TelebetFundTranResponseObj();
            ObjectParameter _rtnCode = new ObjectParameter("pRtnCode", typeof(string));
            ObjectParameter _errMessage = new ObjectParameter("pMessage", typeof(string));

            try {
                ObjectContext.spaBofoPayFundIn(pAgentCodeIn, pBofoPayTranNo, pBofoPayAmt, _rtnCode, _errMessage);
                _obj.resultCode = _rtnCode.Value.ToString();
                _obj.msg = _errMessage.Value.ToString();

            } catch (Exception ex) {
                string _postData = "pAgentCodeIn=" + pAgentCodeIn + "&pBofoPayTranNo=" + pBofoPayTranNo + "&pBofoPayAmt=" + pBofoPayAmt.ToString();
                string _message = (ex.InnerException == null) ? "" : ex.InnerException.Message;
                WriteApiLog(99, "ActionTelebetBoFoPayFundIn", "", _postData, "O", "Rollex", "SPMessage: " + _errMessage + ", ex.InnerException.Message:" + _message + ", StackTrace:" + (ex.StackTrace ?? ""), 0, "C");

                if (ex.InnerException != null) {
                    throw new DomainException(ex.InnerException.Message);
                } else {
                    string _spErrMessage = (_errMessage.Value.ToString() != "") ? _errMessage.Value.ToString() : "SP No Return";
                    throw new DomainException(_spErrMessage);
                }
            }

            return _obj;
        }
        */
        #endregion

        #region ConvertTelNumberToSMSFormat
        public string ConvertTelNumberToSMSFormat(string pTelNumber) {
            string _rtn = "";

            List<int?> _dialCodeLst = StaticSysInfo.mCountry.Select(q => q.wDialCode).ToList<int?>();
            Regex _regex = new Regex(@"\+(" + string.Join("|", _dialCodeLst.ToArray()) + ")");

            foreach (Match match in _regex.Matches(pTelNumber)) {
                pTelNumber = pTelNumber.Replace(match.Value, match.Value + "-");
                _rtn = pTelNumber.Replace("--", "-");
            }

            return _rtn;
        }
        #endregion

        #region 下面的模塊是用回WebApiInfo加上的，去掉其他Info的調用
        public List<GetAgentByCodeResult> GetAgentByCode(GetAgentByCodeRt pRt, ref string pMsg) {
            List<GetAgentByCodeResult> _rtnList = new List<GetAgentByCodeResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetAgentByCode(pRt.pAgentCode, pRt.pLineGrp).ToList();

                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetAgentByCode", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetAgentCredit_ByFilterResult> GetAgentCredit_ByFilter(GetAgentCredit_ByFilterRt pRt, ref string pMsg) {
            List<GetAgentCredit_ByFilterResult> _rtnList = new List<GetAgentCredit_ByFilterResult>();

            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetAgentCredit_ByFilter(pRt.RowID, pRt.pAgentCodeIn, pRt.pDateFrom, pRt.pDateTo, char.Parse(pRt.pStatus ?? " ")).ToList();

                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetAgentCredit_ByFilter", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetAgentSummaryCredit_UpLvlResult> GetAgentSummaryCredit_UpLvl(GetAgentSummary_CreditRt pRt, ref string pMsg) {
            List<GetAgentSummaryCredit_UpLvlResult> _rtn = new List<GetAgentSummaryCredit_UpLvlResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtn = _dc.GetAgentSummaryCredit_UpLvl(pRt.pAgentCodeIn, pRt.pIsUpAgent).ToList();
                }
                pMsg = "OK";
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetAgentSummaryCredit_UpLvl", _ex);
                throw new Exception(_ex.Message);
            }

            return _rtn;
        }
        public List<GetAgentSummaryCredit_UpLvl_DtlResult> GetAgentSummaryCredit_UpLvl_Dtl(GetAgentSummary_CreditRt pRt, ref string pMsg) {
            List<GetAgentSummaryCredit_UpLvl_DtlResult> _rtn = new List<GetAgentSummaryCredit_UpLvl_DtlResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtn = _dc.GetAgentSummaryCredit_UpLvl_Dtl(pRt.pAgentCodeIn, pRt.pIsUpAgent).ToList();
                }
                pMsg = "OK";
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetAgentSummaryCredit_UpLvl_Dtl", _ex);
                throw new Exception(_ex.Message);
            }

            return _rtn;
        }
        public List<GetAgentSummaryCredit_UpLvl_AgentLevelResult> GetAgentSummaryCredit_UpLvl_AgentLevel(GetAgentSummary_CreditRt pRt, ref string pMsg) {
            List<GetAgentSummaryCredit_UpLvl_AgentLevelResult> _rtn = new List<GetAgentSummaryCredit_UpLvl_AgentLevelResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtn = _dc.GetAgentSummaryCredit_UpLvl_AgentLevel(pRt.pAgentCodeIn, pRt.pIsUpAgent).ToList();
                }
                pMsg = "OK";
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetAgentSummaryCredit_UpLvl_AgentLevel", _ex);
                throw new Exception(_ex.Message);
            }

            return _rtn;
        }
        //GetRptCRM30Result
        public List<GetRptCRM30Result> GetCRM30Report(string pAPIName, int? pCompNo, string pAgentCodeIn, DateTime? pFromDate, DateTime? pToDate, string pYearMth, string pYear,
            string pSeason, decimal? pCreditAmt, int pPageNo) {
            try {
                List<GetRptCRM30Result> _return = null;
                using (WebApiDataContext _db = new WebApiDataContext(connectionString_api)) {
                    _return = _db.GetRptCRM30(pAPIName, pCompNo, pAgentCodeIn, pFromDate, pToDate, pYearMth, pYear, pSeason, "", pCreditAmt, pPageNo).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        //GetRptAgentFirstCheckInInfoResult
        public List<GetRptAgentFirstCheckInInfoResult> GetAgentFirstCheckInInfo(decimal pCapitalAmt, string pShareGrp, string pAgentCodeIn, DateTime? pFDate, DateTime? pTDate, string pSearchType) {
            try {
                List<GetRptAgentFirstCheckInInfoResult> _return = null;
                using (WebApiDataContext _db = new WebApiDataContext(connectionString_api)) {
                    _return = _db.GetRptAgentFirstCheckInInfo(pCapitalAmt, pShareGrp, pAgentCodeIn, pFDate, pTDate, pSearchType).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }
        public int WriteApiLog(WriteApiLogRt pRt, ref int? pErrCode, ref string pMsg) {
            int? _rtnRowId = -1;
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    //XElement pXML = null;
                    //string _pXMLStr = Transform.ToXML<GetAgentRemarkHis_ByRowIDResult>(pRt.pAgentRemarkData).InnerXml;
                    //pXML = XElement.Parse(_pXMLStr);
                    _dc.WriteApiLog(pRt.pCompNo, pRt.pApiName, pRt.pQueryStr, pRt.pPostData, pRt.pTranType, pRt.pSrc, pRt.pResponse, pRt.pFailCnt,
                        pRt.pReferRID, pRt.pStatus, pRt.pActionDt, pRt.pType, ref pErrCode, ref pMsg);
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnRowId ?? -1;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("WriteApiLog", _ex);
                throw new Exception(_ex.Message);
            }
        }
        public List<GetMonthlyInterestWorkListResult> GetMonthlyInterestWorkList(GetMonthlyInterestWorkListRt pRt, ref string pMsg) {
            List<GetMonthlyInterestWorkListResult> _rtnList = null;
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetMonthlyInterestWorkList(pRt.pCompNo, pRt.pCageCodeIn, pRt.pLocationGrp, pRt.pDate, pRt.pStatus, pRt.pAction, pRt.pLineGrp, pRt.pAgentCodeIn, pRt.bPageSize, pRt.bPageNum).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetMonthlyInterestWorkList", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public string SetProcessMonthlyInterest(SetProcessMonthlyInterestRt pRt, ref int? pErrCode, ref string pMsg) {
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetMonthlyInterestResult>(pRt.pData).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    //throw new NotImplementedException();
                    _dc.SetProcessMonthlyInterest(
                        pXML,
                        pRt.pCageCodeIn,
                        pRt.pCompNo,
                        pRt.pInputDate,
                        pRt.pInputShift,
                        pRt.pPeriodCodeIn,
                        pRt.pCounter,
                        pRt.pLineGrp,
                        pRt.pIsMonthlySendInterest,
                        pRt.bActionType, pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg);

                    // Sync to other Rolling System
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                //pMsg = string.IsNullOrEmpty(pMsg) ? "OK" : pMsg;

                return pMsg;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetProcessMonthlyInterest", _ex);
                throw new Exception(_ex.Message);
            }
        }

        #endregion

        #region WebAPI.UO
        /*----------------------------------------------------------------------------------
        UO App API
        ----------------------------------------------------------------------------------*/
        // 1.1   Get Agent Summary (戶口概況)
        public List<UO_GetAgentSummaryResult> UO_GetAgentSummary(UO_AgentSummaryRt pRt, ref string pMsg) {
            List<UO_GetAgentSummaryResult> _rtnList = new List<UO_GetAgentSummaryResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString)) {
                    int? ErrCode = 0;
                    //string _yearMth = "";
                    if (string.IsNullOrEmpty(pRt.yearmth)) {
                        GetCompShiftResult _compShift = _dc.GetCompShift(10, "", "", 20, 1).OrderByDescending(q => q.wYear).ThenByDescending(q => q.wMonth).FirstOrDefault();
                        //_yearMth = _compShift.wYear + _compShift.wMonth;
                        pRt.yearmth = _compShift.wYear + _compShift.wMonth;
                    }

                    MthEndInfoGenerate(pRt.yearmth, pRt.agent_codein, 1000001713, ref ErrCode, ref pMsg);
                    if (pMsg == "OK") {
                        using (WebApiDataContext _dc_rpt = new WebApiDataContext(connectionString_rpt)) {
                            pMsg = "";
                            _rtnList = _dc_rpt.UO_GetAgentSummary(pRt.agent_codein, pRt.yearmth).ToList();
                            pMsg = "OK";
                        }
                    }
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("UO_GetAgentSummary", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        //1.2   Get Agent Rolling Detail (戶口概況- 轉碼明細) 
        //1.3   Get Agent Win Loss Detail(戶口概況-上下數明細)
        public List<UO_GetAgentSummaryDetailResult> UO_GetAgentSummaryDetail(UO_AgentSummaryDetailRt pRt, ref string pMsg) {
            List<UO_GetAgentSummaryDetailResult> _rtnList = new List<UO_GetAgentSummaryDetailResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtnList = _dc.UO_GetAgentSummaryDetail(pRt.agent_codein, pRt.currency_code, pRt.show_type, pRt.show_sub, pRt.yearmth).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("UO_GetAgentSummaryDetail", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        // 1.4   Get Agent Card Bal (戶口結餘)
        public List<UO_GetAgentCardBalResult> UO_GetAgentCardBal(UO_AgentCardBalRt pRt, ref string pMsg) {
            List<UO_GetAgentCardBalResult> _rtnList = new List<UO_GetAgentCardBalResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtnList = _dc.UO_GetAgentCardBal(pRt.agent_codein, pRt.yearmth).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("UO_GetAgentCardBal", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }
        // 1.5   Get Agent Saving Detail (戶口存咭明細)
        public List<UO_GetAgentSavingDetailResult> UO_GetAgentSavingDetail(UO_AgentSavingDetailRt pRt, ref string pMsg) {
            List<UO_GetAgentSavingDetailResult> _rtnList = new List<UO_GetAgentSavingDetailResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtnList = _dc.UO_GetAgentSavingDetail(pRt.agent_codein, pRt.currency_code, pRt.yearmth).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("UO_GetAgentSavingDetail", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }
        // 1.6   Get Agent Expense Detail(戶口消費明細)
        public List<UO_GetAgentExpenseDetailResult> UO_GetAgentExpenseDetail(UO_AgentExpenseDetailRt pRt, ref string pMsg) {
            List<UO_GetAgentExpenseDetailResult> _rtnList = new List<UO_GetAgentExpenseDetailResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtnList = _dc.UO_GetAgentExpenseDetail(pRt.agent_codein, pRt.currency_code, pRt.yearmth, pRt.exp_type).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("UO_GetAgentExpenseDetail", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }
        // 1.7   Get Agent Current Month Detail Summary (本月積分明細)
        public List<UO_GetAgentPointDtlByMthResult> UO_GetAgentPointDtlByMth(UO_AgentPointDtlByMthRt pRt, ref string pMsg) {
            List<UO_GetAgentPointDtlByMthResult> _rtnList = new List<UO_GetAgentPointDtlByMthResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString)) {

                    //Call Month end sp to calculate

                    int? ErrCode = 0;
                    //string _yearMth = "";
                    if (string.IsNullOrEmpty(pRt.yearmth)) {
                        GetCompShiftResult _compShift = _dc.GetCompShift(10, "", "", 20, 1).OrderByDescending(q => q.wYear).ThenByDescending(q => q.wMonth).FirstOrDefault();
                        //_yearMth = _compShift.wYear + _compShift.wMonth;
                        pRt.yearmth = _compShift.wYear + _compShift.wMonth;
                    }

                    MthEndInfoGenerate(pRt.yearmth, pRt.agent_codein, 1000001713, ref ErrCode, ref pMsg);
                    if (pMsg == "OK") {
                        using (WebApiDataContext _dc_rpt = new WebApiDataContext(connectionString_rpt)) {
                            pMsg = "";
                            _rtnList = _dc_rpt.UO_GetAgentPointDtlByMth(pRt.agent_codein, pRt.yearmth, pRt.currency_code, pRt.points_type).ToList();
                            pMsg = "OK";
                        }
                    }
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("UO_GetAgentPointDtlByMth", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }
        // 1.8   Get Agent B/F Detail Summary (本積分明細)
        // 1.9  Get Agent B/F Expense Detail Summary 欠前消費明細
        public List<UO_GetAgentBFSummaryResult> UO_GetAgentBFSummary(UO_AgentBFSummaryRt pRt, ref string pMsg) {
            List<UO_GetAgentBFSummaryResult> _rtnList = new List<UO_GetAgentBFSummaryResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtnList = _dc.UO_GetAgentBFSummary(pRt.agent_codein, pRt.item_type, pRt.currency_code, pRt.points_type, pRt.expiry_type, pRt.yearmth, pRt.exp_type).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("UO_GetAgentBFSummary", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        // 1.10   Get Agent Current Month Point Summary (本月積分)
        public List<UO_GetAgentPointResult> UO_GetAgentPoint(UO_AgentPointRt pRt, ref string pMsg) {
            List<UO_GetAgentPointResult> _rtnList = new List<UO_GetAgentPointResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString)) {

                    //Call Month end sp to calculate

                    int? ErrCode = 0;
                    //string _yearMth = "";
                    if (string.IsNullOrEmpty(pRt.yearmth)) {
                        GetCompShiftResult _compShift = _dc.GetCompShift(10, "", "", 20, 1).OrderByDescending(q => q.wYear).ThenByDescending(q => q.wMonth).FirstOrDefault();
                        //_yearMth = _compShift.wYear + _compShift.wMonth;
                        pRt.yearmth = _compShift.wYear + _compShift.wMonth;
                    }

                    MthEndInfoGenerate(pRt.yearmth, pRt.agent_codein, 1000001713, ref ErrCode, ref pMsg);
                    if (pMsg == "OK") {
                        using (WebApiDataContext _dc_rpt = new WebApiDataContext(connectionString_rpt)) {
                            pMsg = "";
                            _rtnList = _dc_rpt.UO_GetAgentPoint(pRt.agent_codein, pRt.yearmth).ToList();
                            pMsg = "OK";
                        }
                    }
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("UO_GetAgentPoint", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }
        // 1.11   Get Freeze IOU Detail 凍結貸款明細
        public List<UO_GetFreezeDepositDtlResult> UO_GetFreezeDepositDtl(UO_GetFreezeDepositDtlRt pRt, ref string pMsg) {
            List<UO_GetFreezeDepositDtlResult> _rtnList = new List<UO_GetFreezeDepositDtlResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtnList = _dc.UO_GetFreezeDepositDtl(pRt.agent_codein, pRt.currency_code ?? "").ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("UO_GetFreezeDepositDtl", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }



        // 2.1   Get Share Dashboard Top10 Rolling (戶口簡報-十大股東組轉碼)
        public List<UO_GetShareRollingRankResult> UO_GetShareRollingRank(UO_ShareRollingRankRt pRt, ref string pMsg) {
            List<UO_GetShareRollingRankResult> _rtnList = new List<UO_GetShareRollingRankResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtnList = _dc.UO_GetShareRollingRank(pRt.agent_codein, pRt.period, pRt.recordNo).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("UO_GetShareRollingRank", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        // 2.2   Get Agent Dashboard Top5 Rolling (戶口簡報-五大下線轉碼)
        public List<UO_GetAgentRollingRankResult> UO_GetAgentRollingRank(UO_AgentRollingRankRt pRt, ref string pMsg) {
            List<UO_GetAgentRollingRankResult> _rtnList = new List<UO_GetAgentRollingRankResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtnList = _dc.UO_GetAgentRollingRank(pRt.agent_codein, pRt.period, pRt.recordNo).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("UO_GetAgentRollingRank", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        // 2.3   Get Agent Dashboard Top5 Active (戶口簡報-五大最活躍戶口)
        public List<UO_GetAgentActiveRankResult> UO_GetAgentActiveRank(UO_AgentActiveRankRt pRt, ref string pMsg) {
            List<UO_GetAgentActiveRankResult> _rtnList = new List<UO_GetAgentActiveRankResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtnList = _dc.UO_GetAgentActiveRank(pRt.agent_codein, pRt.period, pRt.recordNo).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("UO_GetAgentActiveRank", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        // 2.4   Get Agent Dashboard Top5 Win / Loss (戶口簡報-五大下線贏/輸)
        public List<UO_GetAgentWinLossRankResult> UO_GetAgentWinLossRank(UO_AgentWinLossRankRt pRt, ref string pMsg) {
            List<UO_GetAgentWinLossRankResult> _rtnList = new List<UO_GetAgentWinLossRankResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtnList = _dc.UO_GetAgentWinLossRank(pRt.agent_codein, pRt.period, pRt.show_type, pRt.recordNo).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("UO_GetAgentWinLossRank", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        // 2.5   Get Agent Dashboard Top5 Marker (戶口簡報-五大下線貸款)
        public List<UO_GetAgentMarkerRankResult> UO_GetAgentMarkerRank(UO_AgentMarkerRankRt pRt, ref string pMsg) {
            List<UO_GetAgentMarkerRankResult> _rtnList = new List<UO_GetAgentMarkerRankResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtnList = _dc.UO_GetAgentMarkerRank(pRt.agent_codein, pRt.period, pRt.recordNo).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("UO_GetAgentMarkerRank", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        // 3.1   Get Agent In House Summary (戶口動態)
        public List<UO_GetAgentInHouseSummaryResult> UO_GetAgentInHouseSummary(UO_AgentInHouseSummaryRt pRt, ref string pMsg) {
            List<UO_GetAgentInHouseSummaryResult> _rtnList = new List<UO_GetAgentInHouseSummaryResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtnList = _dc.UO_GetAgentInHouseSummary(pRt.agent_codein, pRt.date, pRt.company_no, pRt.cage_codein, 0, 10000).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("UO_GetAgentInHouseSummary", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }
        // 3.1a Get WinLoss Remark Detail
        public List<UO_GetAgentInHouseSummaryRemarkResult> UO_GetAgentInHouseSummaryRemark(long? pRowID, DateTime? pDate, ref string pMsg) {
            List<UO_GetAgentInHouseSummaryRemarkResult> _rtnList = new List<UO_GetAgentInHouseSummaryRemarkResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtnList = _dc.UO_GetAgentInHouseSummaryRemark(pRowID, pDate).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("UO_GetAgentInHouseSummaryRemark", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        // 3.2   Get Agent In House Summary (戶口動態 - ALL)
        public List<UO_GetAgentInHouseSummaryByCageResult> UO_GetAgentInHouseSummaryByCage(UO_AgentInHouseSummaryByCageRt pRt, ref string pMsg) {
            List<UO_GetAgentInHouseSummaryByCageResult> _rtnList = new List<UO_GetAgentInHouseSummaryByCageResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtnList = _dc.UO_GetAgentInHouseSummaryByCage(pRt.agent_codein, "", "").ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("UO_GetAgentInHouseSummaryByCage", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        // 4.1   Get Agent Marker Summary (貸款批額)
        public List<UO_GetAgentMarkerSummaryResult> UO_GetAgentMarkerSummary(UO_AgentMarkerSummaryRt pRt, ref string pMsg) {
            List<UO_GetAgentMarkerSummaryResult> _rtnList = new List<UO_GetAgentMarkerSummaryResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtnList = _dc.UO_GetAgentMarkerSummary(pRt.agent_codein).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("UO_GetAgentMarkerSummary", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        // 4.2   Get Agent Marker Detail by Type (貸款批額-Marker明細)
        public List<UO_GetAgentMarkerDetailByTypeResult> UO_GetAgentMarkerDetailByType(UO_AgentMarkerDetailByTypeRt pRt, ref string pMsg) {
            List<UO_GetAgentMarkerDetailByTypeResult> _rtnList = new List<UO_GetAgentMarkerDetailByTypeResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtnList = _dc.UO_GetAgentMarkerDetailByType(pRt.agent_codein, pRt.currency_code, pRt.show_type, 0, 10000).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("UO_GetAgentMarkerDetailByType", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        // 4.3  Get Agent Credit Interest Calc  (貸款批額-計算利息小工具)
        public UO_GetAgentInterestCalcResult UO_GetAgentInterestCalc(UO_AgentInterestCalcRt pRt, ref string pMsg) {
            UO_GetAgentInterestCalcResult _rtn = new UO_GetAgentInterestCalcResult();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtn = _dc.UO_GetAgentInterestCalc(pRt.agent_codein, pRt.credit_date, pRt.return_date, pRt.currency_code, pRt.credit_amount).FirstOrDefault();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("UO_GetAgentInterestCalc", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }
        // 4.4   Get Agent Penalty Detail (貸款批額--罰息明細)
        public List<UO_GetPenaltySummaryResult> UO_GetPenaltySummary(UO_GetPenaltySummaryRt pRt, ref string pMsg) {
            List<UO_GetPenaltySummaryResult> _rtnList = new List<UO_GetPenaltySummaryResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtnList = _dc.UO_GetPenaltySummary(pRt.agent_codein, pRt.currency_code, pRt.show_type).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("UO_GetPenaltySummary", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }
        // 4.5 Get Freeze Marker Detail 凍結貸款明細
        public List<UO_GetFreezeMarkerDtlResult> UO_GetFreezeMarkerDtl(UO_GetFreezeMarkerDtlRt pRt, ref string pMsg) {
            List<UO_GetFreezeMarkerDtlResult> _rtnList = new List<UO_GetFreezeMarkerDtlResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtnList = _dc.UO_GetFreezeMarkerDtl(pRt.agent_codein, pRt.currency_code ?? "", pRt.show_subsidiary).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("UO_GetFreezeMarkerDtl", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }
        // 4.6 新API - 凍結罰息明細  (參考4.4)
        public List<UO_GetFreezePenaltySummaryResult> UO_GetFreezePenaltySummary(UO_GetFreezePenaltySummaryRt pRt, ref string pMsg) {
            List<UO_GetFreezePenaltySummaryResult> _rtnList = new List<UO_GetFreezePenaltySummaryResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtnList = _dc.UO_GetFreezePenaltySummary(pRt.agent_codein, pRt.currency_code ?? "", pRt.show_type).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("UO_GetFreezePenaltySummary", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }
        // 5.1   Get Daily Foreign Exchange Rates (即日貨幣兌換)
        public List<UO_GetCurrencyRateResult> UO_GetCurrencyRate(UO_GetCurrencyRateRt pRt, ref string pMsg) {
            List<UO_GetCurrencyRateResult> _rtnList = new List<UO_GetCurrencyRateResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtnList = _dc.UO_GetCurrencyRate(pRt.currency_code_from).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("UO_GetCurrencyRate", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public string GenToken(string param) {
            string _token = ToGenAccessToken(param);
            return _token;
        }

        public string GetCompLst(string pCompLst) {
            string _rtn = "";
            using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                _rtn = (pCompLst == "0" || pCompLst == "") ? string.Join(",", _dc.GetCompany("", 999, 1, null).Where(q => q.wStatus == 'A' && q.wNotForRolling == 0).Select(q => q.wCompNo).ToArray<int>()).ToString()
                    : pCompLst;
            }
            return _rtn;
        }


        // 7.1   Get SMS Nofity Settting 
        public List<UO_GetSMSNotifySettingResult> UO_GetSMSSetting(UO_SMSNotifySettingRt pRt, ref string pMsg) {
            List<UO_GetSMSNotifySettingResult> _rtnList = new List<UO_GetSMSNotifySettingResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtnList = _dc.UO_GetSMSNotifySetting(pRt.agent_codein).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("UO_GetSMSSetting", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }
        // 7.2   Set SMS Nofity Settting 
        public List<UO_SetSMSNotifySettingResult> UO_SetSMSSetting(string pAgentCodeIn, XElement pXML, ref int? pErrCode, ref string pMsg) {
            List<UO_SetSMSNotifySettingResult> _rtnList = new List<UO_SetSMSNotifySettingResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString)) {
                    _rtnList = _dc.UO_SetSMSNotifySetting(pAgentCodeIn, pXML, "", ref pErrCode, ref pMsg).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("UO_SetSMSSetting", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }
        // 7.3   Get Agent SMS (SMS 查詢)
        public List<UO_GetAgentSMSResult> UO_GetAgentSMS(UO_GetAgentSMSRt pRt, ref string pMsg) {
            List<UO_GetAgentSMSResult> _rtnList = new List<UO_GetAgentSMSResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtnList = _dc.UO_GetAgentSMS(pRt.agent_codein, pRt.datetime_from, pRt.datetime_to, pRt.sms_type, pRt.sms_grp, pRt.company_no, pRt.message_contain, 0, 10000).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("UO_GetAgentSMS", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        // 7.4   Get Agent SMS By Phone No. (SMS 查詢 依開Phone No.)
        public List<UO_GetAgentSMSByPhoneNoResult> UO_GetAgentSMSByPhoneNo(UO_GetAgentSMSByPhoneNoRt pRt, ref string pMsg) {
            List<UO_GetAgentSMSByPhoneNoResult> _rtnList = new List<UO_GetAgentSMSByPhoneNoResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtnList = _dc.UO_GetAgentSMSByPhoneNo(pRt.dial_code, pRt.phone_no, pRt.datetime_from, pRt.datetime_to, pRt.sms_type, pRt.sms_grp, pRt.company_no, pRt.message_contain, 0, 10000).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("UO_GetAgentSMSByPhoneNo", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        // 7.5   Get Agent SMS By Phone No By Sequence. (SMS 查詢 依 Phone No.)
        public List<UO_GetAgentSMSByPhoneNoBySequenceResult> UO_GetAgentSMSByPhoneNoBySequence(UO_GetAgentSMSByPhoneNoBySequenceRt pRt, ref string pMsg) {
            List<UO_GetAgentSMSByPhoneNoBySequenceResult> _rtnList = new List<UO_GetAgentSMSByPhoneNoBySequenceResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtnList = _dc.UO_GetAgentSMSByPhoneNoBySequence(pRt.dial_code, pRt.phone_no, pRt.datetime_from, pRt.datetime_to, pRt.top, pRt.sms_type, pRt.sms_grp, pRt.company_no, pRt.message_contain).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("UO_GetAgentSMSByPhoneNoBySequence", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        // 8.1   Get Sub Agent By Create Date (下線管理列表-依開戶日期)
        public List<UO_GetSubAgentInfoResult> UO_GetSubAgentInfo(UO_AgentInfoRt pRt, ref string pMsg) {
            List<UO_GetSubAgentInfoResult> _rtnList = new List<UO_GetSubAgentInfoResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtnList = _dc.UO_GetSubAgentInfo(pRt.agent_codein, pRt.agent_name).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("UO_GetSubAgentInfo", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        // 8.2   Get Sub Agent Latest (下線管理列表-依類型)
        public List<UO_GetSubAgentInfoByTypeResult> UO_GetSubAgentInfoByType(UO_AgentInfoByTypeRt pRt, ref string pMsg) {
            List<UO_GetSubAgentInfoByTypeResult> _rtnList = new List<UO_GetSubAgentInfoByTypeResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _dc.CommandTimeout = 180;
                    _rtnList = _dc.UO_GetSubAgentInfoByType(pRt.agent_codein, pRt.currency_code, pRt.show_type, "", pRt.agent_name).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("UO_GetSubAgentInfoByType", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public GetAgentByCodeInResult UO_GetAgentByCodeIn(string pAgentCodeIn, ref string pMsg) {
            GetAgentByCodeInResult _rtn = new GetAgentByCodeInResult();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtn = _dc.GetAgentByCodeIn(pAgentCodeIn).FirstOrDefault();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("UO_GetAgentByCodeIn", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        // 8.2.1  Get Sub Agent Detail Latest (下線管理列表-各種類型)
        public List<UO_GetSubAgentInfoSummaryResult> UO_GetSubAgentInfoSummary(UO_AgentInfoSummaryRt pRt, ref string pMsg) {
            List<UO_GetSubAgentInfoSummaryResult> _rtnList = new List<UO_GetSubAgentInfoSummaryResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtnList = _dc.UO_GetSubAgentInfoSummary(pRt.agent_codein, pRt.include_under).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("UO_GetSubAgentInfoSummary", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        // 8.3   Get Sub Agent Information (下線管理 – 下線戶口資料)        public UO_GetAgentInfoResult UO_GetAgentInfo(string pAgentCodeIn, ref string pMsg) {
        public UO_GetAgentInfoResult UO_GetAgentInfo(string pAgentCodeIn, ref string pMsg) {
            UO_GetAgentInfoResult _rtn = new UO_GetAgentInfoResult();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtn = _dc.UO_GetAgentInfo(pAgentCodeIn).FirstOrDefault();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("UO_GetAgentInfo", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }
        // 	8.3.1   Get Sub Agent Level Info (上線列表)
        public List<UO_GetAgentLevelInfoResult> UO_GetAgentLevelInfo(UO_AgentLevelInfoRt pRt, ref string pMsg) {
            List<UO_GetAgentLevelInfoResult> _rtnList = new List<UO_GetAgentLevelInfoResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtnList = _dc.UO_GetAgentLevelInfo(pRt.agent_codein).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("UO_GetAgentLevelInfo", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        // 8.4  Get Sub Agent ID Copy  (下線管理 – 下線戶口資料 – 證件副本)
        public UO_GetAgentPhotoByAgentCodeInWithTypeResult UO_GetAgentPhotoByAgentCodeInWithType(string pAgentCodeIn, string pType, ref string pMsg) {
            UO_GetAgentPhotoByAgentCodeInWithTypeResult _rtn = new UO_GetAgentPhotoByAgentCodeInWithTypeResult();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtn = _dc.UO_GetAgentPhotoByAgentCodeInWithType(pAgentCodeIn, pType, 20, 1).FirstOrDefault();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("UO_GetAgentPhotoByAgentCodeInWithType", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }
        // 8.5   Get Sub Agent Credit (下線管理 – 下線戶口資料 – 批額資料)
        public List<UO_GetSubAgentCreditResult> UO_GetSubAgentCredit(UO_AgentCreditRt pRt, ref string pMsg) {
            List<UO_GetSubAgentCreditResult> _rtnList = new List<UO_GetSubAgentCreditResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtnList = _dc.UO_GetSubAgentCredit(pRt.agent_codein, pRt.currency_code, "").ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("UO_GetSubAgentCredit", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        // 8.6   Get Sub Agent Rolling By Months (下線管理 – 下線戶口資料 – 最近3個月轉碼)
        public List<UO_GetAgentRollingByMonthsResult> UO_GetSubAgentRollingByMonths(UO_AgentRollingByMonthRt pRt, ref string pMsg) {
            List<UO_GetAgentRollingByMonthsResult> _rtnList = new List<UO_GetAgentRollingByMonthsResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtnList = _dc.UO_GetAgentRollingByMonths(pRt.agent_codein, pRt.show_months).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("UO_GetSubAgentRollingByMonths", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        // 8.7   Get Sub Agent Penalty List (下線管理 –下線罰息)
        public List<UO_GetAgentPenaltyLstResult> UO_GetSubAgentPenalty(UO_GetAgentPenaltyRt pRt, ref string pMsg) {
            List<UO_GetAgentPenaltyLstResult> _rtnList = new List<UO_GetAgentPenaltyLstResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtnList = _dc.UO_GetAgentPenaltyLst(pRt.agent_codein, pRt.date, pRt.currency_code, pRt.locationgrp).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("UO_GetSubAgentPenalty", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        // 8.8   Get IOU Record History (下線管理 –詳細罰息)
        public List<UO_GetIOURecordHisResult> UO_GetIOURecordHis(UO_GetIOURecordHisRt pRt, ref string pMsg) {
            List<UO_GetIOURecordHisResult> _rtnList = new List<UO_GetIOURecordHisResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtnList = _dc.UO_GetIOURecordHis(pRt.reference_no).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("UO_GetIOURecordHis", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }
        // 9.1   Get Sub Agent Marker (下線管理 - 下線管理 - 下線貸款/下線營運 / 下線海外)
        public List<UO_GetSubAgentMarkerResult> UO_GetSubAgentMarker(UO_AgentMarkerRt pRt, ref string pMsg) {
            List<UO_GetSubAgentMarkerResult> _rtnList = new List<UO_GetSubAgentMarkerResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtnList = _dc.UO_GetSubAgentMarker(pRt.agent_codein, pRt.currency_code, pRt.iou_type, pRt.include_under).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("UO_GetSubAgentMarker", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        // 9.2   Get Sub Agent Rolling (下線管理 - 下線轉碼)
        public List<UO_GetSubAgentRollingResult> UO_GetSubAgentRolling(UO_AgentRollingRt pRt, ref string pMsg) {
            List<UO_GetSubAgentRollingResult> _rtnList = new List<UO_GetSubAgentRollingResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtnList = _dc.UO_GetSubAgentRolling(pRt.agent_codein, pRt.currency_code, pRt.include_under).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("UO_GetSubAgentRolling", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }
        //9.3 (part a)  Get Sub Agent IOU Summary(下線管理-貸款概覽)  but  ===> 營運概覽/海外概覽 call SpecialIOUSummary
        public List<UO_GetIOUSummaryResult> UO_GetIOUSummary(UO_GetIOUSummaryRt pRt, ref string pMsg) {
            List<UO_GetIOUSummaryResult> _rtnList = new List<UO_GetIOUSummaryResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtnList = _dc.UO_GetIOUSummary(pRt.agent_codein, "S", pRt.date, pRt.company_no, pRt.cage_codein, pRt.currency_code, pRt.locationgrp).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("UO_GetIOUSummary", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }
        //9.3 (part b)  Get Sub Agent IOU Summary 營運概覽/海外概覽 (
        public List<UO_GetSpecialIOUSummaryResult> UO_GetSpecialIOUSummary(UO_GetSpecialIOUSummaryRt pRt, ref string pMsg) {
            List<UO_GetSpecialIOUSummaryResult> _rtnList = new List<UO_GetSpecialIOUSummaryResult>();
            string _sType = pRt.iou_type == "O" ? "Y" : pRt.iou_type;
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtnList = _dc.UO_GetSpecialIOUSummary(pRt.agent_codein, "S", pRt.date, pRt.company_no, pRt.cage_codein, _sType, pRt.currency_code, pRt.locationgrp).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("UO_GetSpecialIOUSummary", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }
        // 9.4, 9.5 Get Sub Agent IOU Operate List (下線管理-營運單/海外單)
        public List<UO_GetSpecialIOUByCageByAgentResult> UO_GetAgentSPIouList(UO_GetSpecialIOUByCageByAgentRt pRt, string pType, ref string pMsg) {
            List<UO_GetSpecialIOUByCageByAgentResult> _rtnList = new List<UO_GetSpecialIOUByCageByAgentResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtnList = _dc.UO_GetSpecialIOUByCageByAgent(pRt.agent_codein, pRt.company_no, pRt.date, pType, pRt.currency_code, pRt.locationgrp).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("UO_GetAgentSPIouList", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }
        // 9.6 , 9.7 Special IOU Record Detail Y (營運單記錄明細) 
        public List<UO_GetBorrowerSpecialIouRecordResult> UO_GetBorrowerSpecialIOURecord(UO_GetBorrowerSpecialIOURecRt pRt, string pType, ref string pMsg) {
            List<UO_GetBorrowerSpecialIouRecordResult> _rtnList = new List<UO_GetBorrowerSpecialIouRecordResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtnList = _dc.UO_GetBorrowerSpecialIouRecord(pRt.agent_codein, pRt.reference_no, pRt.company_no, pType, pRt.currency_code, pRt.locationgrp).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("UO_GetBorrowerSpecialIOURecord", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        // 9.8 Commission from sub agent (下線收益)
        public List<UO_GetCompCommDrinkDtlByAgentResult> UO_GetCompCommDrinkDtlByAgent(UO_GetCompCommDrinkDtlByAgentRt pRt, ref string pMsg) {
            List<UO_GetCompCommDrinkDtlByAgentResult> _rtnList = new List<UO_GetCompCommDrinkDtlByAgentResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _dc.CommandTimeout = 180;
                    _rtnList = _dc.UO_GetCompCommDrinkDtlByAgent(pRt.company_no, pRt.yearmth, pRt.agent_codein, pRt.dnagent_codein, pRt.select_type, pRt.currency_code, pRt.locationgrp).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("UO_GetCompCommDrinkDtlByAgent", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }
        // 9.9 Agent Commission by Company (下線帳戶) 
        public List<UO_GetAgentCommByCompResult> UO_GetAgentCommByComp(UO_GetAgentCommByCompRt pRt, ref string pMsg) {
            List<UO_GetAgentCommByCompResult> _rtnList = new List<UO_GetAgentCommByCompResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtnList = _dc.UO_GetAgentCommByComp(0, pRt.yearmth, pRt.agent_codein, pRt.dnagent_codein, pRt.currency_code, pRt.locationgrp).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("UO_GetAgentCommByComp", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        // 10.1 Get Code Dict 
        public List<UO_GetCodeDictResult> UO_GetCodeDict(UO_GetCodeDictRt pRt, ref string pMsg) {
            List<UO_GetCodeDictResult> _rtnList = new List<UO_GetCodeDictResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtnList = _dc.UO_GetCodeDict(pRt.code, pRt.lang).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("UO_GetCodeDict", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        #endregion



        #region WebAPI.CRM
        /*----------------------------------------------------------------------------------
        CRM API 2015
        ----------------------------------------------------------------------------------*/
        // AccountOverview2015
        public List<CRM_GetAgentSummaryResult> CRM_GetAgentSummary(CRM_AgentRt pRt, ref string pMsg) {
            List<CRM_GetAgentSummaryResult> _rtnList = new List<CRM_GetAgentSummaryResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtnList = _dc.CRM_GetAgentSummary(pRt.AgentId).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("CRM_GetAgentSummary", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        // Account&Contact2015
        public CRM_GetAgentInfoResult CRM_GetAgentInfo(CRM_AgentRt pRt, ref string pMsg) {
            CRM_GetAgentInfoResult _rtn = new CRM_GetAgentInfoResult();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtn = _dc.CRM_GetAgentInfo(pRt.AgentId, pRt.AgentCode).FirstOrDefault();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("CRM_GetAgentInfo", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public List<CRM_GetAgentInfo_AuthResult> CRM_GetAgentInfo_Auth(CRM_AgentRt pRt, ref string pMsg) {
            List<CRM_GetAgentInfo_AuthResult> _rtnList = new List<CRM_GetAgentInfo_AuthResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtnList = _dc.CRM_GetAgentInfo_Auth(pRt.AgentId, pRt.AgentCode).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("CRM_GetAgentInfo_Auth", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }
        public List<CRM_GetUsrSMSTelResult> CRM_GetUsrSMSTel(GetCRMAgentCodeInRt pRt, ref string pMsg) {
            List<CRM_GetUsrSMSTelResult> _rtnList = new List<CRM_GetUsrSMSTelResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtnList = _dc.CRM_GetUsrSMSTel(pRt.pAgentCodeIn, 0).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("CRM_GetUsrSMSTel", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }
        public List<CRM_GetAgentRemarkHisResult> CRM_GetAgentRemarkHis(CRM_AgentRt pRt, ref string pMsg) {
            List<CRM_GetAgentRemarkHisResult> _rtnList = new List<CRM_GetAgentRemarkHisResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtnList = _dc.CRM_GetAgentRemarkHis(pRt.AgentId, pRt.AgentCode).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("CRM_GetAgentRemarkHis", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        // AccountPointBal2015
        public List<CRM_GetExpDrinkResult> CRM_GetExpDrink(CRM_GetExpDrinkRt pRt, ref string pMsg) {
            List<CRM_GetExpDrinkResult> _rtnList = new List<CRM_GetExpDrinkResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString)) {
                    //Call Month end sp to calculate

                    int? ErrCode = 0;
                    string _yearMth = "";
                    GetCompShiftResult _compShift = _dc.GetCompShift(10, "", "", 20, 1).OrderByDescending(q => q.wYear).ThenByDescending(q => q.wMonth).FirstOrDefault();
                    _yearMth = _compShift.wYear + _compShift.wMonth;

                    MthEndInfoGenerate(_yearMth, pRt.AgentId, 1000001713, ref ErrCode, ref pMsg);
                    if (pMsg == "OK") {
                        using (WebApiDataContext _dc_rpt = new WebApiDataContext(connectionString_rpt)) {
                            pMsg = "";
                            _rtnList = _dc_rpt.CRM_GetExpDrink(pRt.AgentId, _yearMth, pRt.Location).ToList();
                            pMsg = "OK";
                        }
                    }
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("CRM_GetExpDrink", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        // Sync Expense 2015
        public List<CRM_SetExpTranResult> CRM_SetExpTran(CRM_SetExpRt pRt, ref string pMsg, ref long? pRowID, ref int? pErrCode, ref string pErrMsg) {
            List<CRM_SetExpTranResult> _rtnList = new List<CRM_SetExpTranResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString)) {
                    _rtnList = _dc.CRM_SetExpTran(pRt.AcsId, pRt.RefSysId, pRt.CompNo, pRt.AgentId, pRt.CustName, pRt.ExpDatetime, pRt.InvoiceDatetime, pRt.Type,
                                    pRt.RoomNo, pRt.Unit, pRt.UnitPrice, pRt.ExpDesc, pRt.ExpAmount, pRt.RefAmount, pRt.ReferenceNo, pRt.CardNo, pRt.ExtUpdBy, pRt.Remark,
                                    pRt.AuthorizerName, string.IsNullOrEmpty(pRt.expCategory) ? "" : pRt.expCategory, 'N', 'N',
                                    ref pRowID, ref pErrCode, ref pErrMsg).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("CRM_SetExpTran", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        // Get AgentBalRollingMth
        public List<CRM_GetAgentBalRollingMthResult> CRM_GetAgentBalRollingMth(CRM_GetAgentBalRollingMthRt pRt, ref string pMsg) {
            List<CRM_GetAgentBalRollingMthResult> _rtnList = new List<CRM_GetAgentBalRollingMthResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtnList = _dc.CRM_GetAgentBalRollingMth(pRt.StartDateTime, pRt.EndDateTime).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("CRM_GetAgentBalRollingMth", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }
        #endregion

        #region WebAPI.VLine
        public int ReSyncTran(ReSyncTranRt pRt, ref int? pErrCode, ref string pMsg) {
            int _rtn = -1;
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.ReSyncTran(pRt.pFromDt, pRt.pToDt, pRt.pASCId, pRt.pTransType, ref pErrCode, ref pMsg);
                    return _rtn;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("ReSyncTran", _ex);
                throw new Exception(_ex.Message);
            }
        }
        #endregion

        #region WebAPI.PAD

        public IPAD_ProcessLoginResult ProcessLogin(UserLoginRt pRt, ref string pMsg) {
            List<IPAD_ProcessLoginResult> _rtnList = null;
            int? _rtn = -1;

            if (pRt.pDomain.ToLower() == "suncity-group") {
                string _scEmployeeID = string.Empty;
                if (GetSuncityGrpEmployeeID(pRt.pUser, ref _scEmployeeID)) {
                    pRt.pUser = _scEmployeeID;
                }
            }

            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtnList = _dc.IPAD_ProcessLogin(pRt.pUser, AcsUtils.SHA1(pRt.pPassword), pRt.pCompNo, pRt.pDomain, /*pRt.pDomainGuid,*/ ref _rtn, ref pMsg).ToList();
                }
                if (_rtn == 0) {
                    pMsg = "OK";
                }
                return _rtnList.FirstOrDefault();
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("ProcessLogin", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public Boolean GetSuncityGrpEmployeeID(String pUserWindowLoginId, ref string pRtnEmployeeID) {
            string _ldapAcc = "ldapreadersvc3";
            string _ldapPw = "P@ssw0rdSCG!d@p";
            string _errorMessage = string.Empty;
            try {
                DirectoryEntry _ldapConnection = new DirectoryEntry("LDAP://10.1.100.11", _ldapAcc, _ldapPw);

                DirectorySearcher _directorySearch = new DirectorySearcher(_ldapConnection);
                _directorySearch.Filter = "(&(objectClass=user)(SAMAccountName=" + pUserWindowLoginId + "*))";
                SearchResult _results = _directorySearch.FindOne();

                if (_results != null) {
                    PrincipalContext _ctx = new PrincipalContext(ContextType.Domain, "SUNCITY-GROUP.COM", _ldapAcc, _ldapPw);
                    UserPrincipal _user = UserPrincipal.FindByIdentity(_ctx, pUserWindowLoginId);

                    pRtnEmployeeID = _user.EmployeeId;

                    try {
                        DirectoryEntry _result = (DirectoryEntry)_user.GetUnderlyingObject();
                        int _uac = (int)_result.Properties["useraccountcontrol"].Value;
                        bool _isAccountEnabled = !Convert.ToBoolean(_uac & 2);

                        if (_isAccountEnabled == true) {
                            pRtnEmployeeID = _user.EmployeeId;
                        } else {
                            _errorMessage = "USER_DISABLED_IN_AD";
                        }
                    } catch (Exception ex) {
                        _errorMessage = ex.Message.ToString();
                    }
                } else {
                    _errorMessage = "USER_NOT_FOUND_IN_AD";
                }
            } catch (System.DirectoryServices.DirectoryServicesCOMException ex) {
                _errorMessage = ex.Message.ToString();
            }

            return string.IsNullOrEmpty(_errorMessage);
        }

        public List<IPAD_GetSysTableResult> GetSysTable(ref string pMsg) {
            List<IPAD_GetSysTableResult> _rtnList = null;
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtnList = _dc.IPAD_GetSysTable().ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("WebApiInfo.GetSysTable", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<IPAD_GetLookUpResult> GetLookUp(ref string pMsg) {
            List<IPAD_GetLookUpResult> _rtnList = null;
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtnList = _dc.IPAD_GetLookUp().ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("WebApiInfo.GetLookUp", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<IPAD_GetFloorPlanResult> GetFloorPlan(GetFloorPlanRt pRt, ref string pMsg) {
            List<IPAD_GetFloorPlanResult> _rtnList = null;

            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime();

                    _rtnList = _dc.IPAD_GetFloorPlan(pRt.pCompNo, pRt.pType, pRt.bPageSize, pRt.bPageNum).ToList();
                }
                pMsg = "";
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("WebApiInfo.GetFloorPlan", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public long SetCustWinLoss(SetCustWinLossRt pRt, ref int? pErrCode, ref string pMsg) {
            long? _rtnRowId = null;

            if (pRt == null || pRt.pData == null) {
                throw new Exception(Share.Resources.Lang.global_msgInvalidInputData);
            }

            pRt.pData.wCageCodeIn = pRt.bCageCodeIn;
            pRt.pData.wIsCertification = pRt.pData.wIsCertification == char.MinValue ? 'N' : pRt.pData.wIsCertification;

            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    List<Share.Models.CustWinLossModel> _lst = new List<Share.Models.CustWinLossModel>();
                    _lst.Add(pRt.pData);

                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<Share.Models.CustWinLossModel>(_lst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);

                    IPAD_SetWinLoss_PLACEResult _rslt = _dc.IPAD_SetWinLoss_PLACE(pXML, pRt.bActionType, pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg).FirstOrDefault();

                    if (_rslt != null)
                        _rtnRowId = _rslt.wCustWinLossRowID;
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                //pMsg = string.IsNullOrEmpty(pMsg) ? "" : pMsg;

                return _rtnRowId ?? -1;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("WebApiInfo.SetCustWinLoss", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public string SetFloorPlanSeat(SetFloorPlanSeatRt pRt, ref int? pErrCode, ref string pMsg) {
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;

                    if (pRt.pLst == null || pRt.pLst.Count() <= 0)
                        return pMsg;

                    string _pXMLStr = Transform.ToXML(pRt.pLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);

                    _dc.IPAD_SetFloorPlanSeat(pXML, pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg);
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return pMsg;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("WebApiInfo.SetFloorPlanSeat", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetDocumentByCategoryTypeResult> GetDocumentByCategoryType(GetDocumentByCategoryTypeRt pRt, ref string pMsg) {
            List<GetDocumentByCategoryTypeResult> _rtnList = null;
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtnList = _dc.GetDocumentByCategoryType(pRt.pRefRID, pRt.pCategory, pRt.pType, pRt.bPageSize, pRt.bPageNum).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetDocumentByCategoryType", _ex);
                throw new Exception(_ex.Message);
            }
        }

        #endregion

        /*------- Utils ------- */
        UtilInfo _utilInfo = new UtilInfo();

        private string ToGenAccessToken(string pParam) {
            string __errMsg_wcf = "";
            RollsMary.Data.RequestModels.GenAccessTokenRt _rt = new Data.RequestModels.GenAccessTokenRt() { pParam = pParam };
            string _token = _utilInfo.GenAccessToken(_rt, ref __errMsg_wcf);
            //Run_ActiveReport("token=" + _token);
            return _token;
        }
        /*
        private void Run_ActiveReport(string pParam) {
            Uri uri = HttpContext.Current.Request.Url;
            Response.Redirect(String.Format("http://{0}/ActiveReport.aspx?{1}", uri.Host + ":" + uri.Port, pParam));
        }

        private void ToGenAccessToken_Excel(string pParam, int filterRowNumber = 0) {
            RollsMary.Data.RequestModels.GenAccessTokenRt _rt = new Data.RequestModels.GenAccessTokenRt() { pParam = pParam };
            string _token = _utilInfo.GenAccessToken(_rt, ref __errMsg_wcf);
            Run_ExcelExport("token=" + _token, filterRowNumber);
        }

        private void Run_ExcelExport(string pParam, int filterRowNumber = 0) {

            Uri uri = HttpContext.Current.Request.Url;
            Response.Redirect(String.Format("http://{0}/ExcelExport.aspx?{1}", uri.Host + ":" + uri.Port, pParam));

        }
        */

        #region WebAPI.OP 
        public List<OP_GetValue_EOperateSettleProcessResult> OP_GetValue_EOperateSettleProcess(OP_GetValue_ByTableCodeKeyListRt pRt, ref string pMsg) {
            List<OP_GetValue_EOperateSettleProcessResult> _rtnList = null;
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement _pXml;
                    string _pXmlStr = Transform.ToXML<OpTableCodeKeyModel>(pRt.pOpTableKeyList).InnerXml;
                    _pXml = XElement.Parse(_pXmlStr);
                    _rtnList = _dc.OP_GetValue_EOperateSettleProcess(_pXml).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("OP_GetValue_EOperateSettleProcess", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public int OP_SetExt_EOperateSettleProcess(OP_SetExt_EOperateSettleProcessRt pRt, ref int? pErrCode, ref string pMsg) {
            var _rtn = 0;
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _dc.OP_SetExt_EOperateSettleProcess(pRt.pCustRealWinLossHKD, pRt.pSettleDate, pRt.pOpearateRefNo, pRt.pMarkerDays, ref pErrCode, ref pMsg);
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtn;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                _rtn = -1;
                AcsUtils.WriteEvtLog("OP_SetExt_EOperateSettleProcess", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<OP_GetValue_OperateTranInOrUpResult> OP_GetValue_OperateTranInOrUp(OP_GetValue_ByTableCodeKeyListRt pRt, ref string pMsg) {
            List<OP_GetValue_OperateTranInOrUpResult> _rtnList = null;
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement _pXml;
                    string _pXmlStr = Transform.ToXML<OpTableCodeKeyModel>(pRt.pOpTableKeyList).InnerXml;
                    _pXml = XElement.Parse(_pXmlStr);
                    _rtnList = _dc.OP_GetValue_OperateTranInOrUp(_pXml).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("OP_GetValue_OperateTranInOrUp", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<OP_GetValue_OperateTranDtlResult> OP_GetValue_OperateTranDtl(OP_GetValue_ByTableCodeKeyListRt pRt, ref string pMsg) {
            List<OP_GetValue_OperateTranDtlResult> _rtnList = null;
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement _pXml;
                    string _pXmlStr = Transform.ToXML<OpTableCodeKeyModel>(pRt.pOpTableKeyList).InnerXml;
                    _pXml = XElement.Parse(_pXmlStr);
                    _rtnList = _dc.OP_GetValue_OperateTranDtl(_pXml).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("OP_GetValue_OperateTranDtl", _ex);
                throw new Exception(_ex.Message);
            }
        }
        public long? OP_CheckForUpdateCustomer(OP_CheckForUpdateCustomerRt pRt, ref int? pErrCode, ref string pMsg) {
            long? _rtnCustRID = 0;
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _dc.OP_CheckForUpdateCustomer(pRt.pCageCodeIn, pRt.pCompNo, pRt.pAgentCodeIn, pRt.pType, pRt.pCName, pRt.pGroup,
                        pRt.pUpdBy, pRt.pUpdDt, ref _rtnCustRID, ref pErrCode, ref pMsg);
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnCustRID;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                _rtnCustRID = -1;
                AcsUtils.WriteEvtLog("OP_CheckForUpdateCustomer", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<OP_GetSysTableByTypeResult> OP_GetSysTableByType(OP_GetSysTableByTypeRt pRt, ref string pMsg) {
            List<OP_GetSysTableByTypeResult> _rtnList = null;
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.OP_GetSysTableByType(pRt.pType).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("OP_GetSysTableByType", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<OP_GetValue_OperateCompDtlResult> OP_GetValue_OperateCompDtl(OP_GetValue_ByTableCodeKeyListRt pRt, ref string pMsg) {
            List<OP_GetValue_OperateCompDtlResult> _rtnList = null;
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement _pXml;
                    string _pXmlStr = Transform.ToXML<OpTableCodeKeyModel>(pRt.pOpTableKeyList).InnerXml;
                    _pXml = XElement.Parse(_pXmlStr);
                    _rtnList = _dc.OP_GetValue_OperateCompDtl(_pXml).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("OP_GetValue_OperateCompDtl", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<OP_GetSMSLvl1TemplateResult> OP_GetSMSLvl1Template(OP_GetSMSLvlTemplateRt pRt, ref string pMsg) {
            List<OP_GetSMSLvl1TemplateResult> _rtnList = null;
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.OP_GetSMSLvl1Template(pRt.pSMSTemplateType, pRt.pRecipientType, pRt.pLang, pRt.bPageSize, pRt.bPageNum).ToList();
                }
                pMsg = "OK";
                return _rtnList;

            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("OP_GetSMSLvl1Template", _ex);
                throw new Exception(_ex.Message);
            }
        }


        public List<OP_GetSMSLvl2TemplateResult> OP_GetSMSLvl2Template(OP_GetSMSLvlTemplateRt pRt, ref string pMsg) {
            List<OP_GetSMSLvl2TemplateResult> _rtnList = null;
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.OP_GetSMSLvl2Template(pRt.pSMSTemplateType, pRt.pRecipientType, pRt.pLang, pRt.bPageSize, pRt.bPageNum).ToList();
                }
                pMsg = "OK";
                return _rtnList;

            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("OP_GetSMSLvl2Template", _ex);
                throw new Exception(_ex.Message);
            }
        }


        public List<OP_GetSMSLvl3TemplateResult> OP_GetSMSLvl3Template(OP_GetSMSLvlTemplateRt pRt, ref string pMsg) {
            List<OP_GetSMSLvl3TemplateResult> _rtnList = null;
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.OP_GetSMSLvl3Template(pRt.pSMSTemplateType, pRt.pRecipientType, pRt.pLang, pRt.bPageSize, pRt.bPageNum).ToList();
                }
                pMsg = "OK";
                return _rtnList;

            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("OP_GetSMSLvl3Template", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<OP_GetAgent_ByKeyResult> OP_GetAgent_ByKey(OP_GetAgent_ByKeyRt pRt, ref string pMsg) {
            List<OP_GetAgent_ByKeyResult> _rtnList = null;
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.OP_GetAgent_ByKey(pRt.pAgentCodeIn).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("OP_GetAgent_ByKey", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<OP_GetAgentLevelLst_ByAgentCodeInResult> OP_GetAgentLevelLst_ByAgentCodeIn(OP_GetAgentLevelLst_ByAgentCodeInRt pRt, ref string pMsg) {
            List<OP_GetAgentLevelLst_ByAgentCodeInResult> _rtnList = null;
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.OP_GetAgentLevelLst_ByAgentCodeIn(pRt.pAgentCodeIn).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("OP_GetAgentLevelLst_ByAgentCodeIn", _ex);
                throw new Exception(_ex.Message);
            }
        }



        public List<OP_GetValue_SMSOperateShareTelResult> OP_GetValue_SMSOperateShareTel(OP_GetValue_SMSOperateShareTelRt pRt, ref string pMsg) {
            List<OP_GetValue_SMSOperateShareTelResult> _rtnList = null;
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.OP_GetValue_SMSOperateShareTel(pRt.pXML).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("OP_GetValue_SMSOperateShareTel", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<OP_GetCompEnquiryTelResult> OP_GetCompEnquiryTel(OP_GetCompEnquiryTelRt pRt, ref string pMsg) {
            List<OP_GetCompEnquiryTelResult> _rtnList = null;
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.OP_GetCompEnquiryTel(pRt.pCompNo).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("OP_GetCompEnquiryTel", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<OP_GetUsrSMSTelResult> OP_GetUsrSMSTel(OP_GetUsrSMSTelRt pRt, ref string pMsg) {
            List<OP_GetUsrSMSTelResult> _rtnList = null;
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.OP_GetUsrSMSTel(pRt.pAgentCodeIn, pRt.pCustomerRid, pRt.pType, pRt.pUserLineGrp, pRt.pSMSType).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("OP_GetUsrSMSTel", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<OP_GetUsrSMSGroupBySMSTypeResult> OP_GetUsrSMSGroupBySMSType(OP_GetUsrSMSGroupBySMSTypeRt pRt, ref string pMsg) {
            List<OP_GetUsrSMSGroupBySMSTypeResult> _rtnList = null;
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.OP_GetUsrSMSGroupBySMSType(pRt.pType, pRt.pCompNo, pRt.pSMSType).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("OP_GetUsrSMSGroupBySMSType", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<OP_GetUsrSMSTel_ForManageResult> OP_GetUsrSMSTel_ForManage(OP_GetUsrSMSTel_ForManageRt pRt, ref string pMsg) {
            List<OP_GetUsrSMSTel_ForManageResult> _rtnList = null;
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.OP_GetUsrSMSTel_ForManage(pRt.pUserLineGrp, pRt.pSMSType, pRt.pLvlAgentCodeIn, pRt.pCompNo).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("OP_GetUsrSMSTel_ForManage", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<OP_GetValue_SMSOperateCustStatusResult> OP_GetValue_SMSOperateCustStatus(OP_GetValue_SMSOperateCustStatusRt pRt, ref string pMsg) {
            List<OP_GetValue_SMSOperateCustStatusResult> _rtnList = null;
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.OP_GetValue_SMSOperateCustStatus(pRt.pXML).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("OP_GetValue_SMSOperateCustStatus", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<OP_GetSysTable_ByItemCodeResult> OP_GetSysTable_ByItemCode(OP_GetSysTable_ByItemCodeRt pRt, ref string pMsg) {
            List<OP_GetSysTable_ByItemCodeResult> _rtnList = null;
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.OP_GetSysTable_ByItemCode(pRt.pItemCode).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("OP_GetSysTable_ByItemCode", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<OP_GetValue_SetProcessSMSResult> OP_GetValue_SetProcessSMS(OP_GetValue_SetProcessSMSRt pRt, ref string pMsg) {
            List<OP_GetValue_SetProcessSMSResult> _rtnList = null;
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.OP_GetValue_SetProcessSMS(pRt.pSmsXML, pRt.pSmsTelDtlXML, pRt.pXML).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("OP_GetValue_SetProcessSMS", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<OP_GetValue_GetOpUsr_ByKeyListResult> OP_GetValue_GetOpUsr_ByKeyList(OP_GetValue_GetOpUsr_ByKeyListRt pRt, ref string pMsg) {
            List<OP_GetValue_GetOpUsr_ByKeyListResult> _rtnList = null;
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    string _pXml = Transform.ToXML<OP_GetValue_GetOpUsr_ByKeyListResult>(pRt.pOpUsrKeyList).InnerXml;
                    _rtnList = _dc.OP_GetValue_GetOpUsr_ByKeyList(XElement.Parse(_pXml)).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("OP_GetValue_GetOpUsr_ByKeyList", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<OP_GetValue_GetOperateSMSResult> OP_GetValue_GetOperateSMS(OP_GetValue_ByTableCodeKeyListRt pRt, ref string pMsg) {
            List<OP_GetValue_GetOperateSMSResult> _rtnList = null;
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement _pXml;
                    string _pXmlStr = Transform.ToXML<OpTableCodeKeyModel>(pRt.pOpTableKeyList).InnerXml;
                    _pXml = XElement.Parse(_pXmlStr);
                    _rtnList = _dc.OP_GetValue_GetOperateSMS(_pXml).ToList();
                }
                pMsg = "OK";
                return _rtnList;

            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("OP_GetValue_GetOperateSMS", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<OP_GetValue_GetSMSResult> OP_GetValue_GetSMS(OP_GetValue_ByTableCodeKeyListRt pRt, ref string pMsg) {
            List<OP_GetValue_GetSMSResult> _rtnList = null;
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement _pXml;
                    string _pXmlStr = Transform.ToXML<OpTableCodeKeyModel>(pRt.pOpTableKeyList).InnerXml;
                    _pXml = XElement.Parse(_pXmlStr);
                    _rtnList = _dc.OP_GetValue_GetSMS(_pXml).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("OP_GetValue_GetSMS", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<OP_GetValue_GenOperateDailySMSResult> OP_GetValue_GenOperateDailySMS(OP_GetValue_ByTableCodeKeyListRt pRt, ref string pMsg) {
            List<OP_GetValue_GenOperateDailySMSResult> _rtnList = null;
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement _pXml;
                    string _pXmlStr = Transform.ToXML<OpTableCodeKeyModel>(pRt.pOpTableKeyList).InnerXml;
                    _pXml = XElement.Parse(_pXmlStr);
                    _rtnList = _dc.OP_GetValue_GenOperateDailySMS(_pXml).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("OP_GetValue_GenOperateDailySMS", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<OP_GetValue_GetOperateGameSiteLstResult> OP_GetValue_GetOperateGameSiteLst(OP_GetValue_ByTableCodeKeyListRt pRt, ref string pMsg) {
            List<OP_GetValue_GetOperateGameSiteLstResult> _rtnList = null;
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement _pXml;
                    string _pXmlStr = Transform.ToXML<OpTableCodeKeyModel>(pRt.pOpTableKeyList).InnerXml;
                    _pXml = XElement.Parse(_pXmlStr);
                    _rtnList = _dc.OP_GetValue_GetOperateGameSiteLst(_pXml).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("OP_GetValue_GetOperateGameSiteLst", _ex);
                throw new Exception(_ex.Message);
            }
        }


        public List<OP_GetRollTranDtlByOperateTranDtlRIDResult> OP_GetRollTranDtlByOperateTranDtlRID(GetRollTranDtlByOperateTranDtlRIDRt pRt, ref string pMsg) {
            var _rtnList = new List<OP_GetRollTranDtlByOperateTranDtlRIDResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                    _rtnList = _dc.OP_GetRollTranDtlByOperateTranDtlRID(pRt.pOperateTranRefNo).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("OP_GetRollTranDtlByOperateTranDtlRID", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public bool OP_CheckOperateSettleCutOff(OP_CheckOperateSettleCutOffRt pRt, ref string pMsg) {
            bool? _rtn = false;
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                    _dc.OP_CheckOperateSettleCutOff(pRt.pGameSite, ref _rtn);
                }
                pMsg = "OK";
                return _rtn ?? false;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("OP_CheckOperateSettleCutOff", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<OP_GetValue_SetSMSDtlResult> OP_GetValue_SetSMSDtl(ref string pMsg) {
            var _rtnList = new List<OP_GetValue_SetSMSDtlResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                    _rtnList = _dc.OP_GetValue_SetSMSDtl().ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("OP_GetValue_SetSMSDtl", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<OP_GetValue_CurrRateResult> OP_GetValue_CurrRate(OP_GetValue_ByTableCodeKeyListRt pRt, ref string pMsg) {
            var _rtnList = new List<OP_GetValue_CurrRateResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement _pXml;
                    string _pXmlStr = Transform.ToXML<OpTableCodeKeyModel>(pRt.pOpTableKeyList).InnerXml;
                    _pXml = XElement.Parse(_pXmlStr);
                    _rtnList = _dc.OP_GetValue_CurrRate(_pXml).ToList();
                }
                if (string.IsNullOrEmpty(pMsg))
                    pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("OP_GetValue_CurrRate", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public int OP_SetChangeAppsPassword(SetChangeAppsPasswordRt pRt, ref string pMsg) {
            var _rtn = 0;
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.OP_SetChangeAppsPassword(pRt.pAgentCodeIn, pRt.pNewPassword, pRt.pbigNewPassword, ref pMsg);
                }
                if (string.IsNullOrEmpty(pMsg))
                    pMsg = "OK";
                return _rtn;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("OP_SetChangeAppsPassword", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<Op_GetValue_GetOperateTranDtl_PLACEResult> Op_GetValue_GetOperateTranDtl_PLACE(OP_GetValue_ByTableCodeKeyListRt pRt, ref string pMsg) {
            List<Op_GetValue_GetOperateTranDtl_PLACEResult> _rtnList = null;
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement _pXml;
                    string _pXmlStr = Transform.ToXML<OpTableCodeKeyModel>(pRt.pOpTableKeyList).InnerXml;
                    _pXml = XElement.Parse(_pXmlStr);
                    _rtnList = _dc.Op_GetValue_GetOperateTranDtl_PLACE(_pXml).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("Op_GetValue_GetOperateTranDtl_PLACE", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCheckActionAuthorityResult> GetCheckActionAuthority(GetCheckActionAuthorityRt pRt, ref string pMsg) {
            List<GetCheckActionAuthorityResult> _rtnList = null;
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    SymCryptography _symCrpt = new SymCryptography(SymCryptography.ServiceProviderEnum.AES);
                    _symCrpt.Salt = Share.Resources.Lang.wSalt;
                    pRt.pActionCode = string.IsNullOrEmpty(pRt.pActionCode) ? "" : _symCrpt.Encrypt(pRt.pActionCode);

                    //shift這裡先傳1，因為RollsMary的Base那邊也是傳1
                    _rtnList = _dc.GetCheckActionAuthority(pRt.pFunctionCd, pRt.pActionCode, null, null, pRt.pActionType, null, '1', string.Empty, pRt.pCompNo, 'Y').ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetCheckActionAuthority", _ex);
                throw new Exception(_ex.Message);
            }
        }

        // LIMO 1.1 Sync Expense 
        public List<LIMO_SetExpTranResult> LIMO_SetExpTran(LIMO_SetExpRt pRt, ref string pMsg, ref long? pRowID, ref int? pErrCode, ref string pErrMsg) {
            List<LIMO_SetExpTranResult> _rtnList = new List<LIMO_SetExpTranResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString)) {
                    _rtnList = _dc.LIMO_SetExpTran(pRt.AcsId, pRt.LimoSysId, pRt.CompNo, pRt.AgentId, pRt.CustName, pRt.ExpDatetime, pRt.InvoiceDatetime, pRt.Currency,
                                    pRt.PaymentMethod, pRt.ExpAmount, pRt.RefAmount, pRt.ReferenceNo, pRt.CardNo, pRt.ExtUpdBy, pRt.Remark, pRt.AuthorizerName,
                                    ref pRowID, ref pErrCode, ref pErrMsg).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("LIMO_SetExpTran", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        // LIMO 2.1	Get Agent Summary
        public LIMO_GetAgentInfoResult LIMO_GetAgentInfo(LIMO_GetAgentRt pRt, ref string pMsg) {
            LIMO_GetAgentInfoResult _rtn = new LIMO_GetAgentInfoResult();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtn = _dc.LIMO_GetAgentInfo("", pRt.agent_code).FirstOrDefault();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("LIMO_GetAgentInfo", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }


        public List<OP_GetAllShiftUserResult> OP_GetAllShiftUser(OP_GetAllShiftUserRt pRt, ref string pMsg) {
            List<OP_GetAllShiftUserResult> _rtn = new List<OP_GetAllShiftUserResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.OP_GetAllShiftUser(pRt.pDate, pRt.pOperateLocationGrp, pRt.pType, pRt.pCompNo, pRt.pShift, pRt.pSetDatetime).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("OP_GetAllShiftUser", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }


        public List<OP_GetShiftUser_OperateFollowResult> OP_GetShiftUser_OperateFollow(OP_GetShiftUser_OperateFollowRt pRt, ref string pMsg) {
            List<OP_GetShiftUser_OperateFollowResult> _rtn = new List<OP_GetShiftUser_OperateFollowResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.OP_GetShiftUser_OperateFollow(pRt.pXML, pRt.pDate, pRt.pType, pRt.pOperateLocationGrp, pRt.pCompNo, pRt.pShift, pRt.pRejectUsr, pRt.pSetDatetime).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("OP_GetShiftUser_OperateFollow", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }
        // LIMO 
        public List<LIMO_GetCustomerProfileResult> LIMO_GetCustomerProfile(LIMO_GetCustomerProfileRt pRt, ref string pMsg) {
            List<LIMO_GetCustomerProfileResult> _rtn = new List<LIMO_GetCustomerProfileResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtn = _dc.LIMO_GetCustomerProfile(pRt.FromDatetime, pRt.ToDatetime).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("LIMO_GetCustomerProfile", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        //1.4 Get Customer Profile By Agent Code In
        public List<LIMO_GetCustomerProfileByAgentCodeInResult> LIMO_GetCustomerProfileByAgentCodeInResult(LIMO_GetCustomerProfileByAgentCodeInRt pRt, ref string pMsg) {
            List<LIMO_GetCustomerProfileByAgentCodeInResult> _rtn = new List<LIMO_GetCustomerProfileByAgentCodeInResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtn = _dc.LIMO_GetCustomerProfileByAgentCodeIn(pRt.agent_codein, pRt.agent_code).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("LIMO_GetCustomerProfile", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public List<LIMO_GetCustomerProfile_TelResult> LIMO_GetCustomerProfile_Tel(LIMO_GetCustomerProfile_TelRt pRt, ref string pMsg) {
            List<LIMO_GetCustomerProfile_TelResult> _rtn = new List<LIMO_GetCustomerProfile_TelResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {

                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<LIMO_GetCustomerProfile_Tel_Agent>(pRt.pAgentList).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);

                    _rtn = _dc.LIMO_GetCustomerProfile_Tel(pXML).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("LIMO_GetCustomerProfile_Tel", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }
        // LIMO 
        public List<LIMO_GetCustomerDailyRollingResult> LIMO_GetCustomerDailyRolling(LIMO_GetCustomerDailyRollingRt pRt, ref string pMsg) {
            List<LIMO_GetCustomerDailyRollingResult> _rtn = new List<LIMO_GetCustomerDailyRollingResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtn = _dc.LIMO_GetCustomerDailyRolling(pRt.AgentId, pRt.StartDatetime).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("LIMO_GetCustomerDailyRolling", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public List<LIMO_GetPointCommInfoResult> LIMO_GetPointCommInfo(LIMO_GetPointCommInfoRt pRt, ref string pMsg) {
            int? _rtnCode = 0;
            string _errMessage = string.Empty;
            string _yearMth = "";
            List<LIMO_GetPointCommInfoResult> _rtn = new List<LIMO_GetPointCommInfoResult>();
            List<SetMthEndInfoResult> _rtn_MthEndInfo = new List<SetMthEndInfoResult>();
            try {
                // Get 
                _yearMth = DateTime.UtcNow.AddHours(8).Year.ToString() + DateTime.UtcNow.AddHours(8).Month.ToString().PadLeft(2, '0');

                using (WebApiDataContext _dcLive = new WebApiDataContext(connectionString)) {
                    _rtn_MthEndInfo = _dcLive.SetMthEndInfo(10, _yearMth, pRt.AgentCodeIn, "", "H", "Y", "Y", "1", "ALL", 1, 0, null, 1000001713, ref _rtnCode, ref _errMessage).ToList();

                    using (WebApiDataContext _dc = new WebApiDataContext(connectionString_rpt)) {
                        _rtn = _dc.LIMO_GetPointCommInfo(pRt.AgentCodeIn).ToList();
                        pMsg = "OK";
                    }
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("LIMO_GetPointCommInfo", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }
        #endregion

        #region WebAPI.SUN
        // 一熊戶口同步獲取RollsMary戶口信息
        public List<SUN_GetAgentResult> SUN_GetAgent(SUN_GetAgentRt pRt, ref string pMsg) {
            List<SUN_GetAgentResult> _rtnList = null;
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtnList = _dc.SUN_GetAgent(pRt.agentcodein, pRt.agentcode, pRt.StartDatetime).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUN_GetAgent", _ex);
                throw new Exception(_ex.Message);
            }
        }

        // 1.1   Get Agent Summary (戶口概況)
        public List<SUN_GetAgentSummaryResult> SUN_GetAgentSummary(SUN_AgentSummaryRt pRt, ref string pMsg) {
            List<SUN_GetAgentSummaryResult> _rtnList = new List<SUN_GetAgentSummaryResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    //string _yearMth = "";
                    if (string.IsNullOrEmpty(pRt.yearmth)) {
                        GetCompShiftResult _compShift = _dc.GetCompShift(10, "", "", 20, 1).OrderByDescending(q => q.wYear).ThenByDescending(q => q.wMonth).FirstOrDefault();
                        pRt.yearmth = _compShift.wYear + _compShift.wMonth;
                    }
                    _dc.CommandTimeout = 180;

                    pMsg = "";
                    _rtnList = _dc.SUN_GetAgentSummary(pRt.agent_codein, pRt.yearmth).ToList();
                    pMsg = "OK";

                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUN_GetAgentSummary", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        //1.2.1   Get Agent Rolling Detail (戶口概況- 轉碼明細) 
        //1.2.2   Get Agent Win Loss Detail(戶口概況-上下數明細)
        //1.2.3  Get Agent Rolling Detail (戶口概況- 即出轉碼明細)
        public List<SUN_GetAgentSummaryDetailResult> SUN_GetAgentSummaryDetail(SUN_AgentSummaryDetailRt pRt, ref string pMsg) {
            List<SUN_GetAgentSummaryDetailResult> _rtnList = new List<SUN_GetAgentSummaryDetailResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtnList = _dc.SUN_GetAgentSummaryDetail(pRt.agent_codein, pRt.currency_code, pRt.show_type, pRt.show_sub, pRt.yearmth).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUN_GetAgentSummaryDetail", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        // 1.4   Get Agent Card Bal (戶口結餘)
        public List<SUN_GetAgentCardBalResult> SUN_GetAgentCardBal(SUN_AgentCardBalRt pRt, ref string pMsg) {
            List<SUN_GetAgentCardBalResult> _rtnList = new List<SUN_GetAgentCardBalResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtnList = _dc.SUN_GetAgentCardBal(pRt.agent_codein, pRt.yearmth).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUN_GetAgentCardBal", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }
        // 1.5   Get Agent Saving Detail (戶口存咭明細)
        public List<SUN_GetAgentSavingDetailResult> SUN_GetAgentSavingDetail(SUN_AgentSavingDetailRt pRt, ref string pMsg) {
            List<SUN_GetAgentSavingDetailResult> _rtnList = new List<SUN_GetAgentSavingDetailResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtnList = _dc.SUN_GetAgentSavingDetail(pRt.agent_codein, pRt.currency_code, pRt.yearmth).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUN_GetAgentSavingDetail", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }
        // 1.6   Get Agent Expense Detail(戶口消費明細)
        public List<SUN_GetAgentExpenseDetailResult> SUN_GetAgentExpenseDetail(SUN_AgentExpenseDetailRt pRt, ref string pMsg) {
            List<SUN_GetAgentExpenseDetailResult> _rtnList = new List<SUN_GetAgentExpenseDetailResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtnList = _dc.SUN_GetAgentExpenseDetail(pRt.agent_codein, pRt.currency_code, pRt.yearmth, pRt.exp_type).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUN_GetAgentExpenseDetail", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }
        // 1.7   Get Agent Current Month Detail Summary (本月積分明細)
        public List<SUN_GetAgentPointDtlByMthResult> SUN_GetAgentPointDtlByMth(SUN_AgentPointDtlByMthRt pRt, ref string pMsg) {
            List<SUN_GetAgentPointDtlByMthResult> _rtnList = new List<SUN_GetAgentPointDtlByMthResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString)) {

                    //Call Month end sp to calculate

                    int? ErrCode = 0;
                    //string _yearMth = "";
                    if (string.IsNullOrEmpty(pRt.yearmth)) {
                        GetCompShiftResult _compShift = _dc.GetCompShift(10, "", "", 20, 1).OrderByDescending(q => q.wYear).ThenByDescending(q => q.wMonth).FirstOrDefault();
                        //_yearMth = _compShift.wYear + _compShift.wMonth;
                        pRt.yearmth = _compShift.wYear + _compShift.wMonth;
                    }

                    MthEndInfoGenerate(pRt.yearmth, pRt.agent_codein, 1000000000, ref ErrCode, ref pMsg);
                    if (pMsg == "OK") {
                        using (WebApiDataContext _dc_rpt = new WebApiDataContext(connectionString_rpt)) {
                            pMsg = "";
                            _rtnList = _dc_rpt.SUN_GetAgentPointDtlByMth(pRt.agent_codein, pRt.yearmth, pRt.currency_code, pRt.points_type).ToList();
                            pMsg = "OK";
                        }
                    }
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUN_GetAgentPointDtlByMth", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }
        // 1.8   Get Agent B/F Detail Summary (本積分明細)
        // 1.9  Get Agent B/F Expense Detail Summary 欠前消費明細
        public List<SUN_GetAgentBFSummaryResult> SUN_GetAgentBFSummary(SUN_AgentBFSummaryRt pRt, ref string pMsg) {
            List<SUN_GetAgentBFSummaryResult> _rtnList = new List<SUN_GetAgentBFSummaryResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtnList = _dc.SUN_GetAgentBFSummary(pRt.agent_codein, pRt.item_type, pRt.currency_code, pRt.points_type, pRt.expiry_type, pRt.yearmth, pRt.exp_type).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUN_GetAgentBFSummary", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        // 1.10   Get Agent Current Month Point Summary (本月積分)
        public List<SUN_GetAgentPointResult> SUN_GetAgentPoint(SUN_AgentPointRt pRt, ref string pMsg) {
            List<SUN_GetAgentPointResult> _rtnList = new List<SUN_GetAgentPointResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString)) {

                    //string _yearMth = "";
                    if (string.IsNullOrEmpty(pRt.yearmth)) {
                        GetCompShiftResult _compShift = _dc.GetCompShift(10, "", "", 20, 1).OrderByDescending(q => q.wYear).ThenByDescending(q => q.wMonth).FirstOrDefault();
                        //_yearMth = _compShift.wYear + _compShift.wMonth;
                        pRt.yearmth = _compShift.wYear + _compShift.wMonth;
                    }

                    using (WebApiDataContext _dc_rpt = new WebApiDataContext(connectionString_rpt)) {
                        _rtnList = _dc_rpt.SUN_GetAgentPoint(pRt.agent_codein, pRt.yearmth).ToList();
                        pMsg = "OK";
                    }

                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUN_GetAgentPoint", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }
        // 1.11   Get Freeze IOU Detail 凍結貸款明細
        public List<SUN_GetFreezeDepositDtlResult> SUN_GetFreezeDepositDtl(SUN_GetFreezeDepositDtlRt pRt, ref string pMsg) {
            List<SUN_GetFreezeDepositDtlResult> _rtnList = new List<SUN_GetFreezeDepositDtlResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtnList = _dc.SUN_GetFreezeDepositDtl(pRt.agent_codein, pRt.currency_code ?? "").ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUN_GetFreezeDepositDtl", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        // 1.12   Get Agent Commission (戶口個人佣金)
        public List<SUN_GetAgentCommissionResult> SUN_GetAgentCommission(SUN_AgentCommissionRt pRt, ref string pMsg) {
            List<SUN_GetAgentCommissionResult> _rtnList = new List<SUN_GetAgentCommissionResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString)) {
                    int? ErrCode = 0;
                    //string _yearMth = "";
                    if (string.IsNullOrEmpty(pRt.yearmth)) {
                        GetCompShiftResult _compShift = _dc.GetCompShift(10, "", "", 20, 1).OrderByDescending(q => q.wYear).ThenByDescending(q => q.wMonth).FirstOrDefault();
                        pRt.yearmth = _compShift.wYear + _compShift.wMonth;
                    }

                    MthEndInfoGenerate(pRt.yearmth, pRt.agent_codein, 1000000000, ref ErrCode, ref pMsg);
                    if (pMsg == "OK") {
                        using (WebApiDataContext _dc_rpt = new WebApiDataContext(connectionString_rpt)) {
                            pMsg = "";
                            _rtnList = _dc_rpt.SUN_GetAgentCommission(pRt.agent_codein, pRt.yearmth).ToList();
                            pMsg = "OK";
                        }
                    }
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUN_GetAgentCommission", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        // 1.13   Get Agent Summary In HKD (戶口概況-折算成HKD)
        public List<SUN_GetAgentSummaryInHKDResult> SUN_GetAgentSummaryInHKD(SUN_GetAgentSummaryInHKDRt pRt, ref string pMsg) {
            List<SUN_GetAgentSummaryInHKDResult> _rtnList = new List<SUN_GetAgentSummaryInHKDResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    //string _yearMth = "";
                    if (string.IsNullOrEmpty(pRt.yearmth)) {
                        GetCompShiftResult _compShift = _dc.GetCompShift(10, "", "", 20, 1).OrderByDescending(q => q.wYear).ThenByDescending(q => q.wMonth).FirstOrDefault();
                        pRt.yearmth = _compShift.wYear + _compShift.wMonth;
                    }
                    _dc.CommandTimeout = 180;

                    pMsg = "";
                    _rtnList = _dc.SUN_GetAgentSummaryInHKD(pRt.agent_codein, pRt.yearmth).ToList();
                    pMsg = "OK";

                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUN_GetAgentSummaryInHKD", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        // 1.14   Get Agent Marker In HKD (戶口總貸款-折算成HKD)
        public List<SUN_GetAgentMarkerInHKDResult> SUN_GetAgentMarkerInHKD(SUN_GetAgentMarkerInHKDRt pRt, ref string pMsg) {
            List<SUN_GetAgentMarkerInHKDResult> _rtnList = new List<SUN_GetAgentMarkerInHKDResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    //string _yearMth = "";
                    if (string.IsNullOrEmpty(pRt.yearmth)) {
                        GetCompShiftResult _compShift = _dc.GetCompShift(10, "", "", 20, 1).OrderByDescending(q => q.wYear).ThenByDescending(q => q.wMonth).FirstOrDefault();
                        pRt.yearmth = _compShift.wYear + _compShift.wMonth;
                    }
                    _dc.CommandTimeout = 180;

                    pMsg = "";
                    _rtnList = _dc.SUN_GetAgentMarkerInHKD(pRt.agent_codein, pRt.yearmth).ToList();
                    pMsg = "OK";

                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUN_GetAgentMarkerInHKD", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        // 1.15   Get Agent Net Point In HKD (戶口積分餘額-折算成HKD)
        public List<SUN_GetAgentNetPointInHKDResult> SUN_GetAgentNetPointInHKD(SUN_GetAgentNetPointInHKDRt pRt, ref string pMsg) {
            List<SUN_GetAgentNetPointInHKDResult> _rtnList = new List<SUN_GetAgentNetPointInHKDResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    //string _yearMth = "";
                    if (string.IsNullOrEmpty(pRt.yearmth)) {
                        GetCompShiftResult _compShift = _dc.GetCompShift(10, "", "", 20, 1).OrderByDescending(q => q.wYear).ThenByDescending(q => q.wMonth).FirstOrDefault();
                        pRt.yearmth = _compShift.wYear + _compShift.wMonth;
                    }

                    _dc.CommandTimeout = 180;

                    _rtnList = _dc.SUN_GetAgentNetPointInHKD(pRt.agent_codein, pRt.yearmth).ToList();
                    pMsg = "OK";

                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUN_GetAgentSummaryInHKD", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        // 1.16  Get CHIPI Detail (存單明細)
        public List<SUN_GetChipiDtlResult> SUN_GetChipiDtl(SUN_GetCHIPIDetailRt pRt, ref string pMsg) {
            List<SUN_GetChipiDtlResult> _rtnList = new List<SUN_GetChipiDtlResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {

                    _dc.CommandTimeout = 180;

                    _rtnList = _dc.SUN_GetChipiDtl(pRt.agent_codein, pRt.currency_code, pRt.yearmth).ToList();
                    pMsg = "OK";

                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUN_GetChipiDtl", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        // 2.1   Get Share Dashboard Top10 Rolling (戶口簡報-十大股東組轉碼)
        public List<SUN_GetShareRollingRankResult> SUN_GetShareRollingRank(SUN_ShareRollingRankRt pRt, ref string pMsg) {
            List<SUN_GetShareRollingRankResult> _rtnList = new List<SUN_GetShareRollingRankResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtnList = _dc.SUN_GetShareRollingRank(pRt.agent_codein, pRt.period, pRt.recordNo).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUN_GetShareRollingRank", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        // 2.2   Get Agent Dashboard Top5 Rolling (戶口簡報-五大下線轉碼)
        public List<SUN_GetAgentRollingRankResult> SUN_GetAgentRollingRank(SUN_AgentRollingRankRt pRt, ref string pMsg) {
            List<SUN_GetAgentRollingRankResult> _rtnList = new List<SUN_GetAgentRollingRankResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtnList = _dc.SUN_GetAgentRollingRank(pRt.agent_codein, pRt.period, pRt.recordNo).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUN_GetAgentRollingRank", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        // 2.3   Get Agent Dashboard Top5 Active (戶口簡報-五大最活躍戶口)
        public List<SUN_GetAgentActiveRankResult> SUN_GetAgentActiveRank(SUN_AgentActiveRankRt pRt, ref string pMsg) {
            List<SUN_GetAgentActiveRankResult> _rtnList = new List<SUN_GetAgentActiveRankResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtnList = _dc.SUN_GetAgentActiveRank(pRt.agent_codein, pRt.period, pRt.recordNo).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUN_GetAgentActiveRank", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        // 2.4   Get Agent Dashboard Top5 Win / Loss (戶口簡報-五大下線贏/輸)
        public List<SUN_GetAgentWinLossRankResult> SUN_GetAgentWinLossRank(SUN_AgentWinLossRankRt pRt, ref string pMsg) {
            List<SUN_GetAgentWinLossRankResult> _rtnList = new List<SUN_GetAgentWinLossRankResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtnList = _dc.SUN_GetAgentWinLossRank(pRt.agent_codein, pRt.period, pRt.show_type, pRt.recordNo).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUN_GetAgentWinLossRank", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        // 2.5   Get Agent Dashboard Top5 Marker (戶口簡報-五大下線貸款)
        public List<SUN_GetAgentMarkerRankResult> SUN_GetAgentMarkerRank(SUN_AgentMarkerRankRt pRt, ref string pMsg) {
            List<SUN_GetAgentMarkerRankResult> _rtnList = new List<SUN_GetAgentMarkerRankResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtnList = _dc.SUN_GetAgentMarkerRank(pRt.agent_codein, pRt.period, pRt.recordNo).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUN_GetAgentMarkerRank", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        // 3.1   Get Agent In House Summary (戶口動態)
        public List<SUN_GetAgentInHouseSummaryResult> SUN_GetAgentInHouseSummary(SUN_AgentInHouseSummaryRt pRt, ref string pMsg) {
            List<SUN_GetAgentInHouseSummaryResult> _rtnList = new List<SUN_GetAgentInHouseSummaryResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtnList = _dc.SUN_GetAgentInHouseSummary(pRt.agent_codein, pRt.date, pRt.company_no, pRt.cage_codein, 0, 10000).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUN_GetAgentInHouseSummary", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }
        // 3.1a Get WinLoss Remark Detail
        public List<SUN_GetAgentInHouseSummaryRemarkResult> SUN_GetAgentInHouseSummaryRemark(long? pRowID, DateTime? pDate, ref string pMsg) {
            List<SUN_GetAgentInHouseSummaryRemarkResult> _rtnList = new List<SUN_GetAgentInHouseSummaryRemarkResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtnList = _dc.SUN_GetAgentInHouseSummaryRemark(pRowID, pDate).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUN_GetAgentInHouseSummaryRemark", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        // 3.2   Get Agent In House Summary (戶口動態 - ALL)
        public List<SUN_GetAgentInHouseSummaryByCageResult> SUN_GetAgentInHouseSummaryByCage(SUN_AgentInHouseSummaryByCageRt pRt, ref string pMsg) {
            List<SUN_GetAgentInHouseSummaryByCageResult> _rtnList = new List<SUN_GetAgentInHouseSummaryByCageResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtnList = _dc.SUN_GetAgentInHouseSummaryByCage(pRt.agent_codein, "", "").ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUN_GetAgentInHouseSummaryByCage", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        // 4.1   Get Agent Marker Summary (貸款批額)
        public List<SUN_GetAgentMarkerSummaryResult> SUN_GetAgentMarkerSummary(SUN_AgentMarkerSummaryRt pRt, ref string pMsg) {
            List<SUN_GetAgentMarkerSummaryResult> _rtnList = new List<SUN_GetAgentMarkerSummaryResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtnList = _dc.SUN_GetAgentMarkerSummary(pRt.agent_codein).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUN_GetAgentMarkerSummary", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        // 4.2   Get Agent Marker Detail by Type (貸款批額-Marker明細)
        public List<SUN_GetAgentMarkerDetailByTypeResult> SUN_GetAgentMarkerDetailByType(SUN_AgentMarkerDetailByTypeRt pRt, ref string pMsg) {
            List<SUN_GetAgentMarkerDetailByTypeResult> _rtnList = new List<SUN_GetAgentMarkerDetailByTypeResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtnList = _dc.SUN_GetAgentMarkerDetailByType(pRt.agent_codein, pRt.currency_code, pRt.show_type, 0, 10000).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUN_GetAgentMarkerDetailByType", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        // 4.3  Get Agent Credit Interest Calc  (貸款批額-計算利息小工具)
        public SUN_GetAgentInterestCalcResult SUN_GetAgentInterestCalc(SUN_AgentInterestCalcRt pRt, ref string pMsg) {
            SUN_GetAgentInterestCalcResult _rtn = new SUN_GetAgentInterestCalcResult();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtn = _dc.SUN_GetAgentInterestCalc(pRt.agent_codein, pRt.credit_date, pRt.return_date, pRt.currency_code, pRt.credit_amount).FirstOrDefault();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUN_GetAgentInterestCalc", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }
        // 4.4   Get Agent Penalty Detail (貸款批額--罰息明細)
        public List<SUN_GetPenaltySummaryResult> SUN_GetPenaltySummary(SUN_GetPenaltySummaryRt pRt, ref string pMsg) {
            List<SUN_GetPenaltySummaryResult> _rtnList = new List<SUN_GetPenaltySummaryResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtnList = _dc.SUN_GetPenaltySummary(pRt.agent_codein, pRt.currency_code, pRt.show_type).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUN_GetPenaltySummary", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }
        // 4.5 Get Freeze Marker Detail 凍結貸款明細
        public List<SUN_GetFreezeMarkerDtlResult> SUN_GetFreezeMarkerDtl(SUN_GetFreezeMarkerDtlRt pRt, ref string pMsg) {
            List<SUN_GetFreezeMarkerDtlResult> _rtnList = new List<SUN_GetFreezeMarkerDtlResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtnList = _dc.SUN_GetFreezeMarkerDtl(pRt.agent_codein, pRt.currency_code ?? "", pRt.show_subsidiary).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUN_GetFreezeMarkerDtl", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }
        // 4.6 新API - 凍結罰息明細  (參考4.4)
        public List<SUN_GetFreezePenaltySummaryResult> SUN_GetFreezePenaltySummary(SUN_GetFreezePenaltySummaryRt pRt, ref string pMsg) {
            List<SUN_GetFreezePenaltySummaryResult> _rtnList = new List<SUN_GetFreezePenaltySummaryResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtnList = _dc.SUN_GetFreezePenaltySummary(pRt.agent_codein, pRt.currency_code ?? "", pRt.show_type).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUN_GetFreezePenaltySummary", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        // Get Daily Foreign Exchange Rates (即日貨幣兌換)
        public List<SUN_GetCurrencyRateResult> SUN_GetCurrencyRate(SUN_GetCurrencyRateRt pRt, ref string pMsg) {
            List<SUN_GetCurrencyRateResult> _rtnList = new List<SUN_GetCurrencyRateResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtnList = _dc.SUN_GetCurrencyRate(pRt.currency_code_from).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUN_GetCurrencyRate", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        // 6.1   Get Agent SMS By Phone No By Sequence. (SMS 查詢 依 Phone No.)
        public List<SUN_GetAgentSMSByPhoneNoBySequenceResult> SUN_GetAgentSMSByPhoneNoBySequence(SUN_GetAgentSMSByPhoneNoBySequenceRt pRt, ref string pMsg) {
            List<SUN_GetAgentSMSByPhoneNoBySequenceResult> _rtnList = new List<SUN_GetAgentSMSByPhoneNoBySequenceResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtnList = _dc.SUN_GetAgentSMSByPhoneNoBySequence(pRt.dial_code, pRt.phone_no, pRt.datetime_from, pRt.datetime_to, pRt.top, pRt.sms_type, pRt.sms_grp, pRt.company_no, pRt.message_contain).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUN_GetAgentSMSByPhoneNoBySequence", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        // 7.1   Get SMS Nofity Settting 
        public List<SUN_GetSMSNotifySettingResult> SUN_GetSMSSetting(SUN_SMSNotifySettingRt pRt, ref string pMsg) {
            List<SUN_GetSMSNotifySettingResult> _rtnList = new List<SUN_GetSMSNotifySettingResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtnList = _dc.SUN_GetSMSNotifySetting(pRt.agent_codein).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUN_GetSMSSetting", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }
        // 7.2   Set SMS Nofity Settting 
        public List<SUN_SetSMSNotifySettingResult> SUN_SetSMSSetting(string pAgentCodeIn, XElement pXML, ref int? pErrCode, ref string pMsg) {
            List<SUN_SetSMSNotifySettingResult> _rtnList = new List<SUN_SetSMSNotifySettingResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString)) {
                    _rtnList = _dc.SUN_SetSMSNotifySetting(pAgentCodeIn, pXML, "", ref pErrCode, ref pMsg).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUN_SetSMSSetting", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }
        // 7.3   Get Agent SMS (SMS 查詢)
        public List<SUN_GetAgentSMSResult> SUN_GetAgentSMS(SUN_GetAgentSMSRt pRt, ref string pMsg) {
            List<SUN_GetAgentSMSResult> _rtnList = new List<SUN_GetAgentSMSResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtnList = _dc.SUN_GetAgentSMS(pRt.agent_codein, pRt.datetime_from, pRt.datetime_to, pRt.sms_type, pRt.sms_grp, pRt.company_no, pRt.message_contain, 0, 10000).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUN_GetAgentSMS", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        //  Get Agent SMS By Phone No. (SMS 查詢 依開Phone No.)
        public List<SUN_GetAgentSMSByPhoneNoResult> SUN_GetAgentSMSByPhoneNo(SUN_GetAgentSMSByPhoneNoRt pRt, ref string pMsg) {
            List<SUN_GetAgentSMSByPhoneNoResult> _rtnList = new List<SUN_GetAgentSMSByPhoneNoResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtnList = _dc.SUN_GetAgentSMSByPhoneNo(pRt.dial_code, pRt.phone_no, pRt.datetime_from, pRt.datetime_to, pRt.sms_type, pRt.sms_grp, pRt.company_no, pRt.message_contain, 0, 10000).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUN_GetAgentSMSByPhoneNo", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        // 7.4   Get Sub Agent Rolling By Months (下線管理 – 下線戶口資料 – 最近3個月轉碼)        
        public List<SUN_GetAgentRollingByMonthsResult> SUN_GetSubAgentRollingByMonths(SUN_AgentRollingByMonthRt pRt, ref string pMsg) {
            List<SUN_GetAgentRollingByMonthsResult> _rtnList = new List<SUN_GetAgentRollingByMonthsResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtnList = _dc.SUN_GetAgentRollingByMonths(pRt.agent_codein, pRt.show_months).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUN_GetSubAgentRollingByMonths", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        // 7.5   Get Sub Agent Level Info (下線列表)
        public List<SUN_GetSubAgentLevelInfoResult> SUN_GetSubAgentLevelInfo(SUN_GetSubAgentLevelInfoRt pRt, ref string pMsg) {
            List<SUN_GetSubAgentLevelInfoResult> _rtnList = new List<SUN_GetSubAgentLevelInfoResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtnList = _dc.SUN_GetSubAgentLevelInfo(pRt.agent_codein, 0, 200).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUN_GetSubAgentLevelInfo", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }



        // 8.1   Get Sub Agent By Create Date (下線管理列表-依開戶日期)
        public List<SUN_GetSubAgentInfoResult> SUN_GetSubAgentInfo(SUN_AgentInfoRt pRt, ref string pMsg) {
            List<SUN_GetSubAgentInfoResult> _rtnList = new List<SUN_GetSubAgentInfoResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtnList = _dc.SUN_GetSubAgentInfo(pRt.agent_codein, pRt.agent_name).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUN_GetSubAgentInfo", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        // 7.1   Get Sub Agent Latest (下線管理列表-依類型)        
        public List<SUN_GetSubAgentInfoByTypeResult> SUN_GetSubAgentInfoByType(SUN_AgentInfoByTypeRt pRt, ref string pMsg) {
            List<SUN_GetSubAgentInfoByTypeResult> _rtnList = new List<SUN_GetSubAgentInfoByTypeResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _dc.CommandTimeout = 180;
                    _rtnList = _dc.SUN_GetSubAgentInfoByType(pRt.agent_codein, pRt.currency_code, pRt.show_type, "", pRt.agent_name).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUN_GetSubAgentInfoByType", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public GetAgentByCodeInResult SUN_GetAgentByCodeIn(string pAgentCodeIn, ref string pMsg) {
            GetAgentByCodeInResult _rtn = new GetAgentByCodeInResult();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtn = _dc.GetAgentByCodeIn(pAgentCodeIn).FirstOrDefault();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUN_GetAgentByCodeIn", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        //  Get Sub Agent Detail Latest (下線管理列表-各種類型)
        public List<SUN_GetSubAgentInfoSummaryResult> SUN_GetSubAgentInfoSummary(SUN_AgentInfoSummaryRt pRt, ref string pMsg) {
            List<SUN_GetSubAgentInfoSummaryResult> _rtnList = new List<SUN_GetSubAgentInfoSummaryResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtnList = _dc.SUN_GetSubAgentInfoSummary(pRt.agent_codein, pRt.include_under).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUN_GetSubAgentInfoSummary", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        // 7.2   Get Sub Agent Information (下線管理 – 下線戶口資料)        public SUN_GetAgentInfoResult SUN_GetAgentInfo(string pAgentCodeIn, ref string pMsg) {        
        public SUN_GetAgentInfoResult SUN_GetAgentInfo(string pAgentCodeIn, ref string pMsg) {
            SUN_GetAgentInfoResult _rtn = new SUN_GetAgentInfoResult();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtn = _dc.SUN_GetAgentInfo(pAgentCodeIn).FirstOrDefault();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUN_GetAgentInfo", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }
        // 	8.3.1   Get Sub Agent Level Info (上線列表)
        public List<SUN_GetAgentLevelInfoResult> SUN_GetAgentLevelInfo(SUN_AgentLevelInfoRt pRt, ref string pMsg) {
            List<SUN_GetAgentLevelInfoResult> _rtnList = new List<SUN_GetAgentLevelInfoResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtnList = _dc.SUN_GetAgentLevelInfo(pRt.agent_codein).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUN_GetAgentLevelInfo", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        // 8.4  Get Sub Agent ID Copy  (下線管理 – 下線戶口資料 – 證件副本)
        public SUN_GetAgentPhotoByAgentCodeInWithTypeResult SUN_GetAgentPhotoByAgentCodeInWithType(string pAgentCodeIn, string pType, ref string pMsg) {
            SUN_GetAgentPhotoByAgentCodeInWithTypeResult _rtn = new SUN_GetAgentPhotoByAgentCodeInWithTypeResult();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtn = _dc.SUN_GetAgentPhotoByAgentCodeInWithType(pAgentCodeIn, pType, 20, 1).FirstOrDefault();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUN_GetAgentPhotoByAgentCodeInWithType", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }
        // 8.5   Get Sub Agent Credit (下線管理 – 下線戶口資料 – 批額資料)
        public List<SUN_GetSubAgentCreditResult> SUN_GetSubAgentCredit(SUN_AgentCreditRt pRt, ref string pMsg) {
            List<SUN_GetSubAgentCreditResult> _rtnList = new List<SUN_GetSubAgentCreditResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtnList = _dc.SUN_GetSubAgentCredit(pRt.agent_codein, pRt.currency_code, "").ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUN_GetSubAgentCredit", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }



        // 8.7   Get Sub Agent Penalty List (下線管理 –下線罰息)
        public List<SUN_GetAgentPenaltyLstResult> SUN_GetSubAgentPenalty(SUN_GetAgentPenaltyRt pRt, ref string pMsg) {
            List<SUN_GetAgentPenaltyLstResult> _rtnList = new List<SUN_GetAgentPenaltyLstResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtnList = _dc.SUN_GetAgentPenaltyLst(pRt.agent_codein, pRt.date, pRt.currency_code, pRt.locationgrp).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUN_GetSubAgentPenalty", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        // 8.8   Get IOU Record History (下線管理 –詳細罰息)
        public List<SUN_GetIOURecordHisResult> SUN_GetIOURecordHis(SUN_GetIOURecordHisRt pRt, ref string pMsg) {
            List<SUN_GetIOURecordHisResult> _rtnList = new List<SUN_GetIOURecordHisResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtnList = _dc.SUN_GetIOURecordHis(pRt.reference_no).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUN_GetIOURecordHis", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }
        // 9.1   Get Sub Agent Marker (下線管理 - 下線管理 - 下線貸款/下線營運 / 下線海外)
        public List<SUN_GetSubAgentMarkerResult> SUN_GetSubAgentMarker(SUN_AgentMarkerRt pRt, ref string pMsg) {
            List<SUN_GetSubAgentMarkerResult> _rtnList = new List<SUN_GetSubAgentMarkerResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtnList = _dc.SUN_GetSubAgentMarker(pRt.agent_codein, pRt.currency_code, pRt.iou_type, pRt.include_under).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUN_GetSubAgentMarker", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        // 9.2   Get Sub Agent Rolling (下線管理 - 下線轉碼)
        public List<SUN_GetSubAgentRollingResult> SUN_GetSubAgentRolling(SUN_AgentRollingRt pRt, ref string pMsg) {
            List<SUN_GetSubAgentRollingResult> _rtnList = new List<SUN_GetSubAgentRollingResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtnList = _dc.SUN_GetSubAgentRolling(pRt.agent_codein, pRt.currency_code, pRt.include_under).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUN_GetSubAgentRolling", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }
        //9.3 (part a)  Get Sub Agent IOU Summary(下線管理-貸款概覽)  but  ===> 營運概覽/海外概覽 call SpecialIOUSummary
        public List<SUN_GetIOUSummaryResult> SUN_GetIOUSummary(SUN_GetIOUSummaryRt pRt, ref string pMsg) {
            List<SUN_GetIOUSummaryResult> _rtnList = new List<SUN_GetIOUSummaryResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtnList = _dc.SUN_GetIOUSummary(pRt.agent_codein, "S", pRt.date, pRt.company_no, pRt.cage_codein, pRt.currency_code, pRt.locationgrp).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUN_GetIOUSummary", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }
        //9.3 (part b)  Get Sub Agent IOU Summary 營運概覽/海外概覽 (
        public List<SUN_GetSpecialIOUSummaryResult> SUN_GetSpecialIOUSummary(SUN_GetSpecialIOUSummaryRt pRt, ref string pMsg) {
            List<SUN_GetSpecialIOUSummaryResult> _rtnList = new List<SUN_GetSpecialIOUSummaryResult>();
            string _sType = pRt.iou_type == "O" ? "Y" : pRt.iou_type;
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtnList = _dc.SUN_GetSpecialIOUSummary(pRt.agent_codein, "S", pRt.date, pRt.company_no, pRt.cage_codein, _sType, pRt.currency_code, pRt.locationgrp).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUN_GetSpecialIOUSummary", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }
        // 9.4, 9.5 Get Sub Agent IOU Operate List (下線管理-營運單/海外單)
        public List<SUN_GetSpecialIOUByCageByAgentResult> SUN_GetAgentSPIouList(SUN_GetSpecialIOUByCageByAgentRt pRt, string pType, ref string pMsg) {
            List<SUN_GetSpecialIOUByCageByAgentResult> _rtnList = new List<SUN_GetSpecialIOUByCageByAgentResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtnList = _dc.SUN_GetSpecialIOUByCageByAgent(pRt.agent_codein, pRt.company_no, pRt.date, pType, pRt.currency_code, pRt.locationgrp).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUN_GetAgentSPIouList", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }
        // 9.6 , 9.7 Special IOU Record Detail Y (營運單記錄明細) 
        public List<SUN_GetBorrowerSpecialIouRecordResult> SUN_GetBorrowerSpecialIOURecord(SUN_GetBorrowerSpecialIOURecRt pRt, string pType, ref string pMsg) {
            List<SUN_GetBorrowerSpecialIouRecordResult> _rtnList = new List<SUN_GetBorrowerSpecialIouRecordResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtnList = _dc.SUN_GetBorrowerSpecialIouRecord(pRt.agent_codein, pRt.reference_no, pRt.company_no, pType, pRt.currency_code, pRt.locationgrp).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUN_GetBorrowerSpecialIOURecord", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        // 8.3 Commission from sub agent (下線收益)
        public List<SUN_GetCompCommDrinkDtlByAgentResult> SUN_GetCompCommDrinkDtlByAgent(SUN_GetCompCommDrinkDtlByAgentRt pRt, ref string pMsg) {
            List<SUN_GetCompCommDrinkDtlByAgentResult> _rtnList = new List<SUN_GetCompCommDrinkDtlByAgentResult>();
            try {

                using (WebApiDataContext _dc = new WebApiDataContext(connectionString)) {

                    //Call Month end sp to calculate

                    int? ErrCode = 0;
                    //string _yearMth = "";
                    if (string.IsNullOrEmpty(pRt.yearmth)) {
                        GetCompShiftResult _compShift = _dc.GetCompShift(10, "", "", 20, 1).OrderByDescending(q => q.wYear).ThenByDescending(q => q.wMonth).FirstOrDefault();
                        //_yearMth = _compShift.wYear + _compShift.wMonth;
                        pRt.yearmth = _compShift.wYear + _compShift.wMonth;
                    }

                    MthEndInfoGenerate(pRt.yearmth, pRt.agent_codein, 1000000000, ref ErrCode, ref pMsg);
                    if (pMsg == "OK") {
                        _dc.CommandTimeout = 180;
                        pMsg = "";
                        _rtnList = _dc.SUN_GetCompCommDrinkDtlByAgent(pRt.company_no, pRt.yearmth, pRt.agent_codein, pRt.dnagent_codein, pRt.select_type, pRt.currency_code, pRt.locationgrp).ToList();
                        pMsg = "OK";
                    }
                }

            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUN_GetCompCommDrinkDtlByAgent", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }
        // Agent Commission by Company (下線帳戶) 
        public List<SUN_GetAgentCommByCompResult> SUN_GetAgentCommByComp(SUN_GetAgentCommByCompRt pRt, ref string pMsg) {
            List<SUN_GetAgentCommByCompResult> _rtnList = new List<SUN_GetAgentCommByCompResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtnList = _dc.SUN_GetAgentCommByComp(0, pRt.yearmth, pRt.agent_codein, pRt.dnagent_codein, pRt.currency_code, pRt.locationgrp).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUN_GetAgentCommByComp", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        // 9.1 Get Code Dict 
        public List<SUN_GetCodeDictResult> SUN_GetCodeDict(SUN_GetCodeDictRt pRt, ref string pMsg) {
            List<SUN_GetCodeDictResult> _rtnList = new List<SUN_GetCodeDictResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtnList = _dc.SUN_GetCodeDict(pRt.key, pRt.lang).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUN_GetCodeDict", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        //10.1  MD Win Loss      MD  殺數報表  (Data Set Winloss Info)
        public List<GetRptMDWinLossInfoResult> SUN_GetRptMDWinLossInfo(SUN_GetAgentMDWinLossRt pRt, ref string pMsg) {
            List<GetRptMDWinLossInfoResult> _rtnList = new List<GetRptMDWinLossInfoResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtnList = _dc.GetRptMDWinLossInfo(pRt.agent_codein, pRt.showsublevel).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUN_GetRptMDWinLossInfo", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        //10.1  MD Win Loss      MD  殺數報表  (Data Set Credit)
        public List<GetAgentCredit_AgentCodeInResult> SUN_GetAgentCredit(SUN_GetAgentMDWinLossRt pRt, ref string pMsg) {
            List<GetAgentCredit_AgentCodeInResult> _rtnList = new List<GetAgentCredit_AgentCodeInResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtnList = _dc.GetAgentCredit_AgentCodeIn(pRt.agent_codein, "", "MD").ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUN_GetAgentCredit", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        //10.1  MD Win Loss      MD  殺數報表  (Data Set WinLoss Detail)
        public List<SUN_GetAgentMDWinLossMthDtlResult> SUN_GetAgentMDWinLossMthDtl(SUN_GetAgentMDWinLossRt pRt, ref string pMsg) {
            List<SUN_GetAgentMDWinLossMthDtlResult> _rtnList = new List<SUN_GetAgentMDWinLossMthDtlResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _dc.CommandTimeout = 180;
                    _rtnList = _dc.SUN_GetAgentMDWinLossMthDtl(pRt.agent_codein, pRt.showsublevel).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUN_GetAgentMDWinLossMthDtl", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }
        //11.1  MD Agent Data    MD 客人數報表  (Data Set Agent Info)
        public List<GetRptAgentDataResult> SUN_GetRptAgentData(SUN_GetAgentMDDataRt pRt, ref string pMsg) {
            List<GetRptAgentDataResult> _rtnList = new List<GetRptAgentDataResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _dc.CommandTimeout = 180;
                    _rtnList = _dc.GetRptAgentData(pRt.agent_codein).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUN_GetRptAgentData", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }
        //11.1  MD Agent Data    MD 客人數報表  (Data Set Agent Summary)
        public List<GetAgentSummary_ForAgentDataRptResult> SUN_GetAgentSummary_ForAgentDataRpt(SUN_GetAgentMDDataRt pRt, ref string pMsg) {
            List<GetAgentSummary_ForAgentDataRptResult> _rtnList = new List<GetAgentSummary_ForAgentDataRptResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtnList = _dc.GetAgentSummary_ForAgentDataRpt("", "", "", "", pRt.agent_codein, "").ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUN_GetAgentSummary_ForAgentDataRpt", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }
        //11.1  MD Agent Data    MD 客人數報表  (Data Set Credit Tran)
        public List<GetCreditTran_ForAgentDataRptResult> SUN_GetCreditTran_ForAgentDataRpt(SUN_GetAgentMDDataRt pRt, ref string pMsg) {
            List<GetCreditTran_ForAgentDataRptResult> _rtnList = new List<GetCreditTran_ForAgentDataRptResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtnList = _dc.GetCreditTran_ForAgentDataRpt(pRt.agent_codein).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUN_GetCreditTran_ForAgentDataRpt", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }
        public List<GetAgentYearMonthResult> SUN_GetAgentYearMonth(SUN_GetAgentMDDataRt pRt, ref string pMsg) {
            List<GetAgentYearMonthResult> _rtnList = new List<GetAgentYearMonthResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtnList = _dc.GetAgentYearMonth(pRt.agent_codein).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUN_GetAgentYearMonth", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        #endregion

        #region WebAPI.TG
        // Travel Global (TG) 1.1
        public List<TG_GetAgentBalResult> TG_GetAgentBal(TG_GetAgentBalRt pRt, ref string pMsg) {
            List<TG_GetAgentBalResult> _rtn = new List<TG_GetAgentBalResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtn = _dc.TG_GetAgentBal(pRt.AgentId).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("TG_GetAgentBal", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        // Travel Global (TG) - 1.2 Get Request ID Remain Time
        public TG_GetRequestIDRemainTimeResult TG_GetRequestIDRemainTime(TG_GetRequestIDRemainTimeRt pRt, ref int? pCode, ref string pMsg) {
            TG_GetRequestIDRemainTimeResult _rtn = new TG_GetRequestIDRemainTimeResult();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtn = _dc.TG_GetRequestIDRemainTime(pRt.RequestId, ref pCode, ref pMsg).FirstOrDefault();
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("TG_GetRequestIDRemainTime", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }



        #endregion

        #region WebAPI.EMI
        // EMI
        public EMI_GetAvailableBalByCardNoResult EMI_GetAvailableBalByCardNo(EMI_GetAvailableBalRt pRt, ref string pMsg) {
            EMI_GetAvailableBalByCardNoResult _rtn = new EMI_GetAvailableBalByCardNoResult();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtn = _dc.EMI_GetAvailableBalByCardNo(pRt.pCardNo).FirstOrDefault();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("EMI_GetAvailableBalByCardNo", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public EMI_SetUsrChipTranWithdrawResult EMI_SetUsrChipTranWithdraw(EMI_SetUsrChipTranWithdrawRt pRt, ref int? _errCode, ref string pMsg) {
            EMI_SetUsrChipTranWithdrawResult _rtn = new EMI_SetUsrChipTranWithdrawResult();
            var _tmp = new List<EMI_SetUsrChipTranWithdrawRt>();
            _tmp.Add(pRt);

            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<EMI_SetUsrChipTranWithdrawRt>(_tmp).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _rtn = _dc.EMI_SetUsrChipTranWithdraw(pXML, pRt.pTxToken, ref _errCode, ref pMsg).FirstOrDefault();
                }
                var _json = JsonConvert.SerializeObject(pRt);
                WriteApiLog(95, "EMI/V1/PerformExpense", _json, "", "I", "EMI", string.Concat("ErrorCode : ", _errCode, " Msg : ", pMsg), 0, "C");
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("EMI_SetUsrChipTranWithdraw", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public EMI_SetUsrChipRollBackResult EMI_SetUsrChipRollBack(EMI_SetUsrChipRollBackRt pRt, ref string pMsg) {
            EMI_SetUsrChipRollBackResult _rtn = new EMI_SetUsrChipRollBackResult();
            int? _errCode = 0;
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtn = _dc.EMI_SetUsrChipRollBack(pRt.pTxToken, ref _errCode, ref pMsg).FirstOrDefault();
                }
                var _json = JsonConvert.SerializeObject(pRt);
                WriteApiLog(95, "EMI/V1/ReverseExpense", _json, "", "I", "EMI", string.Concat("ErrorCode : ", _errCode, " Msg : ", pMsg), 0, "C");
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("EMI_SetUsrChipRollBack", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        #endregion

        #region WebAPI.CRMDB
        // CRM Dashboard (CRMDB)
        public List<CRMDB_GetAgentInfoResult> CRMDB_GetAgentInfo(CRMDB_GetAgentInfoRt pRt, ref string pMsg) {
            List<CRMDB_GetAgentInfoResult> _rtn = new List<CRMDB_GetAgentInfoResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtn = _dc.CRMDB_GetAgentInfo(pRt.AgentCodeIn).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("CRMDB_GetAgentInfo", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }
        public List<CRMDB_GetAgentRelatedAccountResult> CRMDB_GetAgentRelatedAccount(CRMDB_GetAgentRelatedAccountRt pRt, ref string pMsg) {
            List<CRMDB_GetAgentRelatedAccountResult> _rtn = new List<CRMDB_GetAgentRelatedAccountResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtn = _dc.CRMDB_GetAgentRelatedAccount(pRt.AgentCodeIn).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("CRMDB_GetAgentRelatedAccount", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }
        public List<CRMDB_GetAgentTreeViewResult> CRMDB_GetAgentTreeView(CRMDB_GetAgentTreeViewRt pRt, ref string pMsg) {
            List<CRMDB_GetAgentTreeViewResult> _rtn = new List<CRMDB_GetAgentTreeViewResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtn = _dc.CRMDB_GetAgentTreeView(pRt.AgentCodeIn).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("CRMDB_GetAgentTreeView", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }
        public List<CRMDB_GetAgentHSCheckInResult> CRMDB_GetAgentHSCheckIn(CRMDB_GetAgentHSCheckInRt pRt, ref string pMsg) {
            List<CRMDB_GetAgentHSCheckInResult> _rtn = new List<CRMDB_GetAgentHSCheckInResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtn = _dc.CRMDB_GetAgentHSCheckIn(pRt.AgentCodeIn, pRt.Period, pRt.NumberOfMonths, pRt.CompNo).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("CRMDB_GetAgentHSCheckIn", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public List<CRMDB_GetAgentHSRollingResult> CRMDB_GetAgentHSRolling(CRMDB_GetAgentHSRollingRt pRt, ref string pMsg) {
            List<CRMDB_GetAgentHSRollingResult> _rtn = new List<CRMDB_GetAgentHSRollingResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtn = _dc.CRMDB_GetAgentHSRolling(pRt.AgentCodeIn, pRt.Period, pRt.NumberOfMonths).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("CRMDB_GetAgentHSRolling", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public List<CRMDB_GetAgentHSExpenseResult> CRMDB_GetAgentHSExpense(CRMDB_GetAgentHSExpenseRt pRt, ref string pMsg) {
            List<CRMDB_GetAgentHSExpenseResult> _rtn = new List<CRMDB_GetAgentHSExpenseResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtn = _dc.CRMDB_GetAgentHSExpense(pRt.AgentCodeIn, pRt.Period, pRt.NumberOfMonths).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("CRMDB_GetAgentHSExpense", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public List<CRMDB_GetAgentHSWinLossResult> CRMDB_GetAgentHSWinLoss(CRMDB_GetAgentHSWinLossRt pRt, ref string pMsg) {
            List<CRMDB_GetAgentHSWinLossResult> _rtn = new List<CRMDB_GetAgentHSWinLossResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtn = _dc.CRMDB_GetAgentHSWinLoss(pRt.AgentCodeIn).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("CRMDB_GetAgentHSWinLoss", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public List<CRMDB_GetAgentHSCreditResult> CRMDB_GetAgentHSCredit(CRMDB_GetAgentHSCreditRt pRt, ref string pMsg) {
            List<CRMDB_GetAgentHSCreditResult> _rtn = new List<CRMDB_GetAgentHSCreditResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtn = _dc.CRMDB_GetAgentHSCredit(pRt.AgentCodeIn).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("CRMDB_GetAgentHSCredit", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }
        public List<CRMDB_GetAgentInHouseSummaryResult> CRMDB_GetAgentInHouseSummary(CRMDB_GetAgentInHouseSummaryRt pRt, ref string pMsg) {
            List<CRMDB_GetAgentInHouseSummaryResult> _rtn = new List<CRMDB_GetAgentInHouseSummaryResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtn = _dc.CRMDB_GetAgentInHouseSummary(pRt.AgentCodeIn, pRt.LastCheckInTran).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("CRMDB_GetAgentInHouseSummary", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }
        public List<CRMDB_GetAgentLastTranResult> CRMDB_GetAgentLastTran(CRMDB_GetAgentLastTranRt pRt, ref string pMsg) {
            List<CRMDB_GetAgentLastTranResult> _rtn = new List<CRMDB_GetAgentLastTranResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtn = _dc.CRMDB_GetAgentLastTran(pRt.AgentCodeIn).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("CRMDB_GetAgentLastTran", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }
        public List<CRMDB_GetAgentCheckInByCageResult> CRMDB_GetAgentCheckInByCage(CRMDB_GetAgentCheckInByCageRt pRt, ref string pMsg) {
            List<CRMDB_GetAgentCheckInByCageResult> _rtn = new List<CRMDB_GetAgentCheckInByCageResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtn = _dc.CRMDB_GetAgentCheckInByCage(pRt.AgentCodeIn).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("CRMDB_GetAgentCheckInByCage", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }
        public List<CRMDB_GetAgentFollowResult> CRMDB_GetAgentFollow(CRMDB_GetAgentFollowRt pRt, ref string pMsg) {
            List<CRMDB_GetAgentFollowResult> _rtn = new List<CRMDB_GetAgentFollowResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtn = _dc.CRMDB_GetAgentFollow(pRt.AgentCodeIn).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("CRMDB_GetAgentFollow", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        #endregion





        // Customer External Rolling
        public List<SetProcessCustExternalRollResult> SetProcessCustExternalRoll(SetProcessCustExternalRollRt pRt, ref int? pErrCode, ref string pMsg, ref long? pCustomerRid, ref long? pCustExternalRollRid) {
            try {
                List<SetProcessCustExternalRollResult> _lst = new List<SetProcessCustExternalRollResult>();
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<SetProcessCustExternalRollModel>(pRt.wLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _lst = _dc.SetProcessCustExternalRoll(pXML, pRt.bActionType, pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg, ref pCustomerRid, ref pCustExternalRollRid).ToList();
                }
                //pMsg = string.IsNullOrEmpty(pMsg) ? "OK" : pMsg;
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _lst;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetProcessCustExternalRoll", _ex);
                throw new Exception(_ex.Message);
            }
        }
        public List<SetAgentCardApplicationResult> SetAgentCardApplication(SetAgentCardApplicationRt pRt, ref int? pErrCode, ref string pMsg) {
            try {
                List<SetAgentCardApplicationResult> _lst = new List<SetAgentCardApplicationResult>();
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetAgentCardApplication_ByRowIDResult>(pRt.pAgentCardApplicationData).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _lst = _dc.SetAgentCardApplication(pXML, pRt.bActionType, pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();
                }

                // pMsg = (pMsg == "" ? "OK" : pMsg);
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }

                return _lst;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetAgentCardApplication", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetAgentCard_ByCardCodeInResult> GetAgentCard_ByCardCodeIn(string pCardCodeIn, string pAgentCodeIn = "") {
            List<GetAgentCard_ByCardCodeInResult> _rtn = new List<GetAgentCard_ByCardCodeInResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtn = _dc.GetAgentCard_ByCardCodeIn(pCardCodeIn, pAgentCodeIn).ToList();
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetAgentCard_ByCardCodeIn", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public List<GetAgentCardApplication_ByRowIDResult> GetAgentCardApplication_ByRowID(long RowId) {
            List<GetAgentCardApplication_ByRowIDResult> _rtn = new List<GetAgentCardApplication_ByRowIDResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtn = _dc.GetAgentCardApplication_ByRowID(RowId).ToList();
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetAgentCardApplication_ByRowID", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public List<SetAgentCardResult> SetAgentCard_BNU(SetAgentCard_BNURt pRt, ref int? pErrCode, ref string pMsg) {
            try {
                List<SetAgentCardResult> _lst = new List<SetAgentCardResult>();
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetAgentCard_ByCardCodeInResult>(pRt.wLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _lst = _dc.SetAgentCard(pXML, pRt.bActionType, pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();
                }

                // pMsg = (pMsg == "" ? "OK" : pMsg);
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }

                return _lst;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetAgentCard_BNU", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetAgentCardApplication_ByCardCodeInResult> GetAgentCardApplication_ByCardCodeIn(string pCardCodeIn, char pApplicationType, char pStatus) {
            List<GetAgentCardApplication_ByCardCodeInResult> _rtn = new List<GetAgentCardApplication_ByCardCodeInResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtn = _dc.GetAgentCardApplication_ByCardCodeIn(pCardCodeIn, pApplicationType, pStatus).ToList();
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetAgentCardApplication_ByCardCodeIn", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public List<BNU_SetExpTranResult> BNU_SetExpTran(BNU_SetExpRt pRt, ref long? pRowID, ref int? pErrCode, ref string pErrMsg) {
            List<BNU_SetExpTranResult> _rtnList = new List<BNU_SetExpTranResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString)) {
                    _rtnList = _dc.BNU_SetExpTran(pRt.acsId, pRt.btmSysId, pRt.compNo, pRt.agentCodeIn, pRt.custName, pRt.expDatetime, pRt.invoiceDatetime, pRt.currency,
                                    pRt.paymentMethod, pRt.expAmount, pRt.refAmount, pRt.referenceNo, pRt.memberNo, pRt.extUpdBy, pRt.remark,
                                    ref pRowID, ref pErrCode, ref pErrMsg).ToList();
                }
            } catch (Exception _ex) {
                pErrMsg = _ex.Message;
                AcsUtils.WriteEvtLog("BNU_SetExpTran", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public void SetPushData_APICall(UpdateStatusModel pModel, SC_GetTelRequestResult pTelRequest, string pMessage = "") {
            using (WebApiDataContext _dc = new WebApiDataContext(connectionString)) {
                SetPushData(pModel, pTelRequest, _dc, pMessage);
            }
        }

        private void SetPushData(UpdateStatusModel pModel, SC_GetTelRequestResult pTelRequest, WebApiDataContext pDc, string pMessage = "") {

            XElement _XML = null;
            string _XMLStr = "";

            //Set ePushData
            List<PushDataDBModel> _lst = new List<PushDataDBModel>();
            PushDataDBModel _data = pModel.GetInsertData();
            _data.wTarget = pTelRequest.wTelExt_In;
            _data.wKey = pModel.guid;
            _data.wDetails = Newtonsoft.Json.JsonConvert.SerializeObject(pModel);
            _data.wStatusCode = pModel.status;
            string _statusMessage = (pModel.status.Length == 3 || new string[] { "1000", "1200" }.Contains(pModel.status)) ? pMessage : (pDc.CISCO_GetLookUpLang("CISCO_STATUS", pModel.status, "zh-TW").Select(s => s.wTitle).FirstOrDefault() ?? "");
            _data.wValue = "STATUS" + "|" + pModel.guid + "|" + pTelRequest.wTelExt_In + "|" + pModel.status + "|" + pModel.pwd + "|" + _statusMessage + "|" + DateTime.Now.ToString(ConstantString.STR_DATETIME);

            _lst.Add(_data);

            _XMLStr = Transform.ToXML(_lst).InnerXml;
            _XML = XElement.Parse(_XMLStr);

            int? _code = -1;
            string _msg = "";
            long? _rsltRID = -1;

            pDc.SetPushData(_XML, 'I', 0, "", ref _code, ref _msg, ref _rsltRID);
        }

        public List<OP_SetDocumentResult> OP_SetDocument(OP_SetDocumentRt pRt, ref string pMsg) {
            int? pErrCode = 0;
            try {
                List<OP_SetDocumentResult> _lst = new List<OP_SetDocumentResult>();
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<OpDocumentModel>(pRt.pDocumentModel).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _lst = _dc.OP_SetDocument(pXML, pRt.bActionType, pRt.bMainCompNo, new System.Data.Linq.Binary(pRt.pByteFile), pRt.pFromRollex, pRt.pNonceToken, ref pErrCode, ref pMsg).ToList();
                }
                pMsg = string.IsNullOrEmpty(pMsg) ? "OK" : pMsg;
                return _lst;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("OP_SetDocument", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public int OP_SetExt_EOperateTranInsertUpdate(OP_SetExt_EOperateTranInsertUpdateRt pRt, ref int? pGameSiteCode, ref string pLocationCode, ref long? pNewLocaionGrpRid, ref int? pErrCode, ref string pMsg) {
            var _rtn = 0;
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _dc.OP_SetExt_EOperateTranInsertUpdate(pRt.pOperateSite, pRt.pOperateSiteTax, pRt.pUserLineGrp, pRt.pGameSite, pRt.pLocationGrpRid, ref pGameSiteCode, ref pLocationCode, ref pNewLocaionGrpRid, ref pErrCode, ref pMsg);
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtn;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                _rtn = -1;
                AcsUtils.WriteEvtLog("OP_SetExt_EOperateTranInsertUpdate", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<OP_GetValue_GetOperateLocationGrpLstResult> OP_GetValue_GetOperateLocationGrpLst(OP_GetValue_GetOperateLocationGrpLstRt pRt, ref string pMsg) {
            try {
                List<OP_GetValue_GetOperateLocationGrpLstResult> _lst = new List<OP_GetValue_GetOperateLocationGrpLstResult>();
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _lst = _dc.OP_GetValue_GetOperateLocationGrpLst(pRt.pRowID, pRt.pTitle, pRt.pActive, pRt.pType, pRt.bSort, pRt.bPageNum, pRt.bPageSize).ToList();
                }
                pMsg = string.IsNullOrEmpty(pMsg) ? "OK" : pMsg;
                return _lst;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("OP_GetValue_GetOperateLocationGrpLst", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<OP_GetValue_GetOperateLocationGrpDtlResult> OP_GetValue_GetOperateLocationGrpDtl(List<OperateLocationMappingModel> pRt, ref string pMsg) {
            try {
                List<OP_GetValue_GetOperateLocationGrpDtlResult> _lst = new List<OP_GetValue_GetOperateLocationGrpDtlResult>();
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt.FirstOrDefault());
                    string bSort = pRt.Select(s => s.bSort).FirstOrDefault();
                    int bPageNum = pRt.Select(s => s.bPageNum).FirstOrDefault();
                    int bPageSize = pRt.Select(s => s.bPageSize).FirstOrDefault();
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<OperateLocationMappingModel>(pRt).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _lst = _dc.OP_GetValue_GetOperateLocationGrpDtl(pXML, bSort, bPageNum, bPageSize).ToList();
                }
                pMsg = string.IsNullOrEmpty(pMsg) ? "OK" : pMsg;
                return _lst;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("OP_GetValue_GetOperateLocationGrpDtl", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public int OP_SetOperateLocationGrp(OP_SetOperateLocationGrpRt pRt, ref string pGameSiteCode, ref string pMsg) {
            int? _errCode = -1;

            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<OP_GetValue_GetOperateLocationGrpLstResult>(pRt.pLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _errCode = _dc.OP_SetOperateLocationGrp(pXML, pRt.bActionType, pRt.bMainCompNo, pRt.bNonceToken, ref pGameSiteCode, ref _errCode, ref pMsg);

                    if (string.IsNullOrEmpty(pMsg)) {
                        pMsg = "OK";
                    }
                    return _errCode ?? 0;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("OP_SetOperateLocationGrp", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<OP_GetOperateGameSiteLstResult> OP_GetOperateGameSiteLst(ref string pMsg) {
            try {
                List<OP_GetOperateGameSiteLstResult> _lst = new List<OP_GetOperateGameSiteLstResult>();
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString)) {
                    //_dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _lst = _dc.OP_GetOperateGameSiteLst().ToList();
                }
                pMsg = string.IsNullOrEmpty(pMsg) ? "OK" : pMsg;
                return _lst;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("OP_GetOperateGameSiteLst", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<OP_GetValue_GetOperateTranStaffResult> OP_GetValue_GetOperateTranStaff(OP_GetValue_GetOperateTranStaffRt pRt, ref string pMsg) {
            try {
                List<OP_GetValue_GetOperateTranStaffResult> _lst = new List<OP_GetValue_GetOperateTranStaffResult>();
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<OpCodeKeyModel>(pRt.pKeyLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _lst = _dc.OP_GetValue_GetOperateTranStaff(pXML, pRt.pOperateLocationGrp).ToList();
                }
                pMsg = string.IsNullOrEmpty(pMsg) ? "OK" : pMsg;
                return _lst;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("OP_GetValue_GetOperateTranStaff", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public bool OP_CheckCompanyCompNo(OP_CheckCompanyCompNoRt pRt, ref string pMsg) {
            bool? _rtnCode = false;

            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _dc.OP_CheckCompanyCompNo(pRt.pCode, ref _rtnCode);

                    if (string.IsNullOrEmpty(pMsg)) {
                        pMsg = "OK";
                    }
                    return _rtnCode ?? false;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("OP_CheckCompanyCompNo", _ex);
                throw new Exception(_ex.Message);
            }
        }




        public List<CISCO_GetLookUpLangResult> CISCO_GetLookUpLang(string pType, string pCode, string pLang) {
            List<CISCO_GetLookUpLangResult> _rtnList = new List<CISCO_GetLookUpLangResult>();

            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString)) {
                    _rtnList = _dc.CISCO_GetLookUpLang(pType, pCode, pLang).ToList();

                    return _rtnList;
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("CISCO_GetLookUpLang", _ex);
                throw new Exception(_ex.Message);
            }
        }



        public List<OP_CheckBeforeSetCustomerResult> OP_CheckBeforeSetCustomer(OP_CheckBeforeSetCustomerRt prt, ref string pMsg) {
            List<OP_CheckBeforeSetCustomerResult> _rtnList = new List<OP_CheckBeforeSetCustomerResult>();
            int? pErrCode = 0;
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString)) {
                    _rtnList = _dc.OP_CheckBeforeSetCustomer(XElement.Parse(prt.pXMLStr), prt.bActionType, prt.bMainCompNo, prt.bNonceToken, ref pErrCode, ref pMsg).ToList();
                }

                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }

            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("OP_CheckBeforeSetCustomer", _ex);
                throw new Exception(_ex.Message);
            }

            return _rtnList;
        }

        public int OP_SetCustomer(OP_SetCustomerRt pRt, ref string pMsg) {
            int? _errCode = -1;
            long? pRtnRowID = 0;

            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    pXML = XElement.Parse(pRt.pXMLStr);
                    _dc.OP_SetCustomer(pXML, pRt.bActionType, pRt.bMainCompNo, pRt.bNonceToken, pRt.pRtnTable, ref pRtnRowID, ref _errCode, ref pMsg);

                    if (string.IsNullOrEmpty(pMsg)) {
                        pMsg = "OK";
                    }
                    return _errCode ?? 0;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("OP_SetCustomer", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<OP_GetValue_SetCustomerResult> OP_GetValue_SetCustomer(OP_GetValue_ByTableCodeKeyListRt pRt, ref string pMsg) {
            List<OP_GetValue_SetCustomerResult> _rtnList = null;
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement _pXml;
                    string _pXmlStr = Transform.ToXML<OpTableCodeKeyModel>(pRt.pOpTableKeyList).InnerXml;
                    _pXml = XElement.Parse(_pXmlStr);
                    _rtnList = _dc.OP_GetValue_SetCustomer(_pXml).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("OP_GetValue_SetCustomer", _ex);
                throw new Exception(_ex.Message);
            }
        }

        private void MthEndInfoGenerate(string pYearMth, string pAgentCodeIn, long pUpdBy, ref int? pErrCode, ref string pMsg) {
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString)) {
                    _dc.CommandTimeout = 180;
                    for (int i = 0; i < 10; i++) {
                        _dc.SetMthEndInfo(10, pYearMth, pAgentCodeIn, "", "H", "Y", "Y", "1", "ALL", 1, 0, null, pUpdBy, ref pErrCode, ref pMsg);
                        if (pMsg == "OK") {
                            break;
                        } else {
                            System.Threading.Thread.Sleep(5000);
                        }
                    }
                }
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("MthEndInfoGenerate", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<LIMO_SetExpTran_UpdateResult> LIMO_SetExpTranUpdate(LIMO_SetExpTranUpdateRt pRt, ref string pMsg) {
            int? _errCode = -1;
            List<LIMO_SetExpTran_UpdateResult> _rt = new List<LIMO_SetExpTran_UpdateResult>();

            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString)) {
                    _dc.CommandTimeout = 180;

                    List<LIMO_ExpTranUpdateModel> _lst = new List<LIMO_ExpTranUpdateModel>();
                    _lst.Add(new LIMO_ExpTranUpdateModel() { wRemark = pRt.Remark, wVoucherNo = pRt.ReferenceNo });

                    XElement _pXml;
                    string _pXmlStr = Transform.ToXML<LIMO_ExpTranUpdateModel>(_lst).InnerXml;
                    _pXml = XElement.Parse(_pXmlStr);
                    _rt = _dc.LIMO_SetExpTran_Update(pRt.AcsId, pRt.LimoSysId, pRt.CompNo, _pXml, ref _errCode, ref pMsg).ToList();
                    if (string.IsNullOrEmpty(pMsg)) {
                        pMsg = "OK";
                    }
                    return _rt;
                }
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("LIMO_SetExpTranUpdate", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public int LIMO_SetProcessLimoOrder(LIMO_SetProcessLimoOrderRt pRt, ref string pMsg) {
            int? _errCode = -1;
            int _rtn = 0;
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString)) {
                    _dc.CommandTimeout = 180;
                    int? _mainCompNo;
                    List<LIMO_SetProcessLimoOrderBaseModel> _lst = new List<LIMO_SetProcessLimoOrderBaseModel>();
                    List<LIMO_SetProcessLimoOrderDtlModel> _dtlList = new List<LIMO_SetProcessLimoOrderDtlModel>();
                    if (pRt.wLimoOrderLst == null || pRt.wLimoOrderLst.Count() == 0) {
                        _rtn = 1001;
                        pMsg = "wLimoOrderLst 的參數為NULL";
                        return _rtn;
                    }
                    _lst = pRt.wLimoOrderLst.Cast<LIMO_SetProcessLimoOrderBaseModel>().ToList();
                    foreach (var item in pRt.wLimoOrderLst) {
                        if (item.wLimoOrderDtlLst != null && item.wLimoOrderDtlLst.Count() > 0) {
                            item.wLimoOrderDtlLst.ForEach(s => s.wCreateDateTime = item.wCreateDateTime);//LIMO那邊暫時沒有這個，所以直接用訂單的
                            item.wLimoOrderDtlLst.ForEach(s => s.wUpdDt = item.wUpdDt);//LIMO那邊暫時沒有這個，所以直接用訂單的
                            item.wLimoOrderDtlLst.ForEach(s => s.wUpdBy = item.wUpdBy);//LIMO那邊暫時沒有這個，所以直接用訂單的
                            _dtlList.AddRange(item.wLimoOrderDtlLst);
                        }
                    }
                    /*
                    _lst.Add(new LIMO_SetProcessLimoOrderModel() {
                        RowID = pRt.RowID,
                        wOrderID = pRt.wOrderID,
                        wAgentCodeIn = pRt.wAgentCodeIn,
                        wServiceTime = pRt.wServiceTime,
                        wStartDate = pRt.wStartDate,
                        wEndDate = pRt.wEndDate,
                        wPlateNo = pRt.wPlateNo,
                        wDomainCd = pRt.wDomainCd,
                        wPassengerLst = pRt.wPassengerLst,
                        wNumPassengers = pRt.wNumPassengers,
                        wStatus = pRt.wStatus,
                        wCreateDateTime = pRt.wCreateDateTime,
                        wUpdDt = pRt.wUpdDt,
                        wUpdBy = pRt.wUpdBy,
                        wRecordState = pRt.wRecordState
                    });
                    */

                    XElement _pXml;
                    XElement _pXmlLimoOrderDtl;
                    string _pXmlStr = Transform.ToXML<LIMO_SetProcessLimoOrderBaseModel>(_lst).InnerXml;
                    /*
                    if (pRt.wLimoOrderDtlLst == null) {
                        pRt.wLimoOrderDtlLst = new List<LIMO_SetProcessLimoOrderDtlModel>();
                    }
                    pRt.wLimoOrderDtlLst.ForEach(s => s.wCreateDateTime = pRt.wCreateDateTime);//LIMO那邊暫時沒有這個，所以直接用訂單的
                    pRt.wLimoOrderDtlLst.ForEach(s => s.wUpdDt = pRt.wUpdDt);//LIMO那邊暫時沒有這個，所以直接用訂單的
                    pRt.wLimoOrderDtlLst.ForEach(s => s.wUpdBy = pRt.wUpdBy);//LIMO那邊暫時沒有這個，所以直接用訂單的
                    */
                    string _pXmlLimoOrderDtlStr = Transform.ToXML<LIMO_SetProcessLimoOrderDtlModel>(_dtlList).InnerXml;
                    _pXml = XElement.Parse(_pXmlStr);
                    _pXmlLimoOrderDtl = XElement.Parse(_pXmlLimoOrderDtlStr);
                    _mainCompNo = _lst.Select(s => s.wMainCompNo).FirstOrDefault();
                    _rtn = _dc.LIMO_SetProcessLimoOrder(_pXml, _pXmlLimoOrderDtl, 0, _mainCompNo, "", ref _errCode, ref pMsg);
                    if (string.IsNullOrEmpty(pMsg)) {
                        pMsg = "OK";
                    }
                    return _rtn;
                }
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                _rtn = -1;
                AcsUtils.WriteEvtLog("LIMO_SetProcessLimoOrder", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public DateTime? LIMO_GetLimoOrderMaxUpdDt(ref string pMsg) {
            DateTime? _rtn = null;
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _dc.LIMO_GetLimoOrderMaxUpdDt(ref _rtn);
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("LIMO_GetLimoOrderMaxUpdDt", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public int OP_SetExt_EOPTranDtlSection(OP_SetExt_EOPTranDtlSectionRt pRt, ref string pMsg) {
            var _rtn = 0;
            int? _errCode = 0;
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement _pXml;
                    string _pXmlStr = Transform.ToXML<OP_SetExt_EOPTranDtlSectionResult>(pRt.pLst).InnerXml;
                    _pXml = XElement.Parse(_pXmlStr);
                    _dc.OP_SetExt_EOPTranDtlSection(_pXml, pRt.bMainCompNo, ref _errCode, ref pMsg);
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, _errCode)) {
                    pMsg = "OK";
                }
                return _rtn;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                _rtn = -1;
                AcsUtils.WriteEvtLog("OP_SetExt_EOPTranDtlSection", _ex);
                throw new Exception(_ex.Message);
            }
        }

        //10.1  MD Win Loss  V2    MD  殺數報表 V2 (Data Set Winloss Info)
        public List<GetRptMDWinLossInfoV2Result> SUN_GetRptMDWinLossInfoV2(SUN_GetAgentMDWinLossRt pRt, ref string pMsg) {
            List<GetRptMDWinLossInfoV2Result> _rtnList = new List<GetRptMDWinLossInfoV2Result>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtnList = _dc.GetRptMDWinLossInfoV2(pRt.agent_codein, pRt.showsublevel).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetRptMDWinLossInfoV2", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        //10.1  MD Win Loss V2     MD  殺數報表 V2  (Data Set Credit)
        public List<GetAgentCredit_AgentCodeIn_V2Result> SUN_GetAgentCreditV2(SUN_GetAgentMDWinLossRt pRt, ref string pMsg) {
            List<GetAgentCredit_AgentCodeIn_V2Result> _rtnList = new List<GetAgentCredit_AgentCodeIn_V2Result>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtnList = _dc.GetAgentCredit_AgentCodeIn_V2(pRt.agent_codein, "", "MD").ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetAgentCredit_AgentCodeIn_V2", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }


        //10.1  MD Win Loss V2     MD  殺數報表 V2  (Data Set Credit Preset)
        public List<GetAgentCreditPreset_AgentCodeInResult> GetAgentCreditPreset_AgentCodeIn(SUN_GetAgentMDWinLossRt pRt, ref string pMsg) {
            List<GetAgentCreditPreset_AgentCodeInResult> _rtnList = new List<GetAgentCreditPreset_AgentCodeInResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtnList = _dc.GetAgentCreditPreset_AgentCodeIn(pRt.agent_codein).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetAgentCreditPreset_AgentCodeIn", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        //10.1  MD Win Loss V2     MD  殺數報表 V2  (Data Set MD Label)
        public List<GetRptMDLabelResult> GetRptMDLabel(SUN_GetAgentMDWinLossRt pRt, ref string pMsg) {
            List<GetRptMDLabelResult> _rtnList = new List<GetRptMDLabelResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtnList = _dc.GetRptMDLabel(pRt.agent_codein).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetRptMDLabel", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        //10.1  MD Win Loss V2     MD  殺數報表 V2  (Data Set Contact Count)
        public List<GetAgentContactCountResult> GetAgentContactCount(string pAgentCodeIn, string pLang) {
            List<GetAgentContactCountResult> _rtnList = new List<GetAgentContactCountResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtnList = _dc.GetAgentContactCount(pAgentCodeIn, pLang).ToList();
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetAgentContactCount", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        //10.1  MD Win Loss V2     MD  殺數報表 V2  (Data Set Contact Dtl)
        public List<GetAgentContactDtlResult> GetAgentContactDtl(string pAgentCodeIn, int pRecordCnt, string pLang) {
            List<GetAgentContactDtlResult> _rtnList = new List<GetAgentContactDtlResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtnList = _dc.GetAgentContactDtl(pAgentCodeIn, pRecordCnt, pLang).ToList();
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetAgentContactDtl", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetRptMDLastCheckInResult> GetRptMDLastCheckIn(string pAgentCodeIn) {
            List<GetRptMDLastCheckInResult> _rtnList = new List<GetRptMDLastCheckInResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetRptMDLastCheckIn(pAgentCodeIn).ToList();
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetRptMDLastCheckIn", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetRptMDWinLossRateResult> GetRptMDWinLossRate(string pAgentCodeIn) {
            List<GetRptMDWinLossRateResult> _rtnList = new List<GetRptMDWinLossRateResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetRptMDWinLossRate(pAgentCodeIn).ToList();
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetRptMDWinLossRate", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetRptMDLastCheckInRemarkResult> GetRptMDLastCheckInRemark(string pAgentCodeIn) {
            List<GetRptMDLastCheckInRemarkResult> _rtnList = new List<GetRptMDLastCheckInRemarkResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetRptMDLastCheckInRemark(pAgentCodeIn).ToList();
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetRptMDLastCheckInRemark", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<SUNCRM_GetAgentLastEntryGiftResult> SUNCRM_GetAgentLastEntryGift(string pAgentCodeIn) {
            List<SUNCRM_GetAgentLastEntryGiftResult> _rtnList = new List<SUNCRM_GetAgentLastEntryGiftResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_rpt)) {
                    _rtnList = _dc.SUNCRM_GetAgentLastEntryGift(pAgentCodeIn).ToList();
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("SUNCRM_GetAgentLastEntryGift", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        //10.2  MD Win Loss V2     MD  殺數報表 V2  (Data Set MD Agent Relation)
        public List<GetAgentRelationResult> GetAgentRelation(GetAgentRelationRt pRt, ref string pMsg) {
            List<GetAgentRelationResult> _rtnList = new List<GetAgentRelationResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtnList = _dc.GetAgentRelation(pRt.pAgentCodeIn, pRt.pOtherAgent).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetAgentRelation", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetAgentPointExp_V2Result> GetAgentPointExp_V2(GetAgentPointExp_V2Rt pRt, ref string pMsg) {
            List<GetAgentPointExp_V2Result> _rtnList = new List<GetAgentPointExp_V2Result>();
            int? _code = 0;
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtnList = _dc.GetAgentPointExp_V2(pRt.pYearMth, pRt.pAgentCodeIn, pRt.pLineGrp, ref _code, ref pMsg).ToList();
                    pMsg = string.IsNullOrEmpty(pMsg) ? "OK" : pMsg;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetAgentPointExp_V2", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetAgentPointExpByCompResult> GetAgentPointExpByComp(GetAgentPointExpByCompRt pRt, ref string pMsg) {
            List<GetAgentPointExpByCompResult> _rtnList = new List<GetAgentPointExpByCompResult>();
            int? _code = 0;
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtnList = _dc.GetAgentPointExpByComp(pRt.pYearMth, pRt.pAgentCodeIn, pRt.pLineGrp, ref _code, ref pMsg).ToList();
                    pMsg = string.IsNullOrEmpty(pMsg) ? "OK" : pMsg;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetAgentPointExpByComp", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetMthEndCurrListResult> GetMthEndCurrList(GetMthEndCurrListRt pRt, ref string pMsg) {
            List<GetMthEndCurrListResult> _rtnList = new List<GetMthEndCurrListResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtnList = _dc.GetMthEndCurrList(pRt.pYearMth).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetMthEndCurrList", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<WS_OPDB.OpCustBlackListModel> OPAPI_GetCustBlackList(WS_OPDB.GetCustBlackListRt pRt, ref string pMsg) {
            List<WS_OPDB.OpCustBlackListModel> _rtnLst = new List<WS_OPDB.OpCustBlackListModel>();
            try {
                string _agentCodeIn = pRt.pAgentCodeIn;
                string _agentCode = pRt.pAgentCode;
                if (string.IsNullOrEmpty(_agentCodeIn)) {
                    GetAgentByCodeRt _getAgentByCodeRt = new GetAgentByCodeRt() { pAgentCode = _agentCode, pLineGrp = string.Empty };
                    List<GetAgentByCodeResult> _getAgentByCodeLst = GetAgentByCode(_getAgentByCodeRt, ref pMsg);
                    if (pMsg == "OK") {
                        if (_getAgentByCodeLst != null && _getAgentByCodeLst.Count > 0) {
                            pRt.pAgentCodeIn = _getAgentByCodeLst.Select(s => s.wAgentCodeIn).FirstOrDefault();
                        } else {
                            pMsg = Lang.txtxFailedTofind + "AgentCodeIn";
                        }
                    }
                }

                WS_OPDB.OperateDbSoapClient _client = new WS_OPDB.OperateDbSoapClient();
                _rtnLst = _client.GetCustBlackList(pRt, ref pMsg).ToList();

                if (_rtnLst != null && _rtnLst.Count > 0) {
                    WS_OPDB.OpCustBlackListModel _model = _rtnLst.FirstOrDefault();
                    if (_model.wCustLst != null && _model.wCustLst.Count() > 0) {
                        List<WS_OPDB.OpCustBlackModel> _custLst = _model.wCustLst.ToList();
                        List<OpTableCodeKeyModel> _keyList = new List<OpTableCodeKeyModel>();
                        //mAgent
                        _keyList.AddRange((from o in _custLst
                                           group o by o.AgentCodeIn into g
                                           select new OpTableCodeKeyModel() { wTableName = "mAgent", wKey = g.Key }).ToList()
                                    );

                        OP_GetValue_ByTableCodeKeyListRt _rt = new OP_GetValue_ByTableCodeKeyListRt() {
                            pOpTableKeyList = _keyList
                        };
                        List<OP_GetValue_SetCustomerResult> _modeLst = OP_GetValue_SetCustomer(_rt, ref pMsg).ToList();
                        if (_modeLst != null && _modeLst.Count > 0) {
                            foreach (List<WS_OPDB.OpCustBlackModel> _custList in _rtnLst.Select(s => s.wCustLst.ToList()).ToList()) {
                                _custList.ForEach(g => g.AgentDisplay = _modeLst.Where(r => r.wTableName == "mAgent" && r.wKey == g.AgentCodeIn).Select(s => s.wValueSecond).FirstOrDefault());
                            }


                        }

                    }

                } else {
                    pMsg = Lang.txtxFailedTofind + Lang.global_txtCustomer;
                }
            } catch (Exception _ex) {

                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("OPAPI_GetCustBlackList", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnLst;
        }

        public List<WS_OPDB.OPAPI_GetOpsCustBlackList_BetTranResult> OPAPI_GetOpsCustBlackList_BetTran(WS_OPDB.OPAPI_GetOpsCustBlackList_BetTranRt pRt, ref string pMsg) {
            List<WS_OPDB.OPAPI_GetOpsCustBlackList_BetTranResult> _rtnLst = new List<WS_OPDB.OPAPI_GetOpsCustBlackList_BetTranResult>();
            try {
                WS_OPDB.OperateDbSoapClient _client = new WS_OPDB.OperateDbSoapClient();
                _rtnLst = _client.OPAPI_GetOpsCustBlackList_BetTran(pRt, ref pMsg).ToList();
            } catch (Exception _ex) {

                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("OPAPI_GetOpsCustBlackList_BetTran", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnLst;
        }

        public WS_OPDB.OPAPI_GetInvoiceInfoResult OPAPI_GetInvoiceInfo(WS_OPDB.OPAPI_GetInvoiceInfoRt pRt, ref string pMsg) {
            WS_OPDB.OPAPI_GetInvoiceInfoResult _rtn = null;
            try {
                WS_OPDB.OperateDbSoapClient _client = new WS_OPDB.OperateDbSoapClient();
                _rtn = _client.OPAPI_GetInvoiceInfo(pRt, ref pMsg);
            } catch (Exception _ex) {

                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("OPAPI_GetInvoiceInfo", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public bool OPAPI_SetCustImage(WS_OPDB.OPAPI_SetCustImageRt pRt, ref string pMsg) {
            bool _rtn = false;
            try {
                WS_OPDB.OperateDbSoapClient _client = new WS_OPDB.OperateDbSoapClient();
                _rtn = _client.OPAPI_SetCustImage(pRt, ref pMsg);
            } catch (Exception _ex) {

                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("OPAPI_GetOpsCustBlackList_BetTran", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public List<GetVLineAgentLoanResult> GetVLineAgentLoan(GetVLineAgentLoanRt pRt, ref string pMsg) {
            List<GetVLineAgentLoanResult> _rtnList = new List<GetVLineAgentLoanResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetVLineAgentLoan(pRt.pAgentCodeIn, pRt.pAgentCode, pRt.pAgentName, pRt.pFromDate, pRt.pToDate, pRt.pYearMonth, pRt.pCompNo).ToList();
                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetVLineAgentLoan", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetVLineAgentRollingResult> GetVLineAgentRolling(GetVLineAgentRollingRt pRt, ref string pMsg) {
            List<GetVLineAgentRollingResult> _rtnList = new List<GetVLineAgentRollingResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetVLineAgentRolling(pRt.pAgentCodeIn, pRt.pAgentCode, pRt.pAgentName, pRt.pFromDate, pRt.pToDate, pRt.pYearMonth, pRt.pCompNo).ToList();
                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetVLineAgentRolling", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetVLineAgentExpenseResult> GetVLineAgentExpense(GetVLineAgentExpenseRt pRt, ref string pMsg) {
            List<GetVLineAgentExpenseResult> _rtnList = new List<GetVLineAgentExpenseResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetVLineAgentExpense(pRt.pAgentCodeIn, pRt.pAgentCode, pRt.pAgentName, pRt.pFromDate, pRt.pToDate, pRt.pYearMonth, pRt.pCompNo, pRt.pExpTypeCode).ToList();
                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetVLineAgentExpense", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetVLineAgentDepositCardResult> GetVLineAgentDepositCard(GetVLineAgentDepositCardRt pRt, ref string pMsg) {
            List<GetVLineAgentDepositCardResult> _rtnList = new List<GetVLineAgentDepositCardResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetVLineAgentDepositCard(pRt.pAgentCodeIn, pRt.pAgentCode, pRt.pAgentName, pRt.pFromDate, pRt.pToDate, pRt.pYearMonth, pRt.pCompNo).ToList();
                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetVLineAgentDepositCard", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetVLineAgentDepositReceiptResult> GetVLineAgentDepositReceipt(GetVLineAgentDepositReceiptRt pRt, ref string pMsg) {
            List<GetVLineAgentDepositReceiptResult> _rtnList = new List<GetVLineAgentDepositReceiptResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetVLineAgentDepositReceipt(pRt.pAgentCodeIn, pRt.pAgentCode, pRt.pAgentName, pRt.pFromDate, pRt.pToDate, pRt.pYearMonth, pRt.pCompNo).ToList();
                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetVLineAgentDepositReceipt", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetVLineAgentSceneResult> GetVLineAgentScene(GetVLineAgentSceneRt pRt, ref string pMsg) {
            List<GetVLineAgentSceneResult> _rtnList = new List<GetVLineAgentSceneResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetVLineAgentScene(pRt.pAgentCodeIn, pRt.pAgentCode, pRt.pAgentName, pRt.pFromDate, pRt.pToDate, pRt.pYearMonth, pRt.pCompNo).ToList();
                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetVLineAgentScene", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<SUN_SetBindingSunAppTelResult> SUN_SetBindingSunAppTel(string pAgentCodeIn, string pBindingSunAppTel, ref int? pErrCode, ref string pMsg) {
            List<SUN_SetBindingSunAppTelResult> _rtnLst = new List<SUN_SetBindingSunAppTelResult>();

            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtnLst = _dc.SUN_SetBindingSunAppTel(pAgentCodeIn, pBindingSunAppTel, ref pErrCode, ref pMsg).ToList();
                }
                pMsg = "OK";
                return _rtnLst;
            } catch (Exception ex) {
                pMsg = ex.Message;
                AcsUtils.WriteEvtLog("SUN_SetBindingSunAppTel", ex);
                throw new Exception(ex.Message);
            }
        }

        public List<GetCompPerformanceInfoResult> GetCompPerformanceInfo(string pYearMth) {
            List<GetCompPerformanceInfoResult> _rtnLst = new List<GetCompPerformanceInfoResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtnLst = _dc.GetCompPerformanceInfo(pYearMth).ToList();
                }
                return _rtnLst;
            } catch (Exception ex) {
                AcsUtils.WriteEvtLog("GetCompPerformanceInfo", ex);
                throw new Exception(ex.Message);
            }
        }

        public List<GetCompPerformanceInfoOverviewResult> GetCompPerformanceInfoOverview(string pYearMth) {
            List<GetCompPerformanceInfoOverviewResult> _rtnLst = new List<GetCompPerformanceInfoOverviewResult>();
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _rtnLst = _dc.GetCompPerformanceInfoOverview(pYearMth).ToList();
                }
                return _rtnLst;
            } catch (Exception ex) {
                AcsUtils.WriteEvtLog("GetCompPerformanceInfoOverview", ex);
                throw new Exception(ex.Message);
            }
        }

        public void OPAPI_SetOperateTableHis(WS_OPDB.OPAPI_SetOperateTableHisRt pRt, ref string pMsg) {
            try {
                WS_OPDB.OperateDbSoapClient _client = new WS_OPDB.OperateDbSoapClient();
                _client.OPAPI_SetOperateTableHis(pRt, ref pMsg);
            } catch (Exception _ex) {

                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("OPAPI_SetOperateTableHis", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<WS_OPDB.OPAPI_GetOperateTableHisListResult> OPAPI_GetOperateTableHisList(WS_OPDB.OPAPI_GetOperateTableHisListRt pRt, ref string pMsg) {
            List<WS_OPDB.OPAPI_GetOperateTableHisListResult> _rtnLst = new List<WS_OPDB.OPAPI_GetOperateTableHisListResult>();
            try {
                WS_OPDB.OperateDbSoapClient _client = new WS_OPDB.OperateDbSoapClient();
                _rtnLst = _client.OPAPI_GetOperateTableHisList(pRt, ref pMsg).ToList();
                return _rtnLst;
            } catch (Exception _ex) {

                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("OPAPI_GetOperateTableHisList", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<OP_GetValue_GetSMSOperateTableHisResult> OP_GetValue_GetSMSOperateTableHis(OP_GetValue_ByTableCodeKeyListRt pRt, ref string pMsg) {
            List<OP_GetValue_GetSMSOperateTableHisResult> _rtnList = null;
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement _pXml;
                    string _pXmlStr = Transform.ToXML<OpTableCodeKeyModel>(pRt.pOpTableKeyList).InnerXml;
                    _pXml = XElement.Parse(_pXmlStr);
                    _rtnList = _dc.OP_GetValue_GetSMSOperateTableHis(_pXml).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("OP_GetValue_GetSMSOperateTableHis", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<OP_GetOpsSettlePeriod_ByDateTimeResult> OP_GetOpsSettlePeriod_ByDateTime(DateTime pDateTime, ref string pMsg) {
            List<OP_GetOpsSettlePeriod_ByDateTimeResult> _rtnList = null;
            try {
                using (WebApiDataContext _dc = new WebApiDataContext()) {
                    _rtnList = _dc.OP_GetOpsSettlePeriod_ByDateTime(pDateTime).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("OP_GetOpsSettlePeriod_ByDateTime", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public void OPAPI_SetOpFollowStaffStatus(WS_OPDB.OPAPI_SetOpFollowStaffStatusRt pRt, ref string pMsg) {

            try {
                WS_OPDB.OperateDbSoapClient _client = new WS_OPDB.OperateDbSoapClient();
                _client.OPAPI_SetOpFollowStaffStatus(pRt, ref pMsg);
            } catch (Exception _ex) {

                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }
        public List<WS_OPDB.OPAPI_GetOpFollowStaffInfoResult> OPAPI_GetOpFollowStaffInfo(WS_OPDB.OPAPI_GetOpFollowStaffInfoRt pRt, ref string pMsg) {
            List<WS_OPDB.OPAPI_GetOpFollowStaffInfoResult> _rtnLst = new List<WS_OPDB.OPAPI_GetOpFollowStaffInfoResult>();
            try {
                WS_OPDB.OperateDbSoapClient _client = new WS_OPDB.OperateDbSoapClient();
                _rtnLst = _client.OPAPI_GetOpFollowStaffInfo(pRt, ref pMsg).ToList();

                if (_rtnLst != null) {
                    List<OpTableCodeKeyModel> _keyList = new List<OpTableCodeKeyModel>();
                    _keyList.AddRange(
                         (from o in _rtnLst
                          group o by o.wFollowBy into g
                          select new OpTableCodeKeyModel() { wTableName = "mUsr", wKey = g.Key.ToString() }).ToList()
                        );
                    _keyList.AddRange(
                        (from o in _rtnLst
                         group o by o.wDutyLocation into g
                         select new OpTableCodeKeyModel() { wTableName = "mLookUp_OperateLocation", wKey = g.Key }).ToList()
                       );
                    _keyList.AddRange(
                        (from o in _rtnLst
                         group o by o.wToLocation into g
                         select new OpTableCodeKeyModel() { wTableName = "mLookUp_OperateLocation", wKey = g.Key }).ToList()
                       );
                    _keyList.AddRange(
                        (from o in _rtnLst
                         group o by o.wDutySiteCode into g
                         select new OpTableCodeKeyModel() { wTableName = "mLookUp_OperateSite", wKey = g.Key }).ToList()
                       );
                    _keyList.AddRange(
                        (from o in _rtnLst
                         group o by o.wToSiteCode into g
                         select new OpTableCodeKeyModel() { wTableName = "mLookUp_OperateSite", wKey = g.Key }).ToList()
                       );
                    OP_GetValue_GetOpFollowShiftLstRt _valueRt = new OP_GetValue_GetOpFollowShiftLstRt();
                    _valueRt.pOpTableKeyList = _keyList;
                    var _valueList = OP_GetValue_GetOpFollowShiftLst(_valueRt, ref pMsg).ToList();
                    if (_valueList != null) {
                        //mUsr
                        _rtnLst.ForEach(o => o.wFollowByCName = _valueList.Where(s => s.wKey == o.wFollowBy.ToString() && s.wTableName == "mUsr").Select(c => c.wValueFirst).FirstOrDefault());
                        //mLookUp
                        _rtnLst.ForEach(o => o.wDutyLocationName = _valueList.Where(s => s.wKey == o.wDutyLocation && s.wTableName == "mLookUp_OperateLocation").Select(c => c.wValueFirst).FirstOrDefault());
                        _rtnLst.ForEach(o => o.wDutySiteCodeName = _valueList.Where(s => s.wKey == o.wDutySiteCode && s.wTableName == "mLookUp_OperateSite").Select(c => c.wValueFirst).FirstOrDefault());
                        _rtnLst.ForEach(o => o.wToLocationName = _valueList.Where(s => s.wKey == o.wToLocation && s.wTableName == "mLookUp_OperateLocation").Select(c => c.wValueFirst).FirstOrDefault());
                        _rtnLst.ForEach(o => o.wToSiteCodeName = _valueList.Where(s => s.wKey == o.wToSiteCode && s.wTableName == "mLookUp_OperateSite").Select(c => c.wValueFirst).FirstOrDefault());
                    }
                }

                return _rtnLst;
            } catch (Exception _ex) {

                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("OPAPI_GetOpFollowStaffInfo", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public void OPAPI_SetOperateTranFollowMovementStatus(WS_OPDB.OPAPI_SetOperateTranFollowMovementStatusRt pRt, ref string pMsg) {
            try {
                WS_OPDB.OperateDbSoapClient _client = new WS_OPDB.OperateDbSoapClient();
                _client.OPAPI_SetOperateTranFollowMovementStatus(pRt, ref pMsg);
            } catch (Exception _ex) {

                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("OPAPI_SetOperateTranFollowMovementStatus", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public void OPAPI_SetOperateTranFollowDtlStatus(WS_OPDB.OPAPI_SetOperateTranFollowDtlStatusRt pRt, ref string pMsg) {
            try {
                WS_OPDB.OperateDbSoapClient _client = new WS_OPDB.OperateDbSoapClient();
                _client.OPAPI_SetOperateTranFollowDtlStatus(pRt, ref pMsg);
            } catch (Exception _ex) {

                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("OPAPI_SetOperateTranFollowDtlStatus", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public void OPAPI_SetOpStaffLocationMovementStatus(WS_OPDB.OPAPI_SetOpStaffLocationMovementStatusRt pRt, ref string pMsg) {
            try {
                WS_OPDB.OperateDbSoapClient _client = new WS_OPDB.OperateDbSoapClient();
                _client.OPAPI_SetOpStaffLocationMovementStatus(pRt, ref pMsg);
            } catch (Exception _ex) {

                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("OPAPI_SetOpStaffLocationMovementStatus", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<OP_GetValue_GetOpFollowShiftLstResult> OP_GetValue_GetOpFollowShiftLst(OP_GetValue_GetOpFollowShiftLstRt pRt, ref string pMsg) {
            List<OP_GetValue_GetOpFollowShiftLstResult> _rtnList = null;
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement _pXml;
                    string _pXmlStr = Transform.ToXML<OpTableCodeKeyModel>(pRt.pOpTableKeyList).InnerXml;
                    _pXml = XElement.Parse(_pXmlStr);
                    _rtnList = _dc.OP_GetValue_GetOpFollowShiftLst(_pXml).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("OP_GetValue_GetOpFollowShiftLst", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<WS_OPDB.OPAPI_GetOpStaffLocationMovementInfoResult> OPAPI_GetOpStaffLocationMovementInfo(WS_OPDB.OPAPI_GetOpStaffLocationMovementInfoRt pRt, ref string pMsg) {
            List<WS_OPDB.OPAPI_GetOpStaffLocationMovementInfoResult> _rtnLst = new List<WS_OPDB.OPAPI_GetOpStaffLocationMovementInfoResult>();
            try {
                WS_OPDB.OperateDbSoapClient _client = new WS_OPDB.OperateDbSoapClient();
                _rtnLst = _client.OPAPI_GetOpStaffLocationMovementInfo(pRt, ref pMsg).ToList();
                if (_rtnLst != null) {
                    List<Data.WS_OP.OpTableCodeKeyModel> _keyList = new List<Data.WS_OP.OpTableCodeKeyModel>();
                    //mLookUp
                    _keyList.AddRange(
                            (from o in _rtnLst
                             group o by o.wDutyLocation into g
                             select new Data.WS_OP.OpTableCodeKeyModel() { wTableName = "mLookUp_OperateLocation", wKey = g.Key.ToString() }).ToList()
                        );
                    //mLookUp
                    _keyList.AddRange(
                            (from o in _rtnLst
                             group o by o.wDutySiteCode into g
                             select new Data.WS_OP.OpTableCodeKeyModel() { wTableName = "mLookUp_OperateSite", wKey = g.Key.ToString() }).ToList()
                        );

                    //mLookUp
                    _keyList.AddRange(
                            (from o in _rtnLst
                             group o by o.wDutyLocation_Org into g
                             select new Data.WS_OP.OpTableCodeKeyModel() { wTableName = "mLookUp_OperateLocation", wKey = g.Key.ToString() }).ToList()
                        );
                    //mLookUp
                    _keyList.AddRange(
                            (from o in _rtnLst
                             group o by o.wDutySiteCode_Org into g
                             select new Data.WS_OP.OpTableCodeKeyModel() { wTableName = "mLookUp_OperateSite", wKey = g.Key.ToString() }).ToList()
                        );

                    Data.WS_OP.OP_GetValue_GetOpFollowShiftLstRt _valueRt = new Data.WS_OP.OP_GetValue_GetOpFollowShiftLstRt();
                    _valueRt.pOpTableKeyList = _keyList.ToArray();
                    Data.WS_OP.OperateSoapClient _os = new Data.WS_OP.OperateSoapClient();
                    var _valueList = _os.OP_GetValue_GetOpFollowShiftLst(_valueRt, ref pMsg).ToList();
                    if (_valueList != null) {
                        //mLookUp
                        _rtnLst.ForEach(o => o.wDutyLocationName = _valueList.Where(s => s.wKey == o.wDutyLocation && s.wTableName == "mLookUp_OperateLocation").Select(c => c.wValueFirst).FirstOrDefault());
                        _rtnLst.ForEach(o => o.wDutySiteCodeName = _valueList.Where(s => s.wKey == o.wDutySiteCode && s.wTableName == "mLookUp_OperateSite").Select(c => c.wValueFirst).FirstOrDefault());
                        _rtnLst.ForEach(o => o.wDutyLocation_OrgName = _valueList.Where(s => s.wKey == o.wDutyLocation_Org && s.wTableName == "mLookUp_OperateLocation").Select(c => c.wValueFirst).FirstOrDefault());
                        _rtnLst.ForEach(o => o.wDutySiteCode_OrgName = _valueList.Where(s => s.wKey == o.wDutySiteCode_Org && s.wTableName == "mLookUp_OperateSite").Select(c => c.wValueFirst).FirstOrDefault());
                    }
                }
                return _rtnLst;
            } catch (Exception _ex) {

                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("OPAPI_GetOpStaffLocationMovementInfo", _ex);
                throw new Exception(_ex.Message);
            }
        }
        public List<WS_OPDB.OPAPI_GetOperateTranFollowListResult> OPAPI_GetOperateTranFollowList(WS_OPDB.OPAPI_GetOperateTranFollowListRt pRt, ref string pMsg) {
            List<WS_OPDB.OPAPI_GetOperateTranFollowListResult> _rtnLst = new List<WS_OPDB.OPAPI_GetOperateTranFollowListResult>();
            try {
                WS_OPDB.OperateDbSoapClient _client = new WS_OPDB.OperateDbSoapClient();
                _rtnLst = _client.OPAPI_GetOperateTranFollowList(pRt, ref pMsg).ToList();
                if (_rtnLst != null) {
                    List<Data.WS_OP.OpTableCodeKeyModel> _keyList = new List<Data.WS_OP.OpTableCodeKeyModel>();
                    //mLookUp
                    _keyList.AddRange(
                            (from o in _rtnLst
                             group o by o.wDutyLocation into g
                             select new Data.WS_OP.OpTableCodeKeyModel() { wTableName = "mLookUp_OperateLocation", wKey = g.Key.ToString() }).ToList()
                        );
                    //mLookUp
                    _keyList.AddRange(
                            (from o in _rtnLst
                             group o by o.wDutySiteCode into g
                             select new Data.WS_OP.OpTableCodeKeyModel() { wTableName = "mLookUp_OperateSite", wKey = g.Key.ToString() }).ToList()
                        );

                    //mAgent
                    _keyList.AddRange(
                            (from o in _rtnLst
                             group o by o.wAgentCodeIn into g
                             select new Data.WS_OP.OpTableCodeKeyModel() { wTableName = "mAgent", wKey = g.Key.ToString() }).ToList()
                        );

                    Data.WS_OP.OP_GetValue_GetOpFollowShiftLstRt _valueRt = new Data.WS_OP.OP_GetValue_GetOpFollowShiftLstRt();
                    _valueRt.pOpTableKeyList = _keyList.ToArray();
                    Data.WS_OP.OperateSoapClient _os = new Data.WS_OP.OperateSoapClient();
                    var _valueList = _os.OP_GetValue_GetOpFollowShiftLst(_valueRt, ref pMsg).ToList();
                    if (_valueList != null) {
                        //mLookUp
                        _rtnLst.ForEach(o => o.wDutyLocationName = _valueList.Where(s => s.wKey == o.wDutyLocation && s.wTableName == "mLookUp_OperateLocation").Select(c => c.wValueFirst).FirstOrDefault());
                        _rtnLst.ForEach(o => o.wDutySiteCodeName = _valueList.Where(s => s.wKey == o.wDutySiteCode && s.wTableName == "mLookUp_OperateSite").Select(c => c.wValueFirst).FirstOrDefault());
                        //mAgent
                        _rtnLst.ForEach(o => o.wAgentCName = _valueList.Where(s => s.wKey == o.wAgentCodeIn && s.wTableName == "mAgent").Select(c => c.wValueFirst).FirstOrDefault());
                        _rtnLst.ForEach(o => o.wAgentCode_Display = _valueList.Where(s => s.wKey == o.wAgentCodeIn && s.wTableName == "mAgent").Select(c => c.wValueSecond).FirstOrDefault());
                    }
                }
                return _rtnLst;
            } catch (Exception _ex) {

                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("OPAPI_GetOpStaffLocationMovementInfo", _ex);
                throw new Exception(_ex.Message);
            }
        }
        public void OPAPI_SetOperateTranFollowStatus(WS_OPDB.OPAPI_SetOperateTranFollowStatusRt pRt, ref string pMsg) {
            try {
                WS_OPDB.OperateDbSoapClient _client = new WS_OPDB.OperateDbSoapClient();
                _client.OPAPI_SetOperateTranFollowStatus(pRt, ref pMsg);
            } catch (Exception _ex) {

                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("OPAPI_SetOperateTranFollowStatus", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<OP_GetUsrListForOperateResult> OP_GetUsrListForOperate(OP_GetUsrListForOperateRt pRt, ref string pMsg) {
            List<OP_GetUsrListForOperateResult> _rtnList = null;
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.OP_GetUsrListForOperate(pRt.pSerachText).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("OP_GetUsrListForOperate", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<OP_GetValue_GetOperateTranFollowAllMovementsByRefNoResult> OP_GetValue_GetOperateTranFollowAllMovementsByRefNo(OP_GetValue_GetOperateTranFollowAllMovementsByRefNoRt pRt, ref string pMsg) {
            List<OP_GetValue_GetOperateTranFollowAllMovementsByRefNoResult> _rtnList = null;
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement _pXml;
                    string _pXmlStr = Transform.ToXML<OpTableCodeKeyModel>(pRt.pOpTableKeyList).InnerXml;
                    _pXml = XElement.Parse(_pXmlStr);
                    _rtnList = _dc.OP_GetValue_GetOperateTranFollowAllMovementsByRefNo(_pXml).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("OP_GetValue_GetOperateTranFollowAllMovementsByRefNo", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<OP_GetValue_GetMOpFollowShiftLstResult> OP_GetValue_GetMOpFollowShiftLst(OP_GetValue_GetMOpFollowShiftLstRt pRt, ref string pMsg) {
            List<OP_GetValue_GetMOpFollowShiftLstResult> _rtnList = null;
            try {
                using (WebApiDataContext _dc = new WebApiDataContext(connectionString_api)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement _pXml;
                    string _pXmlStr = Transform.ToXML<OpTableCodeKeyModel>(pRt.pOpTableKeyList).InnerXml;
                    _pXml = XElement.Parse(_pXmlStr);
                    _rtnList = _dc.OP_GetValue_GetMOpFollowShiftLst(_pXml).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("OP_GetValue_GetMOpFollowShiftLst", _ex);
                throw new Exception(_ex.Message);
            }
        }

    }
}
