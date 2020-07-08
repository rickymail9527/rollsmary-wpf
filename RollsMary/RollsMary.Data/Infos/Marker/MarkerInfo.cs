using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.Net;
using System.Text;
using System.Xml.Linq;
using AcsFabric.Data.Helper;
using Newtonsoft.Json;
using RollsMary.Data.DataContext.MarkerContext;
using RollsMary.Data.RequestModels;
using RollsMary.Data.RequestModels.Marker;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;

namespace RollsMary.Data.Infos.Marker {
    public class MarkerInfo {
        private string connectionString = RollsMary.Data.Properties.Settings.Default.RollsMaryConnectionString;
        private string SUNERPConnectionString = RollsMary.Data.Properties.Settings.Default.SUNERPConnectionString;
        private string SUNERPRptConnectionString = RollsMary.Data.Properties.Settings.Default.SUNERPRptConnectionString;
        public List<GetAgentCreditResult> GetAgentCredit(GetAgentCreditRt pRt, ref string pMsg) {
            List<GetAgentCreditResult> _rtnList = null;
            try {
                using (MarkerDataContext _dc = new MarkerDataContext(connectionString)) {
                    var _lineGrp = "";
                    _dc.GetLineGrp(String.IsNullOrWhiteSpace(pRt.bUsrId) ? pRt.bFromIPadUserId : pRt.bUsrId, ref _lineGrp);
                    pRt.pLineGrp = _lineGrp;
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetAgentCredit(pRt.pCompNo, pRt.bCageCodeIn, pRt.pAgentCodeIn, pRt.pCurrCode, pRt.pIsShowHistory, pRt.pIsShowOne, pRt.pIsDirectCreditAcc,
                        pRt.pCurDateTimeFrom, pRt.pCurDateTimeTo, pRt.pIsShowAllCredit, pRt.pIsShowUCredit, pRt.pIsShowUCredit_Share,
                        pRt.pIsShowShareCredit, pRt.pIsShowForeignCapital, pRt.pIsShowMthInt, pRt.pIsShowCashLoan, pRt.pIsShowYellowCredit,
                        pRt.pIsShowForeignCredit, pRt.pLineGrp, pRt.bSort, pRt.bPageNum, pRt.bPageSize).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetAgentCredit", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetAgentCredit_ByFilterResult> GetAgentCredit_ByFilter(GetAgentCredit_ByFilterRt pRt, ref string pMsg) {
            List<GetAgentCredit_ByFilterResult> _rtnList = new List<GetAgentCredit_ByFilterResult>();

            try {
                using (MarkerDataContext _dc = new MarkerDataContext(connectionString)) {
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


        public List<GetCapitalTranResult> GetCapitalTran(GetCapitalTranRt pRt, ref string pMsg) {
            List<GetCapitalTranResult> _rtnList = null;
            try {
                using (MarkerDataContext _dc = new MarkerDataContext(connectionString)) {
                    //XElement pXML = null;
                    //List<GetCapitalTranRt> _list = new List<GetCapitalTranRt>();
                    //_list.Add(pRt);
                    //string _pXMLStr = Transform.ToXML<GetCapitalTranRt>(_list).InnerXml;
                    //pXML = XElement.Parse(_pXMLStr);

                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetCapitalTran(pRt.pAgentCodeIn, pRt.pType, pRt.pStatus, pRt.pTranType, pRt.pRefNo, pRt.pCurrCode, pRt.bSort, pRt.bPageNum, pRt.bPageSize).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetCapitalTran", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public GetCapitalTran_ByRowIDResult GetCapitalTran_ByRowID(RollsMary.Data.RequestModels.GetByRowIdRt pRt, ref string pMsg) {
            GetCapitalTran_ByRowIDResult _rtn = null;

            try {
                using (MarkerDataContext _dc = new MarkerDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetCapitalTran_ByRowID(pRt.RowID).FirstOrDefault();

                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetCapitalTran_ByRowID", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public List<GetCapitalTranWithSameRefNoResult> GetCapitalTranWithSameRefNo(GetCapitalTranWithSameRefNoRt pRt, ref string pMsg) {
            List<GetCapitalTranWithSameRefNoResult> _rtnList = new List<GetCapitalTranWithSameRefNoResult>();

            try {
                using (MarkerDataContext _dc = new MarkerDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetCapitalTranWithSameRefNo(pRt.pRowId, pRt.pRefNo).ToList();

                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetCapitalTranWithSameRefNo", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetCreditTran_ByKeyResult> GetCreditTran_ByKey(RollsMary.Data.RequestModels.GetByKeyRt pRt, ref string pMsg) {
            List<GetCreditTran_ByKeyResult> _rtnList = new List<GetCreditTran_ByKeyResult>();

            try {
                using (MarkerDataContext _dc = new MarkerDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetCreditTran_ByKey(pRt.RowID, pRt.pAgentCodeIn).ToList();

                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetCreditTran_ByKey", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public string SetCreditTran(SetCreditTranRt pRt, ref int? pErrCode, ref string pMsg) {
            try {
                using (MarkerDataContext _dc = new MarkerDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetAgentCreditResult>(pRt.pData).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    var list = _dc.SetAgentCreditInsert(pXML, pRt.bActionType, pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();
                    list = list.Where(x => x.wAgentCodeIn != null).ToList();
                    if (pMsg == "OK" && list != null && list.Count > 0) {

                        List<GetAgent_ByKeyResult> _agentLst = new List<GetAgent_ByKeyResult>();
                        foreach (var item in list) {
                            GetAgent_ByKeyResult agent = _dc.GetAgent_ByKey(item.wAgentCodeIn).FirstOrDefault();

                            agent.wIOUContractNo = item.wIouContractNo;

                            bool _isQLine = (agent.wLineGrp == "Q") ? true : false;
                            bool _terminable = false;
                            if (_isQLine) {
                                Dictionary<string, string> _parameters = new Dictionary<string, string>()
                                {
                                    {"apiName","CheckAgentTerminable"},
                                    {"suncityAgentCodeIn", agent.wAgentCodeIn}
                                };
                                string _response = PostDataImmediately("CaliApiURL", _parameters);
                                _terminable = (_response.Contains("true")) ? true : false;
                            }

                            // Check the record exist if exist can't terminate
                            if (agent.wType != "AUTH" && agent.wStatus == 'T') {
                                GetAgentAnyTranResult _anyTran = _dc.GetAgentAnyTran(item.wAgentCodeIn, "Y").FirstOrDefault();
                                if (IsOperateNewDbFlow()) {
                                    WS_OPDB.OPDB_GetValue_GetAgentAnyTranRt _valueRt = new WS_OPDB.OPDB_GetValue_GetAgentAnyTranRt();
                                    WS_OPDB.OperateDbSoapClient _ops = new WS_OPDB.OperateDbSoapClient();
                                    int _valueResult = _ops.OPDB_GetValue_GetAgentAnyTran(_valueRt, ref pMsg);
                                    if (pMsg == "OK") {
                                        _anyTran.wOtherCnt = _valueResult;
                                    }
                                }
                                if (_anyTran.wChipTranCnt != 0 || _anyTran.wExpTranCnt != 0 || _anyTran.wIOUTranCnt != 0 || _anyTran.wRollTranCnt != 0 ||
                                    _anyTran.wDownAgentCnt != 0 || _anyTran.wOtherCnt != 0 || (_terminable == false && _isQLine)) {
                                    continue;
                                }
                            }

                            _agentLst.Add(agent);
                        }

                        if (list != null && list.Count > 0 && _agentLst.Count == 0) {
                            throw new Exception(Lang.global_msgAgentHasTran);
                        }

                        _pXMLStr = Transform.ToXML<GetAgent_ByKeyResult>(_agentLst).InnerXml;
                        pXML = XElement.Parse(_pXMLStr);

                        _dc.mAgentUpdate("", ref pErrCode, ref pMsg, pRt.bMainCompNo, "U", pXML, false);
                        if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                            pMsg = "OK";
                        }
                    }

                }
                pMsg = string.IsNullOrEmpty(pMsg) ? "OK" : pMsg;
                return pMsg;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetCreditTran", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public string PostDataImmediately(string pEndPointKey, Dictionary<string, string> pParameters) {
            string _endPoint = AcsUtils.GetWebConfigValue(pEndPointKey);
            string _responseStr = string.Empty;
            var populatedEndPoint = AcsUtils.CreateFormattedPostRequest(pParameters);
            byte[] bytes = Encoding.UTF8.GetBytes(populatedEndPoint);
            int _timeout = 5000;

            try {
                HttpWebRequest _request = CreateWebRequest(_endPoint, bytes.Length);
                _request.Timeout = _timeout;
                if (_endPoint.StartsWith("https")) {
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

            return _responseStr;
        }

        private HttpWebRequest CreateWebRequest(string endPoint, Int32 contentLength) {
            var request = (HttpWebRequest)WebRequest.Create(endPoint);

            request.Method = "POST";
            request.ContentLength = contentLength;
            request.ContentType = "application/x-www-form-urlencoded";
            request.KeepAlive = true;
            request.Timeout = 5000;

            return request;
        }

        //Move to Base
        //public string PostCentroid(string pEndPoint, string pContentJSON, string _certFilePath = "") {
        //    HttpWebResponse response = null;
        //    Stream stream = null;
        //    StreamReader sr = null;
        //    string responseFromServer = string.Empty;
        //    var http = (HttpWebRequest)WebRequest.Create(new Uri(pEndPoint));

        //    http.Accept = "application/json";
        //    http.ContentType = "application/json";
        //    http.Method = "POST";
        //    string parsedContent = pContentJSON;
        //    UTF8Encoding encoding = new UTF8Encoding();
        //    Byte[] bytes = encoding.GetBytes(parsedContent);
        //    Stream newStream = http.GetRequestStream();
        //    newStream.Write(bytes, 0, bytes.Length);
        //    newStream.Close();

        //    if (!string.IsNullOrWhiteSpace(_certFilePath)) {
        //        X509Certificate2 _X509Certificate2 = null;
        //        try {
        //            _X509Certificate2 = new X509Certificate2(_certFilePath);
        //        } catch (CryptographicException _ex) {
        //            AcsUtils.WriteEvtLog(@"An error with the certificate occurs.For example:
        //                                                        The certificate file does not exist.
        //                                                        The certificate is invalid.", _ex);
        //        }
        //        if (_X509Certificate2 != null) {
        //            http.ClientCertificates.Add(_X509Certificate2);
        //        }
        //    }
        //    try {
        //        response = (HttpWebResponse)http.GetResponse();
        //    } catch (Exception _ex) {
        //        AcsUtils.WriteEvtLog(@"Centroid no response", _ex);
        //    }
        //    if (response != null) {
        //        stream = response.GetResponseStream();
        //        sr = new StreamReader(stream);
        //        responseFromServer = sr.ReadToEnd();
        //        stream.Close();
        //        sr.Close();
        //    }
        //    return responseFromServer;
        //}


        public List<CheckBindingBPlayRefNoResult> CheckBindingBPlayRefNo(CheckBindingRefNoRt pRt, ref string pMsg) {
            List<CheckBindingBPlayRefNoResult> _rtnList = new List<CheckBindingBPlayRefNoResult>();

            try {
                using (MarkerDataContext _dc = new MarkerDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.CheckBindingBPlayRefNo(pRt.pRefNo, pRt.pBindType).ToList();

                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("CheckBindingBPlayRefNo", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<CheckBindingFBPlayRefNoResult> CheckBindingFBPlayRefNo(CheckBindingRefNoRt pRt, ref string pMsg) {
            List<CheckBindingFBPlayRefNoResult> _rtnList = new List<CheckBindingFBPlayRefNoResult>();

            try {
                using (MarkerDataContext _dc = new MarkerDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.CheckBindingFBPlayRefNo(pRt.pRefNo, pRt.pBindType).ToList();

                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("CheckBindingFBPlayRefNo", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<CheckBindingForeignTourNoResult> CheckBindingForeignTourNo(CheckBindingRefNoRt pRt, ref string pMsg) {
            List<CheckBindingForeignTourNoResult> _rtnList = new List<CheckBindingForeignTourNoResult>();

            try {
                using (MarkerDataContext _dc = new MarkerDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.CheckBindingForeignTourNo(pRt.pRefNo, pRt.pBindType).ToList();

                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("CheckBindingForeignTourNo", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<CheckBindingOperateRefNoResult> CheckBindingOperateRefNo(CheckBindingRefNoRt pRt, ref string pMsg) {
            List<CheckBindingOperateRefNoResult> _rtnList = new List<CheckBindingOperateRefNoResult>();

            try {
                using (MarkerDataContext _dc = new MarkerDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.CheckBindingOperateRefNo(pRt.pRefNo, pRt.pBindType).ToList();

                    decimal _holdAmt = 0;
                    //_holdAmt = _dc.GetCapitalTran_ByOPRefNo(pRt.pRefNo).Select(s => s.wHoldAmt).FirstOrDefault() ?? 0;
                    if (_rtnList != null) {
                        if (IsOperateNewDbFlow()) {
                            //Helpers.InitSysInfo.Instance.Init();
                            WS_OPDB.OPDB_GetValue_CheckBindingOperateRefNoRt _valueRt = new WS_OPDB.OPDB_GetValue_CheckBindingOperateRefNoRt();
                            _valueRt.pOperateRefNo = pRt.pRefNo;
                            //_valueRt.pHoldAmt = _holdAmt;
                            //從BseOpDb取值
                            WS_OPDB.OperateDbSoapClient _ops = new WS_OPDB.OperateDbSoapClient();
                            List<WS_OPDB.OPDB_GetValue_CheckBindingOperateRefNoResult> _ValueResult = _ops.OPDB_GetValue_CheckBindingOperateRefNo(_valueRt, ref pMsg).ToList();
                            if (pMsg == "OK") {
                                if (_ValueResult != null && _ValueResult.Count() > 0) {
                                    List<DataContext.MarkerContext.GetLookUpResult> __lookUpList = _dc.GetLookUp().ToList();
                                    //插入Operate的數據
                                    _ValueResult.ForEach(s => _rtnList.Add(new CheckBindingOperateRefNoResult() {
                                        wRowId = s.wRowId,
                                        wRefNo = s.wRefNo,
                                        wAgentCode = s.wAgentCode,
                                        wAgentCodeIn = s.wAgentCodeIn,
                                        wCurDateTime = s.wCurDateTime,
                                        wAmount = s.wAmount,
                                        wAlreadyBind = s.wAlreadyBind,
                                        wOpRefNo = s.wOpRefNo,
                                        wOpIntroducerCodeIn = s.wOpIntroducerCodeIn,
                                        //mLookup 2017-2-6重新放到RollsMary裡面
                                        wOPGameSiteName = __lookUpList.Where(x => x.wType == "OPERATESITE" && x.wCode == s.wOPGameSite).Select(x => x.wTitle).FirstOrDefault(),
                                        wOpCapitalHKD = s.wOpCapitalHKD,
                                        wCurrCode = s.wCurrCode
                                    }));
                                }
                            }
                        }
                    }
                    pMsg = string.IsNullOrEmpty(pMsg) ? "OK" : pMsg;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("CheckBindingOperateRefNo", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetSpecialIOUTranByCageResult> GetSpecialIOUTranByCage(GetSpecialIOUTranByCageRt pRt, ref string pMsg) {
            List<GetSpecialIOUTranByCageResult> _rtnList = null;
            try {
                using (MarkerDataContext _dc = new MarkerDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    var _lineGrp = "";
                    _dc.GetLineGrp(String.IsNullOrWhiteSpace(pRt.bUsrId) ? pRt.bFromIPadUserId : pRt.bUsrId, ref _lineGrp);
                    pRt.pUserLineGrp = _lineGrp;

                    _rtnList = _dc.GetSpecialIOUTranByCage(pRt.pCageCodeIn, pRt.pTranType, pRt.pUserLineGrp, pRt.pCompCurrCode, pRt.pSite, pRt.pBetLocation, pRt.pAllLevelAgentCodeIn,
                        pRt.pIsStatusOpenOnly, pRt.pIsStatusCompleteOnly, pRt.pCompNo, pRt.pCompLocation, pRt.pCompLocationGrp, pRt.pRefNo, pRt.pOperateRefNo, pRt.pForeignTourNo,
                        pRt.pType, pRt.pFromDate, pRt.pToDate,
                        pRt.bPageSize, pRt.bPageNum, ref pMsg).ToList();
                    if (_rtnList != null && _rtnList.Count > 0 && pMsg == "OK") {
                        if (IsOperateNewDbFlow()) {
                            List<WS_OPDB.OpCodeKeyModel> _keyList = new List<WS_OPDB.OpCodeKeyModel>();
                            _keyList = (from o in _rtnList
                                        where !string.IsNullOrEmpty(o.wOperateRefNo)
                                        group o by o.wOperateRefNo into g
                                        select new WS_OPDB.OpCodeKeyModel() { wKey = g.Key }).ToList();

                            WS_OPDB.OPDB_GetValue_ByCodeKeyListRt _valueRt = new WS_OPDB.OPDB_GetValue_ByCodeKeyListRt();
                            _valueRt.pOpKeyList = _keyList.ToArray();

                            WS_OPDB.OperateDbSoapClient _ops = new WS_OPDB.OperateDbSoapClient();
                            List<WS_OPDB.OPDB_GetOperateTranStatus_ByRefNoResult> _ValueResult = _ops.OPDB_GetOperateTranStatus_ByRefNo(_valueRt, ref pMsg).ToList();
                            if (pMsg == "OK") {
                                if (_ValueResult != null && _ValueResult.Count > 0) {
                                    _rtnList.ToList().ForEach(o => o.wOperateStatus = _ValueResult.Where(s => s.wRefNo == o.wOperateRefNo).Select(c => c.wOperateStatus).FirstOrDefault());
                                    _rtnList.ToList().ForEach(o => o.wOperateStatusDesc = _ValueResult.Where(s => s.wRefNo == o.wOperateRefNo).Select(c => c.wOperateStatusDesc).FirstOrDefault());
                                }
                            }
                        }
                    }
                }
                pMsg = string.IsNullOrEmpty(pMsg) ? "OK" : pMsg;
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetSpecialIOUTranByCage", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetSpecialIOUTranReturnResult> GetSpecialIOUTranReturn(GetSpecialIOUTranReturnRt pRt, ref string pMsg) {
            List<GetSpecialIOUTranReturnResult> _rtnList = null;
            try {
                using (MarkerDataContext _dc = new MarkerDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    var _lineGrp = "";
                    _dc.GetLineGrp(String.IsNullOrWhiteSpace(pRt.bUsrId) ? pRt.bFromIPadUserId : pRt.bUsrId, ref _lineGrp);
                    pRt.pUserLineGrp = _lineGrp;

                    _rtnList = _dc.GetSpecialIOUTranReturn(pRt.pCageCodeIn, pRt.pTranType, pRt.pRefNo, pRt.pUserLineGrp, ref pMsg).ToList();
                }
                pMsg = string.IsNullOrEmpty(pMsg) ? "OK" : pMsg;
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetSpecialIOUTranReturn", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public bool CreditCheckExists(CreditCheckExistsRt pRt) {
            bool _result = false;

            try {
                using (MarkerDataContext _dc = new MarkerDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _result = _dc.GetAgentCredit_ByFilter(null, pRt.pAgentCodeIn, null, null, null).Where(x => x.wCurrCode == pRt.pCurrCode).Count() > 0;
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("CreditCheckExists", _ex);
                throw new Exception("CreditCheckExists: " + _ex.Message);
            }
            return _result;
        }

        //Marker 貸款管理
        #region "Marker 貸款管理"

        //GetIOUTran_ByCage
        public List<GetIOUTran_ByCageResult> GetIOUTran_ByCage(GetIOUTran_ByCageRt pRt, ref string pMsg) {
            List<GetIOUTran_ByCageResult> _rtnList = new List<GetIOUTran_ByCageResult>();
            try {
                using (MarkerDataContext _dc = new MarkerDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetIOUTran_ByCage(pRt.pAllLevelAgentCodeIn, pRt.pStatus, pRt.pPendingAmount, pRt.pIOUType,
                            pRt.pCurDateFrom, pRt.pCurDateTo, pRt.pCompNo, pRt.pRefNo, pRt.pCompLocation, pRt.pCompLocationGrp,
                            pRt.pCurrCode, pRt.pLineGrp, pRt.pCageCodeIn, pRt.pTranType, pRt.bPageNum, pRt.bPageSize, ref pMsg).ToList();
                }
                pMsg = string.IsNullOrEmpty(pMsg) ? "OK" : pMsg;
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }

        }

        //GetIOUTran_Return
        public List<GetIOUTran_ReturnResult> GetIOUTran_Return(GetIOUTran_ReturnRt pRt, ref string pMsg) {
            List<GetIOUTran_ReturnResult> _rtnList = new List<GetIOUTran_ReturnResult>();
            try {
                using (MarkerDataContext _dc = new MarkerDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetIOUTran_Return(pRt.pTranType, pRt.pRefNo, pRt.pLineGrp, ref pMsg).ToList();
                }
                pMsg = string.IsNullOrEmpty(pMsg) ? "OK" : pMsg;
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        //GetIOUTran_Return
        public List<GetIOUTran_Return_MarkerDtlResult> GetIOUTran_Return_MarkerDtl(GetIOUTran_ReturnRt pRt, ref string pMsg) {
            List<GetIOUTran_Return_MarkerDtlResult> _rtnList = new List<GetIOUTran_Return_MarkerDtlResult>();
            try {
                using (MarkerDataContext _dc = new MarkerDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetIOUTran_Return_MarkerDtl(pRt.pTranType, pRt.pRefNo, pRt.pLineGrp, ref pMsg).ToList();
                }
                pMsg = string.IsNullOrEmpty(pMsg) ? "OK" : pMsg;
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }
        //GetIOUTran_ByRowID
        public GetIOUTran_ByRowIDResult GetIOUTran_ByRowID(GetIOUTran_ByRowIDRt pRt, ref string pMsg) {
            GetIOUTran_ByRowIDResult _rtn = null;
            try {
                using (MarkerDataContext _dc = new MarkerDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetIOUTran_ByRowID(pRt.pRowID, pRt.pRefNo).FirstOrDefault();
                }
                pMsg = "OK";
                //pMsg = string.IsNullOrEmpty(pMsg) ? "OK" : pMsg;
                return _rtn;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }
        /*comment原因：沒有用到，改為Set_TransferCentre
        //SetIOUTran
        public long SetIOUTran(SetIOUTranRt pRt, ref int? pErrCode, ref string pMsg) {
            long? _rtnRowId = null;
            try {
                using (MarkerDataContext _dc = new MarkerDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetIOUTran_ByRowIDResult>(pRt.pIOUTranData).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);

                    //未完成，要調用SetTransferCentre

                }
                pMsg = "OK";
                //pMsg = string.IsNullOrEmpty(pMsg) ? "OK" : pMsg;

                return _rtnRowId ?? 0;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }

        }
        */
        //GetIOUPenalty_Grp_FirstRow_Marker
        public GetIOUPenalty_Grp_FirstRow_MarkerResult GetIOUPenalty_Grp_FirstRow(GetIOUPenalty_Grp_FirstRow_MarkerRt pRt, ref string pMsg) {
            GetIOUPenalty_Grp_FirstRow_MarkerResult _rtn = null;
            try {
                using (MarkerDataContext _dc = new MarkerDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetIOUPenalty_Grp_FirstRow_Marker(pRt.pAgentCodeIn, pRt.pIOURid, pRt.pPenaltyRID, pRt.pOutStandOnly, pRt.pMtype, pRt.pLocation).FirstOrDefault();
                }
                pMsg = "OK";
                return _rtn;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }

        }

        public List<GetAgentAuthByCodeInResult> GetAgentAuthByCodeIn(GetAgentAuthByCodeInRt pRt, ref string pMsg) {
            List<GetAgentAuthByCodeInResult> _rtnList = new List<GetAgentAuthByCodeInResult>();
            try {
                using (MarkerDataContext _dc = new MarkerDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetAgentAuthByCodeIn(pRt.pAgentCodeIn, pRt.pType).ToList();
                }
                pMsg = "OK";
                //pMsg = string.IsNullOrEmpty(pMsg) ? "OK" : pMsg;
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetIOUBonusStatusResult> GetIOUBonusStatus(GetIOUBonusStatusRt pRt, ref string pMsg) {
            List<GetIOUBonusStatusResult> _rtnList = new List<GetIOUBonusStatusResult>();
            try {
                using (MarkerDataContext _dc = new MarkerDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetIOUBonusStatus(pRt.pRefNo).ToList();
                }
                pMsg = "OK";
                //pMsg = string.IsNullOrEmpty(pMsg) ? "OK" : pMsg;
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetIOUCreditSummaryResult> GetIOUCreditSummary(GetIOUCreditSummaryRt pRt, ref string pMsg) {
            List<GetIOUCreditSummaryResult> _rtnList = new List<GetIOUCreditSummaryResult>();
            try {
                using (MarkerDataContext _dc = new MarkerDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetIOUCreditSummary(pRt.pAgentCodeIn, pRt.pCageCodeIn, pRt.pLocation, pRt.pLocationGrp, pRt.pCurrCode).ToList();
                }
                pMsg = "OK";
                //pMsg = string.IsNullOrEmpty(pMsg) ? "OK" : pMsg;
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetIOUCreditSummaryV2Result> GetIOUCreditSummaryV2(GetIOUCreditSummaryV2Rt pRt, ref string pMsg) {
            List<GetIOUCreditSummaryV2Result> _rtnList = new List<GetIOUCreditSummaryV2Result>();
            try {
                using (MarkerDataContext _dc = new MarkerDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetIOUCreditSummaryV2(pRt.pAgentCodeIn, pRt.pCageCodeIn, pRt.pLocation, pRt.pLocationGrp, pRt.pCurrCode, pRt.pRollSource).ToList();
                }
                pMsg = "OK";
                //pMsg = string.IsNullOrEmpty(pMsg) ? "OK" : pMsg;
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCapitalTranFreezeDtl_Amount_ByRefNoIOUTypeResult> GetCapitalTranFreezeDtl_Amount_ByRefNoIOUType(GetCapitalTranFreezeDtl_Amount_ByRefNoIOUTypeRt pRt, ref string pMsg) {
            List<GetCapitalTranFreezeDtl_Amount_ByRefNoIOUTypeResult> _rtnList = new List<GetCapitalTranFreezeDtl_Amount_ByRefNoIOUTypeResult>();
            try {
                using (MarkerDataContext _dc = new MarkerDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetCapitalTranFreezeDtl_Amount_ByRefNoIOUType(pRt.pRefNo, pRt.pIOUType).ToList();
                }
                pMsg = "OK";
                //pMsg = string.IsNullOrEmpty(pMsg) ? "OK" : pMsg;
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetAgentIOUContractNoListResult> GetAgentIOUContractNoList(GetAgentIOUContractNoListRt pRt, ref string pMsg) {
            List<GetAgentIOUContractNoListResult> _rtnList = new List<GetAgentIOUContractNoListResult>();
            try {
                using (MarkerDataContext _dc = new MarkerDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetAgentIOUContractNoList(pRt.pAgentCodeIn, pRt.pIOUType, pRt.pRowID, pRt.pAction).ToList();
                }
                pMsg = "OK";
                //pMsg = string.IsNullOrEmpty(pMsg) ? "OK" : pMsg;
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetAgentSummary_UpLvInfoResult> GetAgentSummary_UpLvInfo(GetAgentSummary_UpLvInfoRt pRt, ref string pMsg) {
            List<GetAgentSummary_UpLvInfoResult> _rtnList = new List<GetAgentSummary_UpLvInfoResult>();
            try {
                using (MarkerDataContext _dc = new MarkerDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetAgentSummary_UpLvInfo(pRt.bCageCodeIn, pRt.pAgentCodeIn, pRt.pShow2ndShareIOU).ToList();
                }
                pMsg = "OK";
                //pMsg = string.IsNullOrEmpty(pMsg) ? "OK" : pMsg;
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public int GetIOUTran_Count_WithSameRefNo(GetIOUTran_Count_WithSameRefNoRt pRt, ref string pMsg) {
            int? _rtn = 0;
            try {
                using (MarkerDataContext _dc = new MarkerDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetIOUTran_Count_WithSameRefNo(pRt.pRowID, pRt.pRefNo, ref _rtn, ref pMsg);
                }
                pMsg = string.IsNullOrEmpty(pMsg) ? "OK" : pMsg;
                return _rtn ?? 0;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public int GetCustWinLossTranOnBoard(GetCustWinLossTranOnBoardRt pRt, ref string pMsg) {
            int? _rtn = 0;
            try {
                using (MarkerDataContext _dc = new MarkerDataContext(SUNERPConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetCustWinLossTranOnBoard(pRt.bCageCodeIn, pRt.pAgentCodeIn, pRt.pLineGrp, ref _rtn, ref pMsg);
                }
                pMsg = string.IsNullOrEmpty(pMsg) ? "OK" : pMsg;
                return _rtn ?? 0;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetAgentChipSummary_AmountByCurrCodeResult> GetAgentChipSummary_AmountByCurrCode(GetAgentChipSummary_AmountByCurrCodeRt pRt, ref string pMsg) {
            List<GetAgentChipSummary_AmountByCurrCodeResult> _rtn = new List<GetAgentChipSummary_AmountByCurrCodeResult>();
            try {
                using (MarkerDataContext _dc = new MarkerDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetAgentChipSummary_AmountByCurrCode(pRt.pAgentCodeIn, pRt.pLocation, pRt.pCompNo, pRt.bCageCodeIn).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetAgentChipSummary_AmountByCurrCode", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public List<GetAgentSummary_BAmountByCurrCodeResult> GetAgentSummary_BAmountByCurrCode(GetAgentSummary_BAmountByCurrCodeRt pRt, ref string pMsg) {
            List<GetAgentSummary_BAmountByCurrCodeResult> _rtnList = new List<GetAgentSummary_BAmountByCurrCodeResult>();
            try {
                using (MarkerDataContext _dc = new MarkerDataContext(connectionString)) {
                    _dc.CommandTimeout = 300;
                    _rtnList = _dc.GetAgentSummary_BAmountByCurrCode(pRt.pAgentCodeIn, pRt.pYear, pRt.pMonth, pRt.pCardCodeIn, pRt.pShowCommDrink, pRt.pLocation, pRt.pCompNo, pRt.bCageCodeIn, pRt.pCurrCode).ToList();
                }
                pMsg = "OK";
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetAgentSummary_HoldChipAmtByCurrCodeResult> GetAgentSummary_HoldChipAmtByCurrCode(GetAgentSummary_HoldChipAmtByCurrCodeRt pRt, ref string pMsg) {
            List<GetAgentSummary_HoldChipAmtByCurrCodeResult> _rtnList = new List<GetAgentSummary_HoldChipAmtByCurrCodeResult>();
            try {
                using (MarkerDataContext _dc = new MarkerDataContext(connectionString)) {
                    _dc.CommandTimeout = 300;
                    _rtnList = _dc.GetAgentSummary_HoldChipAmtByCurrCode(pRt.pAgentCodeIn, pRt.pYear, pRt.pMonth, pRt.pCardCodeIn, pRt.pShowCommDrink, pRt.pLocation, pRt.pCompNo, pRt.bCageCodeIn, pRt.pCurrCode).ToList();
                }
                pMsg = "OK";
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetChipTranResult> GetChipTran(GetChipTranRt pRt, ref string pMsg) {
            List<GetChipTranResult> _rtnList = new List<GetChipTranResult>();
            try {
                using (MarkerDataContext _dc = new MarkerDataContext(connectionString)) {
                    _rtnList = _dc.GetChipTran(pRt.pAgentCodeIn, pRt.pAgentCName, pRt.bUserLineGrp, pRt.pLocation, pRt.pLocationGrp, pRt.pCompNo, pRt.bCageCodeIn, pRt.pCurrCode, pRt.pFmDate, pRt.pToDate, pRt.pType, pRt.pTranType, pRt.pStatus, pRt.pDepositor, pRt.pIsInternal, pRt.pIsIncForeignGrp, pRt.pIsShowBPlay_B, pRt.bSort, pRt.bPageNum, pRt.bPageSize, pRt.pIsSysTran).ToList();
                }
                pMsg = "OK";
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public decimal GetAgentSelfTotalAmtByAgentCodeIn(GetAgentSelfTotalAmtByAgentCodeInRt pRt, ref string pMsg) {
            decimal? pAgentSelfTotalAmount = 0;
            try {
                using (MarkerDataContext _dc = new MarkerDataContext(connectionString)) {
                    int _rtn = _dc.GetAgentSelfTotalAmtByAgentCodeIn(pRt.pAgentCodeIn, ref pAgentSelfTotalAmount);
                }
                pMsg = "OK";
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
            return pAgentSelfTotalAmount ?? 0;
        }
        #endregion "Marker 貸款管理"



        public List<GetSpecialIOUTranByCage_ReturnResult> GetSpecialIOUTranByCage_Return(GetSpecialIOUTranByCage_ReturnRt pRt, ref string pMsg) {
            List<GetSpecialIOUTranByCage_ReturnResult> _rtnList = new List<GetSpecialIOUTranByCage_ReturnResult>();
            try {
                using (MarkerDataContext _dc = new MarkerDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetSpecialIOUTranByCage_Return(pRt.pCageCodeIn, pRt.pTranType, pRt.pRefNo, pRt.pLineGrp, pRt.pSort, pRt.bPageNum, pRt.bPageSize).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetSpecialIOUTranByCage_Return", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }


        public List<GetSpecialIOUTran_SameRefNoResult> GetSpecialIOUTran_SameRefNo(GetSpecialIOUTran_SameRefNoRt pRt, ref string pMsg) {
            List<GetSpecialIOUTran_SameRefNoResult> _rtnList = new List<GetSpecialIOUTran_SameRefNoResult>();
            try {
                using (MarkerDataContext _dc = new MarkerDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetSpecialIOUTran_SameRefNo(pRt.pRowId, pRt.pRefNo).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetSpecialIOUTran_SameRefNo", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetIOUTran_BySIOURefNoResult> GetIOUTran_BySIOURefNo(GetIOUTran_BySIOURefNoRt pRt, ref string pMsg) {
            List<GetIOUTran_BySIOURefNoResult> _rtnList = new List<GetIOUTran_BySIOURefNoResult>();
            try {
                using (MarkerDataContext _dc = new MarkerDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetIOUTran_BySIOURefNo(pRt.pSPIOURefNo, pRt.pLineGrp).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetIOUTran_BySIOURefNo", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public GetSpecialIOUTran_ByRowIdResult GetSpecialIOUTran_ByRowId(GetSpecialIOUTran_ByRowIdRt pRt, ref string pMsg) {
            GetSpecialIOUTran_ByRowIdResult _rtnList = new GetSpecialIOUTran_ByRowIdResult();
            try {
                using (MarkerDataContext _dc = new MarkerDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetSpecialIOUTran_ByRowId(pRt.pRowId, pRt.pRefNo).FirstOrDefault();
                    if (_rtnList != null) {
                        if (IsOperateNewDbFlow()) {
                            List<WS_OPDB.OpCodeKeyModel> _keyList = new List<WS_OPDB.OpCodeKeyModel>();
                            _keyList.Add(new WS_OPDB.OpCodeKeyModel() { wKey = _rtnList.wOperateRefNo });
                            WS_OPDB.OPDB_GetValue_ByCodeKeyListRt _valueRt = new WS_OPDB.OPDB_GetValue_ByCodeKeyListRt();
                            _valueRt.pOpKeyList = _keyList.ToArray();

                            WS_OPDB.OperateDbSoapClient _ops = new WS_OPDB.OperateDbSoapClient();
                            List<WS_OPDB.OPDB_GetOperateTranStatus_ByRefNoResult> _ValueResult = _ops.OPDB_GetOperateTranStatus_ByRefNo(_valueRt, ref pMsg).ToList();
                            if (pMsg == "OK") {
                                if (_ValueResult != null && _ValueResult.Count > 0) {
                                    _rtnList.wOperateStatus = _ValueResult.Where(s => s.wRefNo == _rtnList.wOperateRefNo).Select(c => c.wOperateStatus).FirstOrDefault();
                                    _rtnList.wOperateStatusDesc = _ValueResult.Where(s => s.wRefNo == _rtnList.wOperateRefNo).Select(c => c.wOperateStatusDesc).FirstOrDefault();
                                }
                            }
                        }
                    }
                    pMsg = string.IsNullOrEmpty(pMsg) ? "OK" : pMsg;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetSpecialIOUTran_ByRowId", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetSPOrIOUTranForRelationResult> GetSPOrIOUTranForRelation(GetSPOrIOUTranForRelationRt pRt, ref string pMsg) {
            List<GetSPOrIOUTranForRelationResult> _rtnList = new List<GetSPOrIOUTranForRelationResult>();
            try {
                using (MarkerDataContext _dc = new MarkerDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetSPOrIOUTranForRelation(pRt.pRefNo, pRt.pAgentCodeIn, pRt.pStatus, pRt.pLineGrp, pRt.pMode, pRt.bPageNum, pRt.bPageSize).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetSPOrIOUTranForRelation", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }


        public bool CheckForeignTourNo(CheckForeignTourNoRt pRt) {
            try {
                using (MarkerDataContext _dc = new MarkerDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    return _dc.CheckForeignTourNo(pRt.pAgentCodeIn, pRt.pLocation, pRt.pForeignTourNo) > 0;
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("CheckForeignTourNo", _ex);
                throw new Exception(_ex.Message);
            }
        }

        #region 月結貸款配置管理
        //GetIOUBonusWorkList
        public List<GetIOUBonusWorkListResult> GetIOUBonusWorkList(GetIOUBonusWorkListRt pRt, ref string pMsg) {
            List<GetIOUBonusWorkListResult> _rtnList = new List<GetIOUBonusWorkListResult>();
            try {
                using (MarkerDataContext _dc = new MarkerDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetIOUBonusWorkList(pRt.pLineGrp, pRt.pStatus, pRt.pNormalMDay, pRt.pAgentCodeIn, pRt.pConditionType, pRt.pIOURefNos, pRt.bSort, pRt.bPageNum, pRt.bPageSize).ToList();
                }
                pMsg = "OK";
                //pMsg = string.IsNullOrEmpty(pMsg) ? "OK" : pMsg;
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetIOUBonusWorkList", _ex);
                throw new Exception(_ex.Message);
            }
        }

        //SetIOUBonusWorkList
        public void SetIOUBonusWorkList(SetIOUBonusWorkListRt pRt, ref int? pErrCode, ref string pMsg) {
            try {
                using (MarkerDataContext _dc = new MarkerDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _dc.SetIOUBonusWorkList(ref pErrCode, ref pMsg, pRt.pData.wTranNo, pRt.pData.wAgentCodeIn, pRt.pData.wCurrCode,
                        pRt.pData.wFxRate, pRt.pData.wCompNo, pRt.pData.wDiffAmt, pRt.pData.wHoldAgentCodeIn, pRt.pData.wCompleteYear,
                        pRt.pData.wCompleteMonth, pRt.pData.wStatus, pRt.pData.wPartialPercentage, pRt.pData.wShareRolling, pRt.pData.wIOURolling,
                        pRt.pData.wCIOURolling, pRt.pData.wMIOURolling, pRt.pData.wUpdBy, pRt.bUserLineGrp);

                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                //pMsg = string.IsNullOrEmpty(pMsg) ? "OK" : pMsg;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        //GetIOUBonusWorkListDtl
        public List<GetIOUBonusWorkListDtlResult> GetIOUBonusWorkListDtl(GetIOUBonusWorkListDtlRt pRt, ref string pMsg) {
            List<GetIOUBonusWorkListDtlResult> _rtnList = new List<GetIOUBonusWorkListDtlResult>();
            try {
                using (MarkerDataContext _dc = new MarkerDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetIOUBonusWorkListDtl(pRt.pRollTranNo).ToList();
                }
                pMsg = "OK";
                //pMsg = string.IsNullOrEmpty(pMsg) ? "OK" : pMsg;
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetIOUBonusWorkList", _ex);
                throw new Exception(_ex.Message);
            }
        }
        #endregion

        #region printout
        public decimal GetVwIOUTran_ByRowIDOutStanding(GetVwIOUTran_ByRowIDOutStandingRt pRt, ref string pBorrower, ref string pCustIDNo) {
            decimal? _return = 0;
            try {
                using (MarkerDataContext _dc = new MarkerDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _dc.GetVwIOUTran_ByRowIDOutStanding(pRt.pRowID, pRt.pRefNo, ref pBorrower, ref pCustIDNo, ref _return);
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetVwIOUTran_ByRowIDOutStanding", _ex);
                throw new Exception(_ex.Message);
            }
            return _return ?? 0;
        }

        public GetIOUTran_RptAustResult GetIOUTran_RptAust(GetIOUTran_RptAustRt pRt) {
            GetIOUTran_RptAustResult _result = new GetIOUTran_RptAustResult();
            try {
                using (MarkerDataContext _dc = new MarkerDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _result = _dc.GetIOUTran_RptAust(pRt.RowID, pRt.pIsEnablePrintContractNo).FirstOrDefault();
                    if (_result != null) {
                        var _lst = _dc.GetCountryCode();
                        String _zipStr = String.Join("|\\+", _lst.Select(q => q.wDialCode.ToString()).ToList());
                        _zipStr = "(" + _zipStr + ")";

                        System.Text.RegularExpressions.Regex reg = new System.Text.RegularExpressions.Regex(_zipStr);

                        _result.wAgentZip = reg.Match(_result.wAgentTel).Value.ToString();
                        _result.wAgentTel = reg.Replace(_result.wAgentTel, "");
                    }
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetIOUTran_RptAust", _ex);
                throw new Exception(_ex.Message);
            }
            return _result;
        }


        public DataContext.MarkerContext.GetAgentByCodeInResult GetAgentByCodeIn(RollsMary.Data.RequestModels.GetAgentByCodeInRt pRt) {
            DataContext.MarkerContext.GetAgentByCodeInResult _return = null;
            try {
                using (MarkerDataContext _dc = new MarkerDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _return = _dc.GetAgentByCodeIn(pRt.pAgentCodeIn).FirstOrDefault();
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetAgentByCodeIn", _ex);
                throw new Exception(_ex.Message);
            }
            return _return;
        }
        #endregion printout 

        public GetIOUPenaltyGenInfoResult GetIOUPenaltyGenInfo(GetIOUPenaltyGenInfoRt pRt, ref string pMsg) {
            GetIOUPenaltyGenInfoResult _rtnList = new GetIOUPenaltyGenInfoResult();
            try {
                using (MarkerDataContext _dc = new MarkerDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetIOUPenaltyGenInfo(pRt.pYearMth, pRt.pLineGrp, pRt.pMType).FirstOrDefault();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetIOUPenaltyGenInfoResult", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetRptIOUPenalty_DtlResult> GetRptIOUPenalty_Dtl(GetRptIOUPenalty_DtlRt pRt, ref string pMsg) {
            List<GetRptIOUPenalty_DtlResult> _rtnList = new List<GetRptIOUPenalty_DtlResult>();
            try {
                using (MarkerDataContext _dc = new MarkerDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetRptIOUPenalty_Dtl(pRt.bMainCompNo, pRt.pCompNo, pRt.pAgentCodeIn, pRt.pRefNo, pRt.pGenerateDate, pRt.pYearMth, pRt.pStartDate,
                                                    pRt.pCutOffDate, pRt.pShowLineGrp, pRt.pShowDisable, pRt.pShowRemainPenalty, pRt.pShowLineGrp, pRt.pPreview, pRt.pUpdBy).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetRptIOUPenalty_Dtl", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetSpecialIOUPenalty_DtlResult> GetSpecialIOUPenalty_Dtl(GetSpecialIOUPenalty_DtlRt pRt, ref string pMsg) {
            List<GetSpecialIOUPenalty_DtlResult> _rtnList = new List<GetSpecialIOUPenalty_DtlResult>();
            try {
                using (MarkerDataContext _dc = new MarkerDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetSpecialIOUPenalty_Dtl(pRt.bMainCompNo, pRt.pCompNo, pRt.bMainCageCodeIn, pRt.pCageCodeIn, pRt.pAgentCodeIn, pRt.pRefNo, pRt.pGenerateDate, pRt.pYearMth, pRt.pStartDate,
                                                        pRt.pCutOffDate, pRt.pLineGrp, pRt.pShowDisable, pRt.pShowRemainPenalty, pRt.pShowLineGrp, pRt.pPreview, pRt.pUpdBy, pRt.pMType).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetSpecialIOUPenalty_Dtl", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetAgentCapitalResult> GetAgentCapital(GetAgentCapitalRt pRt, ref string pMsg) {
            List<GetAgentCapitalResult> _rtn = new List<GetAgentCapitalResult>();
            try {
                using (MarkerDataContext _dc = new MarkerDataContext(connectionString)) {
                    _rtn = _dc.GetAgentCapital(pRt.pAgentCodeIn, pRt.pCurrCode).ToList();
                }
                pMsg = "OK";
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }

            return _rtn;
        }

        public List<GetAgentCredit_AgentSummaryResult> GetAgentCredit_AgentSummary(GetAgentCapitalRt pRt, ref string pMsg) {
            List<GetAgentCredit_AgentSummaryResult> _rtn = new List<GetAgentCredit_AgentSummaryResult>();
            try {
                using (MarkerDataContext _dc = new MarkerDataContext(connectionString)) {
                    _rtn = _dc.GetAgentCredit_AgentSummary(pRt.pAgentCodeIn, pRt.pCurrCode).ToList();
                }
                pMsg = "OK";
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }

            return _rtn;
        }

        public GetPrintData_IOUTranResult GetPrintData_IOUTran(GetPrintData_IOUTranRt pRt, ref string pMsg) {
            GetPrintData_IOUTranResult _rtn = new GetPrintData_IOUTranResult();
            try {
                using (MarkerDataContext _dc = new MarkerDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetPrintData_IOUTran(pRt.pRowId, pRt.pIsEnablePrintContractNo, pRt.pIsIOURefNo_AutoGen, pRt.pExtLineGrp).FirstOrDefault();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetPrintData_IOUTran", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public List<GetIOUTran_BySearchResult> GetIOUTran_BySearch(GetIOUTran_BySearchRt pRt, ref string pMsg) {
            List<GetIOUTran_BySearchResult> _rtn = new List<GetIOUTran_BySearchResult>();
            try {
                using (MarkerDataContext _dc = new MarkerDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetIOUTran_BySearch(pRt.pRefNo, pRt.pAgentCode, pRt.pAgentCName, pRt.pAgentEName, pRt.bPageNum, pRt.bPageSize).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetIOUTran_BySearch", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public List<GetSpIOUTran_BySearchResult> GetSpIOUTran_BySearch(GetIOUTran_BySearchRt pRt, ref string pMsg) {
            List<GetSpIOUTran_BySearchResult> _rtn = new List<GetSpIOUTran_BySearchResult>();
            try {
                using (MarkerDataContext _dc = new MarkerDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetSpIOUTran_BySearch(pRt.pRefNo, pRt.pAgentCode, pRt.pAgentCName, pRt.pAgentEName, pRt.pType, pRt.bPageNum, pRt.bPageSize).ToList();
                    if (_rtn != null && _rtn.Count > 0) {
                        if (IsOperateNewDbFlow()) {
                            List<WS_OPDB.OpCodeKeyModel> _keyList = new List<WS_OPDB.OpCodeKeyModel>();
                            _keyList = (from o in _rtn
                                        where !string.IsNullOrEmpty(o.wOperateRefNo)
                                        group o by o.wOperateRefNo into g
                                        select new WS_OPDB.OpCodeKeyModel() { wKey = g.Key }).ToList();

                            WS_OPDB.OPDB_GetValue_ByCodeKeyListRt _valueRt = new WS_OPDB.OPDB_GetValue_ByCodeKeyListRt();
                            _valueRt.pOpKeyList = _keyList.ToArray();

                            WS_OPDB.OperateDbSoapClient _ops = new WS_OPDB.OperateDbSoapClient();
                            List<WS_OPDB.OPDB_GetOperateTranStatus_ByRefNoResult> _ValueResult = _ops.OPDB_GetOperateTranStatus_ByRefNo(_valueRt, ref pMsg).ToList();
                            if (pMsg == "OK") {
                                if (_ValueResult != null && _ValueResult.Count > 0) {
                                    _rtn.ToList().ForEach(o => o.wOperateStatus = _ValueResult.Where(s => s.wRefNo == o.wOperateRefNo).Select(c => c.wOperateStatus).FirstOrDefault());
                                    _rtn.ToList().ForEach(o => o.wOperateStatusDesc = _ValueResult.Where(s => s.wRefNo == o.wOperateRefNo).Select(c => c.wOperateStatusDesc).FirstOrDefault());
                                }
                            }
                        }
                    }
                    pMsg = string.IsNullOrEmpty(pMsg) ? "OK" : pMsg;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetSpIOUTran_BySearch", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public GetCheckAgentCreditExpiryDateResult GetCheckAgentCreditExpiryDate(GetCheckAgentCreditExpiryDateRt pRt, ref string pMsg) {
            GetCheckAgentCreditExpiryDateResult _rtn = new GetCheckAgentCreditExpiryDateResult();
            try {
                using (MarkerDataContext _dc = new MarkerDataContext(connectionString)) {
                    _rtn = _dc.GetCheckAgentCreditExpiryDate(pRt.pAgentCodeIn).FirstOrDefault();
                }
                pMsg = "OK";
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public List<GetIOUContractNoResult> GetIOUContractNo(GetIOUContractNoRt pRt, ref string pMsg) {
            List<GetIOUContractNoResult> _rtn = new List<GetIOUContractNoResult>();
            try {
                using (MarkerDataContext _dc = new MarkerDataContext(connectionString)) {
                    _rtn = _dc.GetIOUContractNo(pRt.pAgentCodeIn, pRt.pIOUType).ToList();
                }
                pMsg = "OK";
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public List<GetIOUTran_ByGuidResult> GetIOUTran_ByGuid(GetIOUTran_ByGuidRt pRt, ref string pMsg) {
            List<GetIOUTran_ByGuidResult> _rtn = new List<GetIOUTran_ByGuidResult>();
            try {
                using (MarkerDataContext _dc = new MarkerDataContext(connectionString)) {
                    _rtn = _dc.GetIOUTran_ByGuid(pRt.pGuid).ToList();
                }
                pMsg = "OK";
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }
        public List<GetIOUTranSource_ByGuidResult> GetIOUTranSource_ByGuid(GetIOUTran_ByGuidRt pRt, ref string pMsg) {
            List<GetIOUTranSource_ByGuidResult> _rtn = new List<GetIOUTranSource_ByGuidResult>();
            try {
                using (MarkerDataContext _dc = new MarkerDataContext(connectionString)) {
                    _rtn = _dc.GetIOUTranSource_ByGuid(pRt.pGuid).ToList();
                }
                pMsg = "OK";
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public bool IsOperateNewDbFlow() {
            using (MarkerDataContext _dc = new MarkerDataContext(connectionString)) {
                if (_dc.GetSysTable_ByItemCode_Marker(ConstantString.KEY_IS_OPERATE_NEW_DB_FLOW).Select(s => s.wValue).FirstOrDefault() == "Y") {
                    return true;
                }
            }
            return false;
        }

        #region eCreditTranPreset
        public List<GetCreditTranPresetByAgentCodeInResult> GetCreditTranPresetByAgentCodeIn(GetCreditTranPresetByAgentCodeInRt pRt, ref string pMsg) {
            List<GetCreditTranPresetByAgentCodeInResult> _rtn = new List<GetCreditTranPresetByAgentCodeInResult>();
            try {
                using (MarkerDataContext _dc = new MarkerDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetCreditTranPresetByAgentCodeIn(pRt.pAgentCodeIn, pRt.pCurrCode).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public List<GetCreditTranPresetByRowIDResult> GetCreditTranPresetByRowID(GetByRowIdRt pRt, ref string pMsg) {
            List<GetCreditTranPresetByRowIDResult> _rtn = new List<GetCreditTranPresetByRowIDResult>();
            try {
                using (MarkerDataContext _dc = new MarkerDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetCreditTranPresetByRowID(pRt.RowID).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public List<SetCreditTranPresetResult> SetCreditTranPreset(SetCreditTranPresetRt pRt, ref int? pErrCode, ref string pMsg) {
            List<SetCreditTranPresetResult> _rtn = new List<SetCreditTranPresetResult>();
            try {
                using (MarkerDataContext _dc = new MarkerDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetCreditTranPresetByRowIDResult>(pRt.pData).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _rtn = _dc.SetCreditTranPreset(pXML, pRt.bActionType, pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtn;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<SetCreditTranPresetAmtDateExtendResult> SetCreditTranPresetAmtDateExtend(SetCreditTranPresetAmtDateExtendRt pRt, ref int? pErrCode, ref string pMsg) {
            List<SetCreditTranPresetAmtDateExtendResult> _rtn = new List<SetCreditTranPresetAmtDateExtendResult>();
            try {
                using (MarkerDataContext _dc = new MarkerDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetCreditTranPresetByRowIDResult>(pRt.pData).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _rtn = _dc.SetCreditTranPresetAmtDateExtend(pXML, pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtn;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetTelebetTranDtlResult> GetTelebetTranDtl(GetTelebetTranDtlRt pRt, ref string pMsg) {

            List<GetTelebetTranDtlResult> _rtnList = null;
            try {
                using (MarkerDataContext _dc = new MarkerDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetTelebetTranDtl(pRt.pRowID, pRt.pTelebetTranRid).ToList();
                    pMsg = "OK";
                }
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetTelebetTranDtl", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public long SetTelebetTranDtl(SetTelebetTranDtlRt pRt, ref int? pErrCode, ref string pMsg) {
            long? _rtnRowId = null;

            if (pRt == null || pRt.pData == null) {
                throw new Exception(Share.Resources.Lang.global_msgInvalidInputData);
            }

            pRt.pData.wCageCodeIn = pRt.bCageCodeIn;

            try {
                using (MarkerDataContext _dc = new MarkerDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    List<GetTelebetTranDtlResult> _lst = new List<GetTelebetTranDtlResult>();
                    _lst.Add(pRt.pData);

                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetTelebetTranDtlResult>(_lst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);


                    _dc.SetTelebetTranDtl(pXML, pRt.bActionType, pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg, ref _rtnRowId);

                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                //pMsg = string.IsNullOrEmpty(pMsg) ? "OK" : pMsg;

                return _rtnRowId ?? -1;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetTelebetTranDtl", _ex);
                throw new Exception(_ex.Message);
            }

        }

        public void SetIOUTranRoveRefNo(SetIOUTranRoveRefNoRt pRt, ref int? pErrCode, ref string pMsg) {
            try {
                using (MarkerDataContext _dc = new MarkerDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<IOUTranRoveRefNoEx>(pRt.pData).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);

                    _dc.SetIOUTranRoveRefNo(pXML, pRt.bMainCompNo, pRt.pUpdBy, ref pErrCode, ref pMsg);

                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetIOUTranForRoveRefNoResult> GetIOUTranForRoveRefNo(GetIOUTranForRoveRefNoRt pRt, ref string pMsg) {
            List<GetIOUTranForRoveRefNoResult> _rtnList = new List<GetIOUTranForRoveRefNoResult>();
            try {
                using (MarkerDataContext _dc = new MarkerDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetIOUTranForRoveRefNo(pRt.pCurDateFrom, pRt.pCurDateTo, pRt.pCompNo, pRt.pRefNo, pRt.pCompLocation, pRt.pCompLocationGrp,
                            pRt.pCageCodeIn, pRt.pAgentCodeIn, pRt.pBorrower, pRt.bPageNum, pRt.bPageSize, pRt.bSort, ref pMsg).ToList();
                }
                pMsg = string.IsNullOrEmpty(pMsg) ? "OK" : pMsg;
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }

        }
        #endregion
        #region CreditApplication
        public List<DataContext.SUNERP.MarkerContext.GetCreditApplicationListResult> GetCreditApplicationList(GetCreditApplicationListRt pRt, ref string pMsg) {
            List<DataContext.SUNERP.MarkerContext.GetCreditApplicationListResult> _rtn;
            try {
                using (DataContext.SUNERP.MarkerContext.MarkerDataContext _dc = new DataContext.SUNERP.MarkerContext.MarkerDataContext(SUNERPRptConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetCreditApplicationList(pRt.pAgentCodeIn, pRt.pCurrCode, pRt.pSubRecType, string.Join("|", pRt.pRecStatusKeys.Select(r => ((char)r).ToString())), pRt.pIsCompleted).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }
        #endregion
        public List<GetTelebetAgentWalletTranByRowIDResult> GetTelebetAgentWalletTranByRowID(GetTelebetAgentWalletTranByRowIDRt pRt, ref string pMsg) {
            List<GetTelebetAgentWalletTranByRowIDResult> _rtnList = new List<GetTelebetAgentWalletTranByRowIDResult>();
            try {
                using (MarkerDataContext _dc = new MarkerDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetTelebetAgentWalletTranByRowID(pRt.pRowID).ToList();
                }
                pMsg = string.IsNullOrEmpty(pMsg) ? "OK" : pMsg;
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }

        }
        public long SetProcessTelebetAgentWalletTran(SetProcessTelebetAgentWalletTranRt pRt, ref int? pErrCode, ref string pMsg) {
            long? _rtnRowId = null;
            SetProcessTelebetAgentWalletTranResult _rst = new SetProcessTelebetAgentWalletTranResult();
            try {
                using (MarkerDataContext _dc = new MarkerDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetTelebetAgentWalletTranByRowIDResult>(pRt.pData).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _rst = _dc.SetProcessTelebetAgentWalletTran(pXML, pRt.bMainCompNo, 0, pRt.pNonceToken, 'Y', ref pErrCode, ref pMsg).FirstOrDefault();
                    _rtnRowId = _rst == null ? 0 : _rst.RowID;
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnRowId ?? -1;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<CheckAgentIsCanCancelCreditResult> CheckAgentIsCanCancelCredit(CheckAgentIsCanCancelCreditRt pRt, ref string pMsg) {
            List<CheckAgentIsCanCancelCreditResult> _rtnList = new List<CheckAgentIsCanCancelCreditResult>();
            try {
                using (MarkerDataContext _dc = new MarkerDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.CheckAgentIsCanCancelCredit(pRt.pAgentCodeIn).ToList();
                }
                pMsg = string.IsNullOrEmpty(pMsg) ? "OK" : pMsg;
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetIOUTranForRoveRefNo", _ex);
                throw new Exception(_ex.Message);
            }

        }


        /// <summary>
        ///    OP#19745 加GUID 到LOG (eIVRActionVerifyRequestDtl.wTranGuid)
        /// </summary>
        /// <param name="pRt"></param>
        /// <param name="pMsg"></param>
        /// <returns></returns>
        public List<GetIVRActionVerifyRequestDtlByRidResult> GetIVRActionVerifyRequestDtlByRid(GetIVRActionVerifyRequestDtlByRidRt pRt, ref string pMsg) {
            List<GetIVRActionVerifyRequestDtlByRidResult> _rtnLst = new List<GetIVRActionVerifyRequestDtlByRidResult>();
            try {
                using (MarkerDataContext _dc = new MarkerDataContext(connectionString)) {
                    _rtnLst = _dc.GetIVRActionVerifyRequestDtlByRid(pRt.pRowID).ToList();
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnLst;
        }

        public long SetIVRActionVerifyRequestDtl(SetIVRActionVerifyRequestDtlRt pRt, ref string pMsg, ref int? pErrCode) {
            long? _rtnRid = null;
            try {
                using (MarkerDataContext _dc = new MarkerDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetIVRActionVerifyRequestDtlByRidResult>(pRt.pData).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _rtnRid = _dc.SetIVRActionVerifyRequestDtl(pXML, pRt.bMainCompNo, 0, pRt.bNonceToken, 'Y', ref pErrCode, ref pMsg).Select(s => s.RowID).FirstOrDefault();
                }
            } catch (Exception _ex) {

                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnRid ?? 0;
        }

        public List<GetBPlayTranDtl_MarkerResult> GetBPlayTranDtl_Marker(GetBPlayTranDtl_MarkerRt pRt, ref string pMsg) {
            List<GetBPlayTranDtl_MarkerResult> _rtnList = null;
            try {
                using (MarkerDataContext _dc = new MarkerDataContext(connectionString)) {

                    _rtnList = _dc.GetBPlayTranDtl_Marker(
                        pRt.pRowID,
                        pRt.pAgentCodeIn,
                        pRt.pBPlayTranRefNo,
                        pRt.pStartDate,
                        pRt.pEndDate,
                        pRt.pSettleDate,
                        pRt.pStatusBPlay,
                        pRt.pGameSite,
                        pRt.pRollTranYearMth,
                        pRt.pLineGrp,
                        pRt.pCageCodeIn,
                        pRt.bPageSize,
                        pRt.bPageNum
                        ).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }


        //2019-08-19 客人名稱名稱中客人黑名單時需要彈出提示
        public List<DataContext.SUNERP.MarkerContext.GetBlackListInfoByMatchKeyV2Result> GetBlackListInfoByMatchKeyV2(GetBlackListInfoByMatchKeyV2Rt pRt, ref string pMsg) {
            List<DataContext.SUNERP.MarkerContext.GetBlackListInfoByMatchKeyV2Result> _rtn = null;

            try {
                using (DataContext.SUNERP.MarkerContext.MarkerDataContext _dc = new DataContext.SUNERP.MarkerContext.MarkerDataContext(SUNERPConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    string strOut = string.Empty;
                    _rtn = _dc.GetBlackListInfoByMatchKeyV2(JsonConvert.SerializeObject(pRt.pCheckLst), pRt.pCompNo, 'Y', ref strOut).ToList();
                }
                pMsg = "OK";
                return _rtn;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetBlackListInfoByMatchKeyV2", _ex);
                throw new Exception(_ex.Message);
            }
        }


        // "SUNERP db"
        #region "SUNERP db"
        public List<DataContext.SUNERP.MarkerContext.GetTelebetWalletTranByRowIDResult> GetTelebetWalletTranByRowID(GetTelebetWalletTranByRowIDRt pRt, ref string pMsg) {
            List<DataContext.SUNERP.MarkerContext.GetTelebetWalletTranByRowIDResult> _rtnList = null;
            try {
                using (DataContext.SUNERP.MarkerContext.MarkerDataContext _dc = new DataContext.SUNERP.MarkerContext.MarkerDataContext(SUNERPConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetTelebetWalletTranByRowID(pRt.pRowID).ToList();

                }
                pMsg = "OK";
                return _rtnList;

            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetTelebetWalletTranByRowID", _ex);
                throw new Exception(_ex.Message);
            }

        }

        public long SetProcessTelebetWalletTran(SetProcessTelebetWalletTranRt pRt, ref int? pErrCode, ref string pMsg) {
            long? _rtnRowId = null;
            DataContext.SUNERP.MarkerContext.SetProcessTelebetWalletTranResult _rst = new DataContext.SUNERP.MarkerContext.SetProcessTelebetWalletTranResult();
            if (pRt == null || pRt.pData == null) {
                throw new Exception(Share.Resources.Lang.global_msgInvalidInputData);
            }
            if (pRt.pData != null && pRt.pData.Count() > 0) {
                pRt.pData.Where(r => string.IsNullOrEmpty(r.CageCodeIn)).ToList().ForEach(r => r.CageCodeIn = pRt.bCageCodeIn);
            }

            try {
                using (DataContext.SUNERP.MarkerContext.MarkerDataContext _dc = new DataContext.SUNERP.MarkerContext.MarkerDataContext(SUNERPConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<DataContext.SUNERP.MarkerContext.GetTelebetWalletTranByRowIDResult>(pRt.pData).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _rst = _dc.SetProcessTelebetWalletTran(pXML, pRt.bMainCompNo, 0, pRt.bNonceToken, 'Y', ref pErrCode, ref pMsg).FirstOrDefault();
                    _rtnRowId = _rst == null ? 0 : _rst.RowID;
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }

                return _rtnRowId ?? -1;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetProcessTelebetAgentWalletTran", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<DataContext.SUNERP.MarkerContext.GetAgentOverdueMarkerSummaryByAgentCodeInResult> GetAgentOverdueMarkerSummaryByAgentCodeIn(GetAgentOverdueMarkerSummaryByAgentCodeInRt pRt, ref string pMsg) {
            List<DataContext.SUNERP.MarkerContext.GetAgentOverdueMarkerSummaryByAgentCodeInResult> _rtnList = null;
            try {
                using (DataContext.SUNERP.MarkerContext.MarkerDataContext _dc = new DataContext.SUNERP.MarkerContext.MarkerDataContext(SUNERPConnectionString)) {
                    _rtnList = _dc.GetAgentOverdueMarkerSummaryByAgentCodeIn(pRt.pAgentCodeIn).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetAgentOverdueMarkerSummaryByAgentCodeIn", _ex);
                throw new Exception(_ex.Message);
            }
        }

        #endregion  "SUNERP db"


        //Move to Base
        //public string GetCentroidPersonCheckHTML(GetCentroidPersonCheckHTMLRt pRt, ref string pMsg) {
        //    //GetCentroidPersonCheckHTMLRp _rtn = new GetCentroidPersonCheckHTMLRp();
        //    string _rtn;
        //    CentroidPersonCheckHTMLRt _postContent = new CentroidPersonCheckHTMLRt() {
        //        junket_code = "SUNCITY",
        //        person_code = pRt.pAgentCode,
        //        person_name = pRt.pAgentName,
        //        person_id_type = pRt.pIDType,
        //        person_id_no = pRt.pIDNo,
        //        person_birthdate = pRt.pBirthDate,
        //        search_mode = pRt.pMode.ToString(),
        //        company_name_json = pRt.pCompanyName
        //    };

        //    try {
        //        string _clientCertPath = HttpContext.Current.Server.MapPath("./Cert/CentroidClientCert.cer");
        //        string _endPoint = StaticSysInfo.mSysTable.Where(q => q.wItemCode == "CENTROID_WEBAPI_ENDPOINT").FirstOrDefault().wValue;
        //        _rtn = PostCentroid(_endPoint + "/V1/person_check_html/", JsonConvert.SerializeObject(_postContent), _clientCertPath);
        //        pMsg = "OK";
        //    } catch (Exception _ex) {
        //        pMsg = _ex.Message;
        //        AcsUtils.WriteEvtLog("", _ex);
        //        throw new Exception(_ex.Message);
        //    }
        //    return _rtn;
        //}
    }

    //Move to Base
    //class CentroidPersonCheckHTMLRt {
    //    public string junket_code { get; set; }
    //    public string person_code { get; set; }
    //    public string person_name { get; set; }
    //    public string person_id_type { get; set; }
    //    public string person_id_no { get; set; }
    //    public DateTime person_birthdate { get; set; }
    //    public string search_mode { get; set; }
    //    public string[] company_name_json { get; set; }

    //}
}
