using AcsFabric.Data.Helper;
using Newtonsoft.Json;
using RollsMary.Data.Api.RequestModels;
using RollsMary.Data.Api.ResponseModels;
using RollsMary.Data.DataContext.TelebetContext;
using RollsMary.Data.RequestModels.Telebet;
using RollsMary.Share;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using RollsMary.Share.Models.SUNERP;
using RollsMary.Share.Resources;
using StackExchange.Redis;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Text.RegularExpressions;
using System.Xml.Linq;

namespace RollsMary.Data.Infos.Telebet {
    public class TelebetInfo {
        private string connectionString = RollsMary.Data.Properties.Settings.Default.RollsMaryConnectionString;
        private string connectionString_rpt = RollsMary.Data.Properties.Settings.Default.RollsMaryRptConnectionString;
        private string SUNERPConnectionString = RollsMary.Data.Properties.Settings.Default.SUNERPConnectionString;
        private string RedisConnectionString = AcsUtils.GetWebConfigValue("RedisConn");

        public List<GetCustomerTelbResult> GetCustomerTelb(GetCustomerTelbRt pRt, ref string pMsg) {
            List<GetCustomerTelbResult> _rtnList = null;
            try {
                using (TelebetDataContext _dc = new TelebetDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetCustomerTelb(pRt.pAgentCodeIn, pRt.pStatus, pRt.pCustCName, pRt.pTelbCustomerID, pRt.pUserLineGrp, pRt.pTelbSMS,
                        pRt.bSort, pRt.bPageNum, pRt.bPageSize).ToList();
                    pMsg = "OK";
                }
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetCustomerTelb", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public GetCustomer_ByRowID_TelebetResult GetCustomer_ByRowID_Telebet(RollsMary.Data.RequestModels.GetByRowIdRt pRt, ref string pMsg) {
            GetCustomer_ByRowID_TelebetResult _rtn = null;
            try {
                using (TelebetDataContext _dc = new TelebetDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetCustomer_ByRowID_Telebet(pRt.RowID).FirstOrDefault();
                }
                pMsg = "OK";
                return _rtn;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public void ActionTelebetMovement(ActionTelebetMovementRt pRt, ref string pCode, ref string pMsg, ref long? pRtnRequestRid, ref long? pRtnSessionID) {
            try {
                int? _errCode = 0;
                string _errMessage = "";
                bool _chkExtNo = false;
                int _extNo = 0;
                XElement pXML = null;
                string _pXMLStr = "";
                string _isLive = AcsUtils.GetWebConfigValue("isLive");
                string _testTelbExtNo = AcsUtils.GetWebConfigValue("TestTelbExtNo");

                using (TelebetDataContext _dc = new TelebetDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _dc.ActionTelebetMovement(pRt.pAction, pRt.pLogType, pRt.pOperateType, pRt.pTelbCustId, pRt.pSessionID,
                        pRt.pRollTranID, pRt.pRolling, pRt.pCompNo, pRt.pCageCodeIn, pRt.pCreditType, pRt.pCustomerRid, pRt.pTelSMS, pRt.pCurrCode, pRt.pRtnStatus,
                        pRt.pRtnResponse, pRt.pUpdBy, pRt.pReservationRid, pRt.pIsVoiceCall, ref pCode, ref pMsg, ref pRtnRequestRid, ref pRtnSessionID);//2018-02-22 R#44396,OP#15894 一次性買碼時間加入讓客人選擇 [語音]/[非語音]投注,默认为Y

                    if (pCode.ToString() == "0001") {
                        if (pRt.pLogType == "BUYCHIPONCE") {
                            var _cageLog = _dc.GetCustomerTelebetLog(null, pRt.pTelbCustId, "CAGE", pRt.pRollTranID, null, null, null).OrderByDescending(o => o.wCurDateTime).FirstOrDefault();
                            var _custLog = _dc.GetCustomerTelebetLog(null, null, null, null, _cageLog.wSessionID, "CUSTLOG", null).FirstOrDefault();

                            int _retryCount = 0;
                            while (!_chkExtNo && _retryCount < 30) {
                                _retryCount += 1;
                                if (_isLive == "Y" || _testTelbExtNo == "Y") {
                                    _extNo = GetTelebetExtNo(pRt.pCompNo ?? 0, pRt.pCageCodeIn ?? "");
                                } else {
                                    Random _r = new Random();
                                    _extNo = _r.Next(5000, 6000);
                                }
                                _cageLog.wExtNo = _custLog.wExtNo = _extNo.ToString();
                                _pXMLStr = Transform.ToXML<GetCustomerTelebetLogResult>(new List<GetCustomerTelebetLogResult>() { _cageLog, _custLog }).InnerXml;
                                pXML = XElement.Parse(_pXMLStr);
                                _dc.SetCustomerTelebetLog(pXML, 'U', pRt.pCompNo, "", ref _errCode, ref _errMessage);

                                if (_isLive == "Y" || _testTelbExtNo == "Y") {
                                    List<GetCustomerTelebetLogUsingExtNoResult> _logUsingExtNoList = _dc.GetCustomerTelebetLogUsingExtNo(pRt.pCompNo).Where(w => w.wExtNo == _extNo.ToString()).ToList();

                                    if (_logUsingExtNoList.Count == 1) {
                                        _chkExtNo = CallTelebetExtNo(_extNo, pRt.pTelSMS, pRtnRequestRid ?? 0, pRt.pCompNo ?? 0, pRt.pCageCodeIn ?? "");
                                    }
                                } else {
                                    _chkExtNo = true;
                                }
                            }

                            //Call SCM PreFundInRequest
                            CallPreFundInRequest(new CallPreFundInRequestRt {
                                pTelbCustId = pRt.pTelbCustId,
                                pCompNo = pRt.pCompNo ?? 0,
                                pCageCodeIn = pRt.pCageCodeIn ?? "",
                                pRequestID = _cageLog.RowID,
                                pRolling = pRt.pRolling ?? 0,
                                pCurrCode = pRt.pCurrCode,
                                pExtNo = _extNo.ToString(),
                                pTel = pRt.pTelSMS,
                                pUpdBy = pRt.pUpdBy,
                                pReservationRid = pRt.pReservationRid,
                                pIsVoiceCall = pRt.pIsVoiceCall

                            }, ref pCode, ref _errMessage);
                        }
                    }
                    //pMsg = "OK";  //這裡不需要設置為OK,因為前臺是判斷pCode的
                }
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("ActionTelebetMovement_TelebetInfo", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public void UpdateTelebetExtNo(UpdateTelebetExtNoRt pRt, ref string pCode, ref string pMsg) {
            try {
                List<GetCustomerTelebetLogResult> _lst = new List<GetCustomerTelebetLogResult>();
                int? _errCode = 0;
                string _errMessage = "";
                bool _chkExtNo = false;
                int _extNo = 0;
                XElement pXML = null;
                string _pXMLStr = "";
                string _isLive = AcsUtils.GetWebConfigValue("isLive");
                string _testTelbExtNo = AcsUtils.GetWebConfigValue("TestTelbExtNo");
                using (TelebetDataContext _dc = new TelebetDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    var _cageLog = _dc.GetCustomerTelebetLog(null, pRt.pTelbCustId, "CAGE", pRt.pRollTranID, null, null, null).OrderByDescending(o => o.wCurDateTime).FirstOrDefault();
                    var _custLog = _dc.GetCustomerTelebetLog(null, null, null, null, _cageLog.wSessionID, "CUSTLOG", null).FirstOrDefault();

                    _lst = _dc.GetCustomerTelebetLog(null, null, null, null, _cageLog.wSessionID, null, null).ToList();
                    string[] _types = { "BUYCHIP", "BUYCHIPONCE" };
                    _lst = _lst.Where(w => w.wRequestStatus != 'F' && _types.Contains(w.wType)).ToList();
                    int _requestCount = _lst.Count();

                    int _retryCount = 0;
                    while (!_chkExtNo && _retryCount < 30) {
                        _retryCount += 1;
                        if (_requestCount == 1) {
                            // New request
                            if (_isLive == "Y" || _testTelbExtNo == "Y") {
                                _extNo = GetTelebetExtNo(pRt.pCompNo ?? 0, pRt.pCageCodeIn ?? "");
                            } else {
                                Random _r = new Random();
                                _extNo = _r.Next(5000, 6000);
                            }
                            _cageLog.wExtNo = _custLog.wExtNo = _extNo.ToString();

                        } else if (_requestCount > 1) {
                            // Add capital request
                            _cageLog.wExtNo = _lst.OrderBy(o => o.wCurDateTime).FirstOrDefault().wExtNo ?? "0";
                        }

                        //電投跟進中功能,自動把跟進中加勾
                        if (pRt.pUpdBy > 0) {
                            _cageLog.wUpdby = pRt.pUpdBy;
                            _cageLog.wReservedBy = pRt.pUpdBy;
                        }

                        _pXMLStr = Transform.ToXML<GetCustomerTelebetLogResult>(new List<GetCustomerTelebetLogResult>() { _cageLog, _custLog }).InnerXml;
                        pXML = XElement.Parse(_pXMLStr);
                        _dc.SetCustomerTelebetLog(pXML, 'U', pRt.pCompNo, "", ref _errCode, ref _errMessage);

                        if ((_isLive == "Y" || _testTelbExtNo == "Y") && _requestCount == 1) {
                            List<GetCustomerTelebetLogUsingExtNoResult> _logUsingExtNoList = _dc.GetCustomerTelebetLogUsingExtNo(pRt.pCompNo).Where(w => w.wExtNo == _extNo.ToString()).ToList();

                            if (_logUsingExtNoList.Count == 1) {
                                _chkExtNo = CallTelebetExtNo(_extNo, pRt.pTelSMS, _cageLog.RowID, _cageLog.wCompNo ?? 0, _cageLog.wCageCodeIn);
                            }
                        } else {
                            _chkExtNo = true;
                        }
                    }
                }

            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("ActionTelebetMovement_TelebetInfo", _ex);
                throw new Exception(_ex.Message);
            }

        }

        public void RejectReserveRolling(RejectReserveRollingRt pRt, ref long? pRtnCode, ref string pMsg) {
            string _Code = String.Empty;
            string _msg = String.Empty;
            try {
                using (TelebetDataContext _dc = new TelebetDataContext(connectionString)) {
                    _dc.WriteCustTelebetLog(pRt.pRowID, pRt.pDate, pRt.pShift, pRt.pCurDateTime,
                                            pRt.pAgentCodeIn, pRt.pCustomerID, pRt.pSessionID, pRt.pRollTranID,
                                            pRt.pType, pRt.pRequestStatus, pRt.pRollingStatus, pRt.pResponse,
                                            pRt.pRolling, pRt.pExtNo, pRt.pCompNo, pRt.pCageCodeIn, pRt.pOperateType,
                                            pRt.pCallBackStatus, pRt.pCreditType, pRt.pCustomerRid, pRt.pTelSMS,
                                            pRt.pCurrCode, pRt.pUpdBy, pRt.pInProgress, pRt.pActivationDt, pRt.pReservationRid,
                                            pRt.pTelbCreditAvaliable, pRt.pTelbCreditType, pRt.pTelbCashType, pRt.pTelbNotifyAgent,
                                            pRt.pTelbBPlayRatio, pRt.pRemark, pRt.pIsAddCapital,
                                            ref pRtnCode, ref pMsg);
                    //Call SCM
                    CallReserveRolling(new CallReserveRollingRt {
                        pTelbCustId = pRt.pCustomerID,
                        pRolling = pRt.pRolling ?? 0,
                        pCurrCode = pRt.pCurrCode,
                        pActivationDt = pRt.pActivationDt,
                        pRequestID = pRt.pRowID,
                        pCompNo = pRt.pCompNo ?? 0,
                        pCageCodeIn = pRt.pCageCodeIn ?? "",
                        pTel = pRt.pTelSMS
                    },
                    ref _Code, ref _msg);

                }
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("WriteCustTelebetLog", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public void WriteCustTelebetLog(WriteCustTelebetLogRt pRt, ref long? pRtnCode, ref string pMsg) {
            try {
                using (TelebetDataContext _dc = new TelebetDataContext(connectionString)) {
                    _dc.WriteCustTelebetLog(pRt.pRowID, pRt.pDate, pRt.pShift, pRt.pCurDateTime,
                                            pRt.pAgentCodeIn, pRt.pCustomerID, pRt.pSessionID, pRt.pRollTranID,
                                            pRt.pType, pRt.pRequestStatus, pRt.pRollingStatus, pRt.pResponse,
                                            pRt.pRolling, pRt.pExtNo, pRt.pCompNo, pRt.pCageCodeIn, pRt.pOperateType,
                                            pRt.pCallBackStatus, pRt.pCreditType, pRt.pCustomerRid, pRt.pTelSMS,
                                            pRt.pCurrCode, pRt.pUpdBy, pRt.pInProgress, pRt.pActivationDt, pRt.pReservationRid,
                                            pRt.pTelbCreditAvaliable, pRt.pTelbCreditType, pRt.pTelbCashType, pRt.pTelbNotifyAgent,
                                            pRt.pTelbBPlayRatio, pRt.pRemark, pRt.pIsAddCapital,
                                            ref pRtnCode, ref pMsg);
                }
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("WriteCustTelebetLog", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public int GetTelebetExtNo(int pCompNo, string pCageCodeIn) {
            int _rnd = 0;
            try {
                List<GetTelebetCompSet_TelebetResult> _telebetCompSetList = new List<GetTelebetCompSet_TelebetResult>();
                //List<GetSysTableResult> _extNoLst = new List<GetSysTableResult>();
                int _min = 0;
                int _max = 0;
                string _minMaxStr = "";
                using (TelebetDataContext _dc = new TelebetDataContext(connectionString)) {
                    _telebetCompSetList = _dc.GetTelebetCompSet_Telebet(pCompNo, pCageCodeIn, "").ToList();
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

        public bool CallTelebetExtNo(int pExtNo, string pTelSMS, long pRequestRid, int pCompNo, string pCageCodeIn) {
            /*
                CallTelebetExtNo(1234, "+85312345678");
                CallTelebetExtNo(1234, "+8612345678");
                CallTelebetExtNo(1234, "+852-12345678");
            */

            using (TelebetDataContext _dc = new TelebetDataContext(connectionString)) {
                bool _rtn = false;
                string _allowNewTelbPhoneMapping = "N";
                string _syncURL = "";

                XElement _dataXML = new XElement("X", "X");
                Dictionary<string, string> _dict = new Dictionary<string, string>();
                _allowNewTelbPhoneMapping = _dc.GetSysTable_Telebet("ALLOW_NEW_TELB_EXTNO", pCompNo).Select(s => s.wValue).FirstOrDefault() ?? "";

                if (_allowNewTelbPhoneMapping == "Y") {
                    //_syncURL = _dc.GetSysTable_Telebet("New_Telebet_ExtNo_URL", pCompNo).Select(s => s.wValue).FirstOrDefault() ?? "";
                    _syncURL = _dc.GetTelebetCompSet_Telebet(pCompNo, pCageCodeIn, "").Select(s => s.wExtNoMappingURL).FirstOrDefault() ?? "";
                } else {
                    _syncURL = StaticSysInfo.mSysTable.Where(q => q.wType == "SYS" && q.wItemCode == "Telebet_ExtNo_URL").First().wValue ?? string.Empty;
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

                int? __errorCode = 0;
                string __errMsg = "";
                _dc.WriteApiLog(99, "TelebetExtNo", _syncURL, Utils.CreateFormattedPostRequest(_dict), "O", "RollsMary", _res, 0, pRequestRid, "C", DateTime.UtcNow.AddHours(8), "", ref __errorCode, ref __errMsg);

                //WriteApiLog(99, "TelebetExtNo", _syncURL, Utils.CreateFormattedPostRequest(_dict), "O", "Suncity", _res, pRequestRid, "C");


                return _rtn;
            }
        }

        public List<GetCustomerTelebetLog_TelebetResult> GetCustomerTelebetLog_Telebet(GetCustomerTelebetLog_TelebetRt pRt, ref string pMsg) {
            List<GetCustomerTelebetLog_TelebetResult> _rtnList = null;
            try {
                using (TelebetDataContext _dc = new TelebetDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetCustomerTelebetLog_Telebet(pRt.pCompNo, pRt.pLineGrp).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCustomerTelebetReservation_TelebetResult> GetCustomerTelebetReservation_Telebet(GetCustomerTelebetReservation_TelebetRt pRt, ref string pMsg) {
            List<GetCustomerTelebetReservation_TelebetResult> _rtnList = null;
            try {
                using (TelebetDataContext _dc = new TelebetDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetCustomerTelebetReservation_Telebet(pRt.pCompNo, pRt.pOperateType, pRt.pLineGrp, pRt.pShowAll).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCustomerTelebetTran_TelebetResult> GetCustomerTelebetTran_Telebet(GetCustomerTelebetTran_TelebetRt pRt, ref string pMsg) {
            List<GetCustomerTelebetTran_TelebetResult> _rtnList = null;
            try {
                using (TelebetDataContext _dc = new TelebetDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetCustomerTelebetTran_Telebet(pRt.pCompNo, pRt.pOperateType, pRt.pLineGrp).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCustomerTelebetBuyChipLogResult> GetCustomerTelebetBuyChipLog(RollsMary.Data.RequestModels.GetByRowIdRt pRt, ref string pMsg) {
            List<GetCustomerTelebetBuyChipLogResult> _rtn = null;
            try {
                using (TelebetDataContext _dc = new TelebetDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetCustomerTelebetBuyChipLog(pRt.RowID).ToList();

                    pMsg = "OK";
                    return _rtn;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public int GetChkDuplicateCustomer(GetChkDuplicateCustomerRt pRt, ref string pMsg) {
            int _rtn = 0;
            try {
                using (TelebetDataContext _dc = new TelebetDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetChkDuplicateCustomer(pRt.pAgentCodeIn, pRt.pCustCName, pRt.pStatus, pRt.pTelbCustomerID).FirstOrDefault().RecordCount ?? 0;
                }
                pMsg = "OK";
                return _rtn;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public int GetCheckAllCustomer(GetCheckAllCustomerRt pRt, ref string pMsg) {
            int _rtn = 0;
            try {
                using (TelebetDataContext _dc = new TelebetDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetCheckAllCustomer(pRt.pAgentCodeIn, pRt.pCustCName).FirstOrDefault().RecordCount ?? 0;
                }
                pMsg = "OK";
                return _rtn;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetUsrSMSGroupSet_TelbResult> GetUsrSMSGroupSet_Telb(GetUsrSMS_TelbRt pRt, ref string pMsg) {
            List<GetUsrSMSGroupSet_TelbResult> _rtnList = null;
            try {
                using (TelebetDataContext _dc = new TelebetDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetUsrSMSGroupSet_Telb(pRt.pAgentCodeIn, pRt.pCustomerRid).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetUsrSMSTel_ByUser_TelbResult> GetUsrSMSTel_ByUser_Telb(GetUsrSMS_TelbRt pRt, ref string pMsg) {
            List<GetUsrSMSTel_ByUser_TelbResult> _rtnList = null;
            try {
                using (TelebetDataContext _dc = new TelebetDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetUsrSMSTel_ByUser_Telb(pRt.pAgentCodeIn, pRt.pCustomerRid).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public decimal GetTelbCustCredit(GetTelbCustCreditRt pRt, ref string pMsg) {
            decimal _rtn = 0;
            try {
                using (TelebetDataContext _dc = new TelebetDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetTelbCustCredit(pRt.pTelbCustId).FirstOrDefault().wTelbAvailCredit ?? 0;
                }
                pMsg = "OK";
                return _rtn;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public long SetCustomer(SetCustomerRt pRt, ref int? pErrCode, ref string pMsg) {
            long? _rtnRowId = -1;
            try {
                using (TelebetDataContext _dc = new TelebetDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    //wTelbCustomer 電投客人
                    foreach (var row in pRt.pCustomerData) {
                        //2018-05-24 R#48313  電投客人記錄 - wTelbPw, wTelbShadowLoginPw 搬回wcf 產生, 現時發現重覆產生了
                        if (row.wIsSetPassword == "Y" || row.wIsSetShadowPw == "Y") {
                            Random _rnd1 = new Random(Environment.TickCount + System.Diagnostics.Process.GetCurrentProcess().Id);
                            SymCryptography _symCrpt = new SymCryptography(SymCryptography.ServiceProviderEnum.AES);
                            _symCrpt.Salt = Lang.wSalt;
                            if (row.wIsSetPassword == "Y") {
                                bool _cont = true;
                                //byte[] _rndByte = new byte[4];
                                int _rndInt;
                                int _genCount = 0;
                                string _actionCode = "";
                                string _encrptActionCode = "";
                                //_rndByte[0] = Convert.ToByte(_rnd1.Next(97, 122));
                                //_rndByte[1] = Convert.ToByte(_rnd1.Next(97, 122));
                                //_rndByte[2] = Convert.ToByte(_rnd1.Next(97, 122));
                                //_rndByte[3] = Convert.ToByte(_rnd1.Next(97, 122));
                                _rndInt = _rnd1.Next(100000, 999999);
                                // Convert the new byte[] into a char[] and then into a string.
                                //Encoding utf8 = Encoding.UTF8;
                                //char[] utf8Chars = new char[utf8.GetCharCount(_rndByte, 0, _rndByte.Length)];
                                //utf8.GetChars(_rndByte, 0, _rndByte.Length, utf8Chars, 0);
                                // Action Code
                                //_actionCode = String.Format("{0}{1}{2}{3}{4}", utf8Chars[0].ToString(), utf8Chars[1].ToString(), utf8Chars[2].ToString(), utf8Chars[3].ToString(), _rndInt.ToString());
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
                        }

                        GetSysTable_ByItemCodeResult _sendSmsResult = _dc.GetSysTable_ByItemCode("IS_ENABLE_SMS_AGENT_WEBPW").FirstOrDefault();
                        string _sendSMSRight = _sendSmsResult != null ? _sendSmsResult.wValue : "";
                        if (_sendSMSRight == "Y") {
                            GetAgent_ByKeyResult _mAgent = _dc.GetAgent_ByKey(row.wAgentCodeIn).FirstOrDefault();
                            if (_mAgent != null && string.IsNullOrEmpty(_mAgent.wWebPassword)) {
                                // Generate agent web password.
                                byte[] _rndByte = new byte[2];
                                int _rndInt;
                                string _wWebPassword = "";
                                Random _rnd1 = new Random(Environment.TickCount);
                                _rndByte[0] = Convert.ToByte(_rnd1.Next(97, 122));
                                _rndByte[1] = Convert.ToByte(_rnd1.Next(97, 122));
                                _rndInt = _rnd1.Next(1000, 9999);
                                // Convert the new byte[] into a char[] and then into a string.
                                Encoding utf8 = Encoding.UTF8;
                                char[] utf8Chars = new char[utf8.GetCharCount(_rndByte, 0, _rndByte.Length)];
                                utf8.GetChars(_rndByte, 0, _rndByte.Length, utf8Chars, 0);
                                // Action Code
                                _wWebPassword = String.Format("{0}{1}{2}", utf8Chars[0].ToString(), utf8Chars[1].ToString(), _rndInt.ToString());
                                // Encrypt
                                SymCryptography _symCrpt = new SymCryptography(SymCryptography.ServiceProviderEnum.AES);
                                _symCrpt.Salt = Lang.wSaltAgentWebPassword;
                                //row.wWebPassword = _symCrpt.Encrypt(_wWebPassword);

                                //Update mAgent 改為在db Update
                                //UpdateMAgent(_mAgent);

                                //Send SMS to Agent. 未實現
                                // SendAgentWebPasswordSMS(_mAgent.wAgentCodeIn);
                            }
                        }
                    }
                    string _pXMLStr = Transform.ToXML<GetCustomer_ByRowID_TelebetResult>(pRt.pCustomerData).InnerXml;
                    string _pXMLStr_UsrSMSGroupSet_Telb = Transform.ToXML<GetUsrSMSGroupSet_TelbResult>(pRt.pUsrSMSGroupSetData, "DataSet", "UsrSMSGroupSetRecord").InnerXml;
                    string _pXMLStr_UsrSMSTel_ByUser = Transform.ToXML<GetUsrSMSTel_ByUser_TelbResult>(pRt.pUsrSMSTel_ByUserData, "DataSet", "UsrSMSTelRecord").InnerXml;

                    pXML = XElement.Parse(_pXMLStr);
                    pXML.Add(XElement.Parse(_pXMLStr_UsrSMSGroupSet_Telb));
                    pXML.Add(XElement.Parse(_pXMLStr_UsrSMSTel_ByUser));

                    _dc.SetCustomer(pXML, pRt.bActionType, pRt.bMainCompNo, pRt.bNonceToken, 'Y', ref _rtnRowId, ref pErrCode, ref pMsg);
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";

                    if (!string.IsNullOrEmpty(RedisConnectionString)) {
                        try {
                            //Redis, update value
                            using (ConnectionMultiplexer _redis = ConnectionMultiplexer.Connect(RedisConnectionString)) {
                                IDatabase _redisDB = _redis.GetDatabase();

                                string _redisKey = string.Empty;
                                //TeleBetCustomerLogin _redisValue = new TeleBetCustomerLogin();
                                foreach (var _row in pRt.pCustomerData) {
                                    if (_row.wIsSetPassword.Equals("Y") && _row.wIsTelbet.Equals('Y') && _row.wStatus.Equals('A')) {
                                        _redisKey = string.Format("TB_LOGIN_{0}", _row.wTelbCustomerID);
                                        _redisDB.StringSet(_redisKey, _row.wTelbPw);
                                        _redisKey = string.Format("TB_LOGIN_{0}", _row.wTelbCustomerNumID);
                                        _redisDB.StringSet(_redisKey, _row.wTelbPw);
                                        _redisKey = string.Format("TB_SHADOW_LOGIN_{0}", _row.wTelbShadowLoginID);
                                        _redisDB.StringSet(_redisKey, _row.wTelbShadowLoginPw);
                                    }
                                }

                                _redis.Dispose();
                            }

                        } catch (Exception _ex) {
                            AcsUtils.WriteEvtLog("REDIS", _ex);
                        }
                    }
                }
                return _rtnRowId ?? -1;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCustomerChipTranByCustRidResult> GetCustomerChipTranByCustRid(GetCustomerChipTranByCustRidRt pRt, ref string pMsg) {
            List<GetCustomerChipTranByCustRidResult> _rtnList = new List<GetCustomerChipTranByCustRidResult>();
            try {
                using (TelebetDataContext _dc = new TelebetDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetCustomerChipTranByCustRid(pRt.pCustomerRid).ToList();
                }
                pMsg = "OK";
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetCustomerChipTranByCustRid", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetCustomerChipTranByTypeResult> GetCustomerChipTranByType(GetCustomerChipTranByTypeRt pRt, ref string pMsg) {
            List<GetCustomerChipTranByTypeResult> _rtnList = null;
            try {
                using (TelebetDataContext _dc = new TelebetDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetCustomerChipTranByType(pRt.pTranType, pRt.pType, pRt.pLineGrp, pRt.pCName, pRt.pCompNo, pRt.pCageCodeIn, pRt.pCustomerRowID, pRt.pCompLocation, pRt.pCompLocationGrp,
                        pRt.pCurrCode, pRt.pFromCreateDate, pRt.pToCreateDate, pRt.pDepositor, pRt.pTelbSMS, pRt.bSort, pRt.bPageNum, pRt.bPageSize).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public GetCustomerChipTranByRowID_TelebetResult GetCustomerChipTranByRowID_Telebet(RollsMary.Data.RequestModels.GetByRowIdRt pRt, ref string pMsg) {
            GetCustomerChipTranByRowID_TelebetResult _rtn = null;
            try {
                using (TelebetDataContext _dc = new TelebetDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetCustomerChipTranByRowID_Telebet(pRt.RowID).FirstOrDefault();
                }
                pMsg = "OK";
                return _rtn;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public int GetCustomerChipTranReturn(GetCustomerChipTranReturnRt pRt, ref string pMsg) {
            int _rtnRecordCount = 0;
            try {
                using (TelebetDataContext _dc = new TelebetDataContext(connectionString_rpt)) {
                    _rtnRecordCount = _dc.GetCustomerChipTranReturn(pRt.pRefNo).FirstOrDefault().RecordCount ?? 0;
                }
                pMsg = "OK";
                return _rtnRecordCount;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public void UpdateTelbStatus(UpdateTelbStatusRt pRt, ref string pCode, ref string pMsg) {
            // Only Reject call
            try {
                string _apiName = pRt.pRolling >= 0 ? "FundInReject" : "FundOutReject";
                bool _ApiCallSuccess = false;
                long _sessionID = -1;
                char _callBackStatus = 'F';
                long? _pRtnRequestRid = 0;
                long? _pRtnSessionID = 0;
                int _extNo = 0;
                bool _chkExtNo = false;

                string _isLive = AcsUtils.GetWebConfigValue("isLive");
                string _testTelbExtNo = AcsUtils.GetWebConfigValue("TestTelbExtNo");

                using (TelebetDataContext _dc = new TelebetDataContext(connectionString)) {
                    if (pRt.pLogType == "ADDCAPITAL") {
                        pRt.pLogType = "BUYCHIP";
                    }
                    _dc.ActionTelebetMovement('U', pRt.pLogType, pRt.pOperateType, pRt.pTelbCustId, pRt.pSessionID,
                        pRt.pRollTranID, pRt.pRolling, null, null, null, null, null, pRt.pCurrCode, pRt.pRtnStatus,
                        pRt.pTelebetRid.ToString(), pRt.pUpdBy, pRt.pReservationRid, pRt.pIsVoiceCall, ref pCode, ref pMsg, ref _pRtnRequestRid, ref _pRtnSessionID);//2018-02-22 R#44396,OP#15894 一次性買碼時間加入讓客人選擇 [語音]/[非語音]投注,默认为Y

                    if (pRt.pRtnStatus == 'F') {
                        if ((_isLive == "Y" || _testTelbExtNo == "Y") && (pRt.pRollTranID ?? -1) == -1) {
                            // 第一次要求出碼 被REJECT, CLEAR ExtNo
                            Int32.TryParse(pRt.pExtNo, out _extNo);
                            _chkExtNo = CallTelebetExtNo(_extNo, "00000000", pRt.pTelebetRid, pRt.pCompNo, pRt.pCageCodeIn);
                        }

                        pRt.pRollTranID = -1;
                    }

                    //Call SCM
                    if (pRt.pLogType == "BUYCHIP") {
                        _ApiCallSuccess = CallTelebet(_apiName, pRt.pSessionID ?? -1, pRt.pRollTranID ?? -1, pRt.pRolling, pRt.pTelSMS, pRt.pCreditType, pRt.pTelebetRid, pRt.pCurrCode, pRt.pTelbCustId, pRt.pExtNo);
                        _sessionID = pRt.pSessionID ?? -1;
                        _callBackStatus = (_ApiCallSuccess == true) ? 'S' : 'F';
                    } else if (pRt.pLogType == "BUYCHIPONCE") {
                        CallPreFundInReject(new CallPreFundInRejectRt {
                            pTelbCustId = pRt.pTelbCustId,
                            pCompNo = pRt.pCompNo,
                            pCageCodeIn = pRt.pCageCodeIn,
                            pRequestID = pRt.pTelebetRid,
                            pRolling = pRt.pRolling ?? 0,
                            pCurrCode = pRt.pCurrCode,
                            pExtNo = pRt.pExtNo,
                            pTel = pRt.pTelSMS,
                            pSessionID = pRt.pSessionID ?? -1

                        }, ref pCode, ref pMsg);
                    }

                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _dc.UpdateTelbStatus(pRt.pLogType, pRt.pTelebetRid, pRt.pOperateType, pRt.pTelbCustId, pRt.pSessionID, pRt.pRollTranID,
                        pRt.pRolling, pRt.pRtnStatus, pRt.pRtnResponse, pRt.pUpdBy, pRt.pCurrCode, _callBackStatus, null, ref pCode, ref pMsg);
                }

            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("UpdateTelbStatus", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public bool LockCustomerTelebetRequest(LockCustomerTelebetRequestRt pRt, ref string pCode, ref string pMsg) {
            bool _rtn = false;
            int? _errCode = 0;
            string _errMessage = "";
            XElement pXML = null;
            string _pXMLStr = "";

            try {
                using (TelebetDataContext _dc = new TelebetDataContext(connectionString)) {
                    var _cageLog = _dc.GetCustomerTelebetLog(pRt.pTelebetRid, null, null, null, null, null, null).OrderByDescending(o => o.wCurDateTime).FirstOrDefault();
                    if (_cageLog != null) {
                        if ((_cageLog.wInProgress ?? 'N') == 'N') {
                            _cageLog.wInProgress = 'Y';
                            _rtn = true;
                        } else if (((_cageLog.wInProgress ?? 'N') == 'Y' && _cageLog.wUpdby == pRt.pUpdBy) || _cageLog.wUpdDt <= DateTime.UtcNow.AddHours(8).AddHours(-0.25)) {
                            _rtn = true;
                        }

                        if (_rtn) {
                            _cageLog.wUpdby = pRt.pUpdBy;
                            _cageLog.wUpdDt = DateTime.UtcNow.AddHours(8);
                            if (pRt.pReservedBy > 0) {
                                _cageLog.wReservedBy = pRt.pReservedBy;
                            }

                            _pXMLStr = Transform.ToXML<GetCustomerTelebetLogResult>(new List<GetCustomerTelebetLogResult>() { _cageLog }).InnerXml;
                            pXML = XElement.Parse(_pXMLStr);
                            _dc.SetCustomerTelebetLog(pXML, 'U', pRt.pCompNo, "", ref _errCode, ref _errMessage);
                        }
                    }
                }

            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetCustomerTelebetLog", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public void CallFundInReadyFastStart(CallFundInReadyFastStartRt pRt, ref string pCode, ref string pMsg) {
            bool _ApiSuccess = false;
            int? _errCode = 0;
            string _errMessage = "";
            XElement pXML = null;
            string _pXMLStr = "";

            try {
                using (TelebetDataContext _dc = new TelebetDataContext(connectionString)) {
                    var _cageLog = _dc.GetCustomerTelebetLog(pRt.pRequestID, null, null, null, null, null, null).OrderByDescending(o => o.wCurDateTime).FirstOrDefault();
                    if (_cageLog != null) {
                        _ApiSuccess = CallTelebet("FundInReadyFastStart", _cageLog.wSessionID ?? -1, _cageLog.wRollTranID ?? -1, pRt.pRolling, _cageLog.wTelSMS, _cageLog.wCreditType, pRt.pRequestID, pRt.pCurrCode, pRt.pTelbCustId, _cageLog.wExtNo);

                        _cageLog.wCallBackStatus = (_ApiSuccess == true) ? 'S' : 'F';
                        _cageLog.wReservedBy = pRt.pUpdBy;
                        pCode = (_ApiSuccess == true) ? "0001" : "999";
                        _pXMLStr = Transform.ToXML<GetCustomerTelebetLogResult>(new List<GetCustomerTelebetLogResult>() { _cageLog }).InnerXml;
                        pXML = XElement.Parse(_pXMLStr);
                        _dc.SetCustomerTelebetLog(pXML, 'U', _cageLog.wCompNo, "", ref _errCode, ref _errMessage);
                    }
                }

            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("UpdateTelbStatus", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public void CallPreFundInRequest(CallPreFundInRequestRt pRt, ref string pCode, ref string pMsg) {
            XElement _dataXML = new XElement("X", "X");
            List<GetTelebCustListResult> _result = new List<GetTelebCustListResult>();
            List<GetTelebetCompSet_TelebetResult> _telebetCompSetList = new List<GetTelebetCompSet_TelebetResult>();
            Dictionary<string, string> _dict = new Dictionary<string, string>();
            string _errMsg = string.Empty;
            string _res = string.Empty;
            string _syncURL = string.Empty;
            string _zoneCd = string.Empty;

            using (TelebetDataContext _dc = new TelebetDataContext(connectionString)) {
                _syncURL = _dc.GetSysTable().Where(w => w.wItemCode == "Telebet_API_URL").Select(s => s.wValue).FirstOrDefault();
                _result = _dc.GetTelebCustList("", pRt.pTelbCustId, "", 'A', DateTime.MinValue, DateTime.MaxValue, 1, 1).ToList();

                string[] _telList = SplitTelToDialCodeAndNumber(pRt.pTel);

                _telebetCompSetList = _dc.GetTelebetCompSet_Telebet(pRt.pCompNo, pRt.pCageCodeIn, "").ToList();
                if (_telebetCompSetList.Any()) {
                    _zoneCd = _telebetCompSetList.Select(s => s.wZoneCD).FirstOrDefault() ?? "";
                }
                //var _extNoLst = _dc.GetSysTable().Where(q => q.wItemCode.StartsWith("Telebet_ExtNoByCompNo"));
                //string _minMaxStr = _extNoLst.Where(q => q.wValue.Substring(0, 2) == pRt.pCompNo.ToString()).FirstOrDefault().wValue;
                //string[] split = _minMaxStr.Split(new Char[] { ',' });
                //_zoneCd = split[1];

                _syncURL += "/api/Rollex/PreFundInRequest";

                long _rtn = -1;

                try {
                    if (_result.FirstOrDefault() != null) {

                        _dict.Add("userId", _result.FirstOrDefault().wTelbCustomerID.ToString());
                        _dict.Add("userDesc", _result.FirstOrDefault().wCustCName.ToString());
                        _dict.Add("zoneCd", _zoneCd.ToString());
                        _dict.Add("CompCd", pRt.pCompNo.ToString());
                        _dict.Add("rollexTranId", "-1");
                        _dict.Add("rollexSessionId", "-1");
                        _dict.Add("rollexFundIORowId", pRt.pRequestID.ToString());
                        _dict.Add("rollingCreditAmt", pRt.pRolling.ToString());
                        _dict.Add("rollexDefaultCredit", "0");
                        _dict.Add("rollexAvailCredit", _result.FirstOrDefault().wTotAmount.ToString());
                        _dict.Add("cashType", "N");
                        _dict.Add("currCode", pRt.pCurrCode);
                        _dict.Add("extNo", pRt.pExtNo);
                        _dict.Add("countryDialingCode", (_telList == null) ? "" : "+" + _telList[0]);
                        _dict.Add("telNo", (_telList == null) ? "" : _telList[1]);
                        _dict.Add("reserveRollingRowId", (pRt.pReservationRid ?? -1).ToString());
                        _dict.Add("isVoiceCall", _result.FirstOrDefault().wIsVoiceCall.ToString());

                        _res = Utils.PostDataToRESTSimple2(_syncURL, Utils.CreateFormattedPostRequest(_dict));
                    }
                } catch (Exception ex) {
                    pMsg = ex.Message;
                    AcsUtils.WriteEvtLog("CallPreFundInRequest", ex);
                }
                if (!_res.StartsWith("[Err]")) {
                    ApiResponseObj _resObj = JsonConvert.DeserializeObject<ApiResponseObj>(_res);
                    if (_resObj != null) {
                        _rtn = _resObj.sessionId;
                        if (_rtn != -1) {
                            _dc.UpdateTelbStatus("BUYCHIPONCE", pRt.pRequestID, "CAGE", pRt.pTelbCustId, _rtn, -1,
                                pRt.pRolling, 'S', "", pRt.pUpdBy, pRt.pCurrCode, 'O', null, ref pCode, ref pMsg);
                        }
                    }
                }

                int? __errorCode = 0;
                string __errMsg = "";
                _dc.WriteApiLog(99, "PreFundInRequest", _syncURL, Utils.CreateFormattedPostRequest(_dict), "O", "RollsMary", _res, 0, pRt.pRequestID, "C", DateTime.UtcNow.AddHours(8), "", ref __errorCode, ref __errMsg);

            }
        }

        public void CallPreFundInReject(CallPreFundInRejectRt pRt, ref string pCode, ref string pMsg) {
            XElement _dataXML = new XElement("X", "X");
            List<GetTelebCustListResult> _result = new List<GetTelebCustListResult>();
            List<GetTelebetCompSet_TelebetResult> _telebetCompSetList = new List<GetTelebetCompSet_TelebetResult>();
            Dictionary<string, string> _dict = new Dictionary<string, string>();
            string _errMsg = string.Empty;
            string _res = string.Empty;
            string _syncURL = string.Empty;
            string _zoneCd = string.Empty;

            using (TelebetDataContext _dc = new TelebetDataContext(connectionString)) {
                var _cageLog = _dc.GetCustomerTelebetLog(pRt.pRequestID, null, null, null, null, null, null).OrderByDescending(o => o.wCurDateTime).FirstOrDefault();

                _syncURL = _dc.GetSysTable().Where(w => w.wItemCode == "Telebet_API_URL").Select(s => s.wValue).FirstOrDefault();
                _result = _dc.GetTelebCustList("", pRt.pTelbCustId, "", 'A', DateTime.MinValue, DateTime.MaxValue, 1, 1).ToList();

                string[] _telList = SplitTelToDialCodeAndNumber(pRt.pTel);

                _telebetCompSetList = _dc.GetTelebetCompSet_Telebet(pRt.pCompNo, pRt.pCageCodeIn, "").ToList();
                if (_telebetCompSetList.Any()) {
                    _zoneCd = _telebetCompSetList.Select(s => s.wZoneCD).FirstOrDefault() ?? "";
                }

                //var _extNoLst = _dc.GetSysTable().Where(q => q.wItemCode.StartsWith("Telebet_ExtNoByCompNo"));
                //string _minMaxStr = _extNoLst.Where(q => q.wValue.Substring(0, 2) == pRt.pCompNo.ToString()).FirstOrDefault().wValue;
                //string[] split = _minMaxStr.Split(new Char[] { ',' });
                //_zoneCd = split[1];

                _syncURL += "/api/Rollex/PreFundInReject";

                long _rtn = -1;

                try {
                    if (_result.FirstOrDefault() != null) {

                        _dict.Add("userId", _result.FirstOrDefault().wTelbCustomerID.ToString());
                        _dict.Add("userDesc", _result.FirstOrDefault().wCustCName.ToString());
                        _dict.Add("zoneCd", _zoneCd.ToString());
                        _dict.Add("CompCd", pRt.pCompNo.ToString());
                        _dict.Add("rollexTranId", "-1");
                        _dict.Add("rollexSessionId", _cageLog.wSessionID.ToString());
                        _dict.Add("rollexFundIORowId", pRt.pRequestID.ToString());
                        _dict.Add("rollingCreditAmt", pRt.pRolling.ToString());
                        _dict.Add("rollexDefaultCredit", "0");
                        _dict.Add("rollexAvailCredit", _result.FirstOrDefault().wTotAmount.ToString());
                        _dict.Add("cashType", "N");
                        _dict.Add("currCode", pRt.pCurrCode);
                        _dict.Add("extNo", pRt.pExtNo);
                        _dict.Add("countryDialingCode", (_telList == null) ? "" : "+" + _telList[0]);
                        _dict.Add("telNo", (_telList == null) ? "" : _telList[1]);

                        _res = Utils.PostDataToRESTSimple2(_syncURL, Utils.CreateFormattedPostRequest(_dict));
                    }
                } catch (Exception ex) {
                    pMsg = ex.Message;
                    AcsUtils.WriteEvtLog("CallPreFundInReject", ex);
                }
                if (!_res.StartsWith("[Err]")) {
                    ApiResponseObj _resObj = JsonConvert.DeserializeObject<ApiResponseObj>(_res);
                    if (_resObj != null) {
                        _rtn = _resObj.sessionId;
                    }
                }

                int? __errorCode = 0;
                string __errMsg = "";
                _dc.WriteApiLog(99, "PreFundInReject", _syncURL, Utils.CreateFormattedPostRequest(_dict), "O", "RollsMary", _res, 0, pRt.pRequestID, "C", DateTime.UtcNow.AddHours(8), "", ref __errorCode, ref __errMsg);

            }
        }

        public void CallPreFundInFastStart(CallPreFundInFastStartRt pRt, ref string pCode, ref string pMsg) {
            XElement _dataXML = new XElement("X", "X");
            List<GetTelebCustListResult> _result = new List<GetTelebCustListResult>();
            List<GetTelebetCompSet_TelebetResult> _telebetCompSetList = new List<GetTelebetCompSet_TelebetResult>();
            Dictionary<string, string> _dict = new Dictionary<string, string>();
            string _errMsg = string.Empty;
            string _res = string.Empty;
            string _syncURL = string.Empty;
            string _zoneCd = string.Empty;

            using (TelebetDataContext _dc = new TelebetDataContext(connectionString)) {
                var _cageLog = _dc.GetCustomerTelebetLog(pRt.pRequestID, null, null, null, null, null, null).OrderByDescending(o => o.wCurDateTime).FirstOrDefault();

                _syncURL = _dc.GetSysTable().Where(w => w.wItemCode == "Telebet_API_URL").Select(s => s.wValue).FirstOrDefault();
                _result = _dc.GetTelebCustList("", pRt.pTelbCustId, "", 'A', DateTime.MinValue, DateTime.MaxValue, 1, 1).ToList();

                string[] _telList = SplitTelToDialCodeAndNumber(pRt.pTel);

                _telebetCompSetList = _dc.GetTelebetCompSet_Telebet(pRt.pCompNo, pRt.pCageCodeIn, "").ToList();
                if (_telebetCompSetList.Any()) {
                    _zoneCd = _telebetCompSetList.Select(s => s.wZoneCD).FirstOrDefault() ?? "";
                }

                //var _extNoLst = _dc.GetSysTable().Where(q => q.wItemCode.StartsWith("Telebet_ExtNoByCompNo"));
                //string _minMaxStr = _extNoLst.Where(q => q.wValue.Substring(0, 2) == pRt.pCompNo.ToString()).FirstOrDefault().wValue;
                //string[] split = _minMaxStr.Split(new Char[] { ',' });
                //_zoneCd = split[1];

                _syncURL += "/api/Rollex/PreFundInFastStart";

                long _rtn = -1;

                try {
                    if (_result.FirstOrDefault() != null) {

                        _dict.Add("userId", _result.FirstOrDefault().wTelbCustomerID.ToString());
                        _dict.Add("userDesc", _result.FirstOrDefault().wCustCName.ToString());
                        _dict.Add("zoneCd", _zoneCd.ToString());
                        _dict.Add("CompCd", pRt.pCompNo.ToString());
                        _dict.Add("rollexTranId", "-1");
                        _dict.Add("rollexSessionId", _cageLog.wSessionID.ToString());
                        _dict.Add("rollexFundIORowId", pRt.pRequestID.ToString());
                        _dict.Add("rollingCreditAmt", pRt.pRolling.ToString());
                        _dict.Add("rollexDefaultCredit", "0");
                        _dict.Add("rollexAvailCredit", _result.FirstOrDefault().wTotAmount.ToString());
                        _dict.Add("cashType", "N");
                        _dict.Add("currCode", pRt.pCurrCode);
                        _dict.Add("extNo", pRt.pExtNo);
                        _dict.Add("countryDialingCode", (_telList == null) ? "" : "+" + _telList[0]);
                        _dict.Add("telNo", (_telList == null) ? "" : _telList[1]);

                        _res = Utils.PostDataToRESTSimple2(_syncURL, Utils.CreateFormattedPostRequest(_dict));
                    }
                } catch (Exception ex) {
                    AcsUtils.WriteEvtLog("CallPreFundInFastStart", ex);
                    //Add_ErrorLog(GetCompMainNo(), GetCompNo(), "TelebetPreFundIn", "pSessionId: " + pSessionId + ", " + "pRollTranId: " + pRollTranId + ", " +
                    //			 ex.InnerException.Message + ", StackTrace:" + (ex.StackTrace));
                }

                int? __errorCode = 0;
                string __errMsg = "";
                _dc.WriteApiLog(99, "PreFundInFastStart", _syncURL, Utils.CreateFormattedPostRequest(_dict), "O", "RollsMary", _res, 0, pRt.pRequestID, "C", DateTime.UtcNow.AddHours(8), "", ref __errorCode, ref __errMsg);

            }
        }

        public SCMv2APIRespModel CallPreFundInComplete(GetTelebetTranInfoResult pData, long pTelebetTranDtlRid, string pIsEasyBet, ref GetTelebetTranDtl_ByRowIDResult _telebetTranDtl) {
            SCMv2APIRespModel _rtn = new SCMv2APIRespModel();
            XElement _dataXML = new XElement("X", "X");
            Dictionary<string, string> _dict = new Dictionary<string, string>();
            List<GetTelebetCompSet_TelebetResult> _telebetCompSetList = new List<GetTelebetCompSet_TelebetResult>();
            _telebetTranDtl = new GetTelebetTranDtl_ByRowIDResult();
            string _res = string.Empty;
            string _syncURL = string.Empty;
            string _zoneCd = string.Empty;

            using (TelebetDataContext _dc = new TelebetDataContext(connectionString)) {
                _telebetTranDtl = _dc.GetTelebetTranDtl_ByRowID(pTelebetTranDtlRid).FirstOrDefault();
                _syncURL = _dc.GetSysTable().Where(w => w.wItemCode == "Telebet_API_URL").Select(s => s.wValue).FirstOrDefault();
                _telebetCompSetList = _dc.GetTelebetCompSet_Telebet(_telebetTranDtl.wCompNo, _telebetTranDtl.wCageCodeIn, "").ToList();
                if (_telebetCompSetList.Any()) {
                    _zoneCd = _telebetCompSetList.Select(s => s.wZoneCD).FirstOrDefault() ?? "";
                }

                _syncURL += "/api/V2/Rollex/PreFundInComplete";

                try {
                    _dict.Add("memberUserId", pData.wCustomerID);
                    _dict.Add("memberUserDesc", pData.wCustCName);
                    _dict.Add("zoneCd", _zoneCd);
                    _dict.Add("rollexFundIOLongRowId", pTelebetTranDtlRid.ToString());
                    if (pIsEasyBet == "N")
                        _dict.Add("rollingNRefCreditAmt", "0");
                    else {
                        _dict.Add("openBal_S", _telebetTranDtl.wAmount_S.ToString());
                        _dict.Add("openBal_MI", _telebetTranDtl.wAmount_MI.ToString());
                        _dict.Add("openBal_C", _telebetTranDtl.wAmount_C.ToString());
                        _dict.Add("openBal_I", _telebetTranDtl.wAmount_I.ToString());
                        _dict.Add("openBal_CI", _telebetTranDtl.wAmount_CI.ToString());
                        _dict.Add("telbBPlayRatio", _telebetTranDtl.wTelbBPlayRatio.ToString());
                        _dict.Add("bPlayRatio", _telebetTranDtl.wBPlayRatio.ToString());
                        _dict.Add("bPlayRatioHold", _telebetTranDtl.wBPlayRatioHold.ToString());
                    }

                    _dict.Add("memberSessionId", pData.wSessionID.ToString());
                    _dict.Add("rollingCreditAmt", _telebetTranDtl.wAmount.ToString());
                    _dict.Add("currCode", pData.wCurrCode);
                    _dict.Add("chipCd", pData.wChipCode);

                    _dict.Add("customerRid", pData.wCustomerRid.ToString());
                    _dict.Add("agentLoginId", pData.wAgentCode_Old);
                    _dict.Add("agentCodeIn", pData.wAgentCodeIn);
                    //_dict.Add("rollTypeCD", pData.wRollTypeCode);

                    _res = Utils.PostDataToREST_SCMV2(_syncURL, Utils.CreateFormattedPostRequest(_dict));
                    if (!_res.StartsWith("{\"errCd\"")) {
                        SCMv2APIRespModel _resObj = JsonConvert.DeserializeObject<SCMv2APIRespModel>(_res);
                        if (_resObj != null) {
                            _rtn = _resObj;
                        }
                    } else {
                        if (!_res.Contains("Bad Request.")) {
                            //AddRetrySCMRequestToApiLog("FUNDIN_V2", _syncURL, Utils.CreateFormattedPostRequest(_dict), pTelebetTranDtlRid);
                        }
                        _rtn.errCd = 999;
                    }
                } catch (Exception ex) {
                    AcsUtils.WriteEvtLog("PreFundInComplete", ex);
                }

                int? __errorCode = 0;
                string __errMsg = "";
                _dc.WriteApiLog(99, "PreFundInComplete", _syncURL, Utils.CreateFormattedPostRequest(_dict), "O", "RollsMary", _res, 0, pTelebetTranDtlRid, "C", DateTime.UtcNow.AddHours(8), "", ref __errorCode, ref __errMsg);
                //WriteApiLog(99, "PreFundIn", _syncURL, CreateFormattedPostRequest(_dict), "O", "Rollex", _res, pRowID, "C");

                return _rtn;
            }
        }

        public SCMv2APIRespModel CallPreFundOutComplete(long pSessionID, string pGuid, ref GetTelebetTranDtl_ByGuidResult _telebetTranDtl) {
            SCMv2APIRespModel _rtn = new SCMv2APIRespModel();
            Dictionary<string, string> _dict = new Dictionary<string, string>();
            List<GetTelebetCompSet_TelebetResult> _telebetCompSetList = new List<GetTelebetCompSet_TelebetResult>();
            List<GetTelebetTranDtl_ByGuidResult> _telebetTranDtlLst = new List<GetTelebetTranDtl_ByGuidResult>();
            _telebetTranDtl = new GetTelebetTranDtl_ByGuidResult();
            string _res = string.Empty;
            string _syncURL = string.Empty;
            string _zoneCd = string.Empty;

            using (TelebetDataContext _dc = new TelebetDataContext(connectionString)) {
                _telebetTranDtlLst = _dc.GetTelebetTranDtl_ByGuid(pGuid).ToList();
                if (_telebetTranDtlLst.Where(s => s.wType == "FUND_OUT").Count() > 0) {
                    _telebetTranDtl = _telebetTranDtlLst.Where(s => s.wType == "FUND_OUT").FirstOrDefault();
                }
                _syncURL = _dc.GetSysTable().Where(w => w.wItemCode == "Telebet_API_URL").Select(s => s.wValue).FirstOrDefault();

                _syncURL += "/api/V2/Rollex/RollexFundOutComplete";

                try {
                    _dict.Add("memberSessionId", pSessionID.ToString());
                    _dict.Add("fundIORowId", _telebetTranDtl.wRefRid.ToString());
                    //_dict.Add("rollTypeCD", pData.wRollTypeCode);

                    _res = Utils.PostDataToREST_SCMV2(_syncURL, Utils.CreateFormattedPostRequest(_dict));
                    if (_res.StartsWith("{\"errCd\"")) {
                        SCMv2APIRespModel _resObj = JsonConvert.DeserializeObject<SCMv2APIRespModel>(_res);
                        if (_resObj != null) {
                            _rtn = _resObj;
                        }
                    } else {
                        if (!_res.Contains("Bad Request.")) {
                            //AddRetrySCMRequestToApiLog("FUNDIN_V2", _syncURL, Utils.CreateFormattedPostRequest(_dict), pTelebetTranDtlRid);
                        }
                        _rtn.errCd = 999;
                    }
                } catch (Exception ex) {
                    AcsUtils.WriteEvtLog("PreFundOutComplete", ex);
                }

                int? __errorCode = 0;
                string __errMsg = "";
                _dc.WriteApiLog(99, "PreFundOutComplete", _syncURL, Utils.CreateFormattedPostRequest(_dict), "O", "RollsMary", _res, 0, _telebetTranDtl.wRefRid, "C", DateTime.UtcNow.AddHours(8), "", ref __errorCode, ref __errMsg);
                //WriteApiLog(99, "PreFundIn", _syncURL, CreateFormattedPostRequest(_dict), "O", "Rollex", _res, pRowID, "C");
                _telebetTranDtl = _telebetTranDtlLst.Where(s => s.wType == "FUND_OUT_PROCESS").FirstOrDefault();
                return _rtn;
            }
        }

        public SCMv2APIRespModel CallPreFundInUpdate(long pTelebetTranDtlRowID, decimal pAmount, ref GetTelebetTranDtl_ByRowIDResult _telebetTranDtl) {
            SCMv2APIRespModel _rtn = new SCMv2APIRespModel();
            Dictionary<string, string> _dict = new Dictionary<string, string>();
            _telebetTranDtl = new GetTelebetTranDtl_ByRowIDResult();
            string _res = string.Empty;
            string _syncURL = string.Empty;
            string _zoneCd = string.Empty;

            using (TelebetDataContext _dc = new TelebetDataContext(connectionString)) {
                _syncURL = _dc.GetSysTable().Where(w => w.wItemCode == "Telebet_API_URL").Select(s => s.wValue).FirstOrDefault();
                _telebetTranDtl = _dc.GetTelebetTranDtl_ByRowID(pTelebetTranDtlRowID).FirstOrDefault();
                if (_telebetTranDtl != null) {

                    _syncURL += "/api/V2/Rollex/PreFundInCompleteUpdate";

                    try {
                        _dict.Add("memberSessionId", _telebetTranDtl.wSessionID.ToString());
                        _dict.Add("rollexFundIOLongRowId", _telebetTranDtl.RowID.ToString());
                        _dict.Add("rollingCreditAmt", pAmount.ToString());
                        _dict.Add("openBal_S", _telebetTranDtl.wAmount_S.ToString());
                        _dict.Add("openBal_MI", _telebetTranDtl.wAmount_MI.ToString());
                        _dict.Add("openBal_C", _telebetTranDtl.wAmount_C.ToString());
                        _dict.Add("openBal_I", _telebetTranDtl.wAmount_I.ToString());
                        _dict.Add("openBal_CI", _telebetTranDtl.wAmount_CI.ToString());
                        _dict.Add("bPlayRefNo", _telebetTranDtl.wBPlayRefNo);
                        _dict.Add("telbBPlayRatio", _telebetTranDtl.wTelbBPlayRatio.ToString());
                        _dict.Add("bPlayRatio", _telebetTranDtl.wBPlayRatio.ToString());
                        _dict.Add("bPlayRatioHold", _telebetTranDtl.wBPlayRatioHold.ToString());
                        _dict.Add("fxRate", _telebetTranDtl.wFxRate.ToString());
                        _dict.Add("fxRateDiv", _telebetTranDtl.wFxRateDivide.ToString());

                        _res = Utils.PostDataToREST_SCMV2(_syncURL, Utils.CreateFormattedPostRequest(_dict));
                    } catch (Exception ex) {
                        AcsUtils.WriteEvtLog("PreFundInUpdate", ex);
                    }
                }
                if (!_res.StartsWith("{\"errCd\"")) {
                    SCMv2APIRespModel _resObj = JsonConvert.DeserializeObject<SCMv2APIRespModel>(_res);
                    if (_resObj != null) {
                        _rtn = _resObj;
                        _rtn.errCd = 0;
                    }
                } else {
                    if (!_res.Contains("Bad Request.")) {
                        //AddRetrySCMRequestToApiLog("FUNDIN_V2", _syncURL, Utils.CreateFormattedPostRequest(_dict), pTelebetTranDtlRid);
                    }
                    _rtn.errCd = 999;
                }

                int? __errorCode = 0;
                string __errMsg = "";
                _dc.WriteApiLog(99, "PreFundInUpdate", _syncURL, Utils.CreateFormattedPostRequest(_dict), "O", "RollsMary", _res, 0, pTelebetTranDtlRowID, "C", DateTime.UtcNow.AddHours(8), "", ref __errorCode, ref __errMsg);
                //WriteApiLog(99, "PreFundIn", _syncURL, CreateFormattedPostRequest(_dict), "O", "Rollex", _res, pRowID, "C");
                return _rtn;
            }
        }

        public void CallReserveRolling(CallReserveRollingRt pRt, ref string pCode, ref string pMsg) {
            XElement _dataXML = new XElement("X", "X");
            Dictionary<string, string> _dict = new Dictionary<string, string>();
            List<GetTelebetCompSet_TelebetResult> _telebetCompSetList = new List<GetTelebetCompSet_TelebetResult>();
            string _errMsg = string.Empty;
            string _res = string.Empty;
            string _syncURL = string.Empty;
            string _zoneCd = string.Empty;

            using (TelebetDataContext _dc = new TelebetDataContext(connectionString)) {
                _syncURL = _dc.GetSysTable().Where(w => w.wItemCode == "Telebet_API_URL").Select(s => s.wValue).FirstOrDefault();

                string[] _telList = SplitTelToDialCodeAndNumber(pRt.pTel);

                _telebetCompSetList = _dc.GetTelebetCompSet_Telebet(pRt.pCompNo, pRt.pCageCodeIn, "").ToList();
                if (_telebetCompSetList.Any()) {
                    _zoneCd = _telebetCompSetList.Select(s => s.wZoneCD).FirstOrDefault() ?? "";
                }

                //var _extNoLst = _dc.GetSysTable().Where(q => q.wItemCode.StartsWith("Telebet_ExtNoByCompNo"));
                //string _minMaxStr = _extNoLst.Where(q => q.wValue.Substring(0, 2) == pRt.pCompNo.ToString()).FirstOrDefault().wValue;
                //string[] split = _minMaxStr.Split(new Char[] { ',' });
                //_zoneCd = split[1];

                _syncURL += "/api/Rollex/ReserveRolling";

                long _rtn = -1;

                try {
                    _dict.Add("userId", pRt.pTelbCustId);
                    _dict.Add("rollingAmt", pRt.pRolling.ToString());
                    _dict.Add("rollingNRefAmt", "0");
                    _dict.Add("countryDialingCode", (_telList == null) ? "" : "+" + _telList[0]);
                    _dict.Add("telNo", (_telList == null) ? "" : _telList[1]);
                    _dict.Add("currCode", pRt.pCurrCode);
                    _dict.Add("zoneCd", _zoneCd.ToString());
                    _dict.Add("reserveRollingTime", (pRt.pActivationDt ?? DateTime.UtcNow.AddHours(8)).ToString(ConstantString.STR_DATETIME));
                    //_dict.Add("utcOffSet", "");
                    _dict.Add("actionCd", "C");
                    _dict.Add("reserveRollingRowId", pRt.pRequestID.ToString());

                    _res = Utils.PostDataToRESTSimple2(_syncURL, Utils.CreateFormattedPostRequest(_dict));
                } catch (Exception ex) {
                    //Add_ErrorLog(GetCompMainNo(), GetCompNo(), "TelebetPreFundIn", "pSessionId: " + pSessionId + ", " + "pRollTranId: " + pRollTranId + ", " +
                    //			 ex.InnerException.Message + ", StackTrace:" + (ex.StackTrace));
                }

                int? __errorCode = 0;
                string __errMsg = "";
                _dc.WriteApiLog(99, "CancelReserveRolling", _syncURL, Utils.CreateFormattedPostRequest(_dict), "O", "RollsMary", _res, 0, pRt.pRequestID, "C", DateTime.UtcNow.AddHours(8), "", ref __errorCode, ref __errMsg);

            }
        }

        public bool CallTelebet(string pApiName, long pSessionId, long pRollTranId, decimal? pRollingAmt, string pTelSms, string pCashType, long pRequestId, string pCurrCode, string pCustTelbId, string pExtNo) {
            XElement _dataXML = new XElement("X", "X");
            Dictionary<string, string> _dict = new Dictionary<string, string>();

            List<GetTelebCustListResult> _result = new List<GetTelebCustListResult>();
            decimal? _availCredit = 0;
            string _TelbSMS = "";
            string _cashType = (pCashType == "IOU") ? "N" : "R";
            string _syncURL = string.Empty;

            using (TelebetDataContext _dc = new TelebetDataContext(connectionString)) {
                _syncURL = _dc.GetSysTable().Where(w => w.wItemCode == "Telebet_API_URL").Select(s => s.wValue).FirstOrDefault();
                _result = _dc.GetTelebCustList("", pCustTelbId, "", ' ', DateTime.MinValue, DateTime.MaxValue, 1, 1).ToList();

                if (_result.Any()) {
                    _availCredit = _result.FirstOrDefault().wTotAmount;
                    _TelbSMS = _result.FirstOrDefault().wTelbSMS;
                }
                string _res = string.Empty;
                int _rtn = -1;
                _syncURL += string.Format("/api/Rollex/{0}", pApiName);

                _dict.Add("sessionId", pSessionId.ToString());
                _dict.Add("rollTranId", pRollTranId.ToString());
                _dict.Add("rollingAmt", pRollingAmt.ToString());
                _dict.Add("telSms", _TelbSMS);
                _dict.Add("cashType", _cashType);
                _dict.Add("currCode", pCurrCode);
                _dict.Add("rollexAvailCredit", (_availCredit ?? 0).ToString());
                _dict.Add("extNo", pExtNo);
                _dict.Add("rollexFundIORowId", pRequestId.ToString());
                _dict.Add("userId", pCustTelbId);

                try {
                    _res = Utils.PostDataToRESTSimple2(_syncURL, Utils.CreateFormattedPostRequest(_dict));
                } catch (Exception _ex) {
                    AcsUtils.WriteEvtLog("CallTelebet_TelebetInfo", _ex);
                    throw new Exception(_ex.Message);
                    //Add_ErrorLog(GetCompMainNo(), GetCompNo(), "Telebet" + pApiName, "pSessionId: " + pSessionId + ", " + "pRollTranId: " + pRollTranId + ", " +
                    //			 ex.InnerException.Message + ", StackTrace:" + (ex.StackTrace));
                }

                if (!_res.StartsWith("[Err]")) {
                    ApiResponseObj _resObj = JsonConvert.DeserializeObject<ApiResponseObj>(_res);
                    _rtn = _resObj.errCd;
                } else {
                    if (!_res.Contains("Bad Request.")) {
                        AddRetrySCMRequestToApiLog("BUYCHIP", _syncURL, Utils.CreateFormattedPostRequest(_dict), pRequestId);
                    }
                    if (_res.Contains("The operation has timed out") || _res.Contains("Unable to connect to the remote server")) {
                        _rtn = 999;
                    } else if (_res.Contains("Bad Request.")) {
                        _rtn = 0;
                    }
                }

                int? __errorCode = 0;
                string __errMsg = "";
                _dc.WriteApiLog(99, pApiName, _syncURL, Utils.CreateFormattedPostRequest(_dict), "O", "RollsMary", _res, 0, pRequestId, "C", DateTime.UtcNow.AddHours(8), "", ref __errorCode, ref __errMsg);
                return (_rtn == 0) ? true : false;

            }
        }

        public void AddRetrySCMRequestToApiLog(string pBuyChipType, string pURL, string pPostData, long pRequestRid) {
            string _retryURL = "";
            using (TelebetDataContext _dc = new TelebetDataContext(connectionString)) {
                _retryURL = _dc.GetSysTable().Where(w => w.wItemCode == "SMS_TELB_PROVIDER_URL").Select(s => s.wValue).FirstOrDefault();

                Dictionary<string, string> _dictInt = new Dictionary<string, string>();

                // Internal SMS
                _dictInt.Add("systemId", "ACSRollex");
                _dictInt.Add("licenseKey", "4f59dbc7-f478-46a7-8090-cecd80532b0a");
                _dictInt.Add("apiName", "UpdateTelebetDataForRetry");
                _dictInt.Add("buyChipType", pBuyChipType);
                _dictInt.Add("buyChipURL", pURL);
                _dictInt.Add("buyChipPostData", pPostData);
                _dictInt.Add("buyChipRequestRid", pRequestRid.ToString());

                string populatedEndPoint = Utils.CreateFormattedPostRequest(_dictInt);

                int? __errorCode = 0;
                string __errMsg = "";
                _dc.WriteApiLog(33, "sms_TelbRequest", _retryURL, populatedEndPoint.ToString(), "O", "RollsMary", "", 0, pRequestRid, "O", DateTime.UtcNow.AddHours(8), "", ref __errorCode, ref __errMsg);
            }

        }

        public long SetCustomerChipTran(SetCustomerChipTranRt pRt, ref int? pErrCode, ref string pMsg) {
            long? _rtnRowId = -1;
            try {
                using (TelebetDataContext _dc = new TelebetDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    //wTelbCustomer 電投客人
                    foreach (var row in pRt.pCustomerChipTranData) {
                        //row.wAuthBy = base.
                    }
                    string _pXMLStr = Transform.ToXML<GetCustomerChipTranByRowID_TelebetResult>(pRt.pCustomerChipTranData).InnerXml;

                    pXML = XElement.Parse(_pXMLStr);

                    _dc.SetCustomerChipTran(pXML, pRt.bActionType, pRt.bMainCompNo, pRt.bNonceToken, 'Y', ref _rtnRowId, ref pErrCode, ref pMsg);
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

        public bool SetCustomerTelebetLog(SetCustomerTelebetLogRt pRt, ref string pCode, ref string pMsg) {
            bool _rtn = false;
            int? _errCode = 0;
            string _errMessage = "";
            XElement pXML = null;
            string _pXMLStr = "";

            try {
                using (TelebetDataContext _dc = new TelebetDataContext(connectionString)) {
                    var _cageLog = _dc.GetCustomerTelebetLog(pRt.pTelebetRid, null, null, null, null, null, null).OrderByDescending(o => o.wCurDateTime).FirstOrDefault();
                    if (_cageLog != null) {

                        _cageLog.wUpdby = pRt.pUpdBy;
                        _cageLog.wUpdDt = DateTime.UtcNow.AddHours(8);
                        _cageLog.wReservedBy = pRt.pUpdBy;

                        _pXMLStr = Transform.ToXML<GetCustomerTelebetLogResult>(new List<GetCustomerTelebetLogResult>() { _cageLog }).InnerXml;
                        pXML = XElement.Parse(_pXMLStr);
                        _dc.SetCustomerTelebetLog(pXML, 'U', pRt.pCompNo, "", ref _errCode, ref _errMessage);
                    }
                }

            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetCustomerTelebetLog", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }
        //public long SetCustomerTelebetLog(SetCustomerTelebetLogRt pRt, ref int? pErrCode, ref string pMsg) {
        //    long? _rtnRowId = null;

        //    if (pRt == null || pRt.pData == null) {
        //        throw new Exception(Share.Resources.Lang.global_msgInvalidInputData);
        //    }


        //    try {
        //        using (TelebetDataContext _dc = new TelebetDataContext(connectionString)) {
        //            _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

        //            List<GetCustomerTelebetTran_TelebetResult> _lst = new List<GetCustomerTelebetTran_TelebetResult>();
        //            _lst.Add(pRt.pData);

        //            XElement pXML = null;
        //            string _pXMLStr = Transform.ToXML<GetCustomerTelebetTran_TelebetResult>(_lst).InnerXml;
        //            pXML = XElement.Parse(_pXMLStr);

        //            //if (pRt.bActionType.ToString() == ConstantString.ACTIONTYPE_INSERT)
        //            _dc.SetCustomerTelebetLog(pXML, pRt.bActionType, pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg);

        //        }
        //        if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
        //            pMsg = "OK";
        //        }
        //        //pMsg = string.IsNullOrEmpty(pMsg) ? "OK" : pMsg;

        //        return _rtnRowId ?? -1;
        //    } catch (System.Exception _ex) {
        //        pMsg = _ex.Message;
        //        AcsUtils.WriteEvtLog("", _ex);
        //        throw new Exception(_ex.Message);
        //    }

        //}

        public List<SetCustomerChipMovementCentreResult> SetCustomerChipMovementCentre(SetCustomerChipMovementCentreRt pRt, ref long? pRtnRowID, ref string pGuid, ref int? pErrCode, ref string pMsg) {
            List<SetCustomerChipMovementCentreResult> _rtnList = null;
            try {
                using (TelebetDataContext _dc = new TelebetDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetCustomerChipTranByRowID_TelebetResult>(pRt.pCustomerChipTranDataList).InnerXml;

                    pXML = XElement.Parse(_pXMLStr);

                    _rtnList = _dc.SetCustomerChipMovementCentre(pXML, pRt.pActionType, pRt.bMainCompNo, pRt.pTryRun, ref pRtnRowID, ref pGuid, ref pErrCode, ref pMsg).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCustomerChipTranCurrAmtByCustRid_TelebetResult> GetCustomerChipTranCurrAmtByCustRid_Telebet(GetCustomerChipTranCurrAmtByCustRid_TelebetRt pRt, ref string pMsg) {
            List<GetCustomerChipTranCurrAmtByCustRid_TelebetResult> _rtnList = null;
            try {
                using (TelebetDataContext _dc = new TelebetDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetCustomerChipTranCurrAmtByCustRid_Telebet(pRt.pCustomerRid).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }


        public List<GetCustomerChipsByCageResult> GetCustomerChipsByCage(GetCustomerChipsByCageRt pRt, ref string pMsg) {
            List<GetCustomerChipsByCageResult> _rtnList = null;
            try {
                using (TelebetDataContext _dc = new TelebetDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetCustomerChipsByCage(pRt.pCustomerRid, pRt.pAgentCodeIn, pRt.pLocationGrp, pRt.pCurrCode).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCountryCodeResult> GetCountryCode(ref string pMsg) {
            List<GetCountryCodeResult> _rtnList = null;
            try {
                using (TelebetDataContext _dc = new TelebetDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetCountryCode().ToList();

                    pMsg = "Success";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public string[] SplitTelToDialCodeAndNumber(string pTel) {
            string _errMsg = string.Empty;
            string _tempTel = "";
            string[] _telList = null;
            List<int?> _dialCodeLst = GetCountryCode(ref _errMsg).Select(q => q.wDialCode).ToList<int?>();
            Regex _regex = new Regex(@"\+(" + string.Join("|", _dialCodeLst.ToArray()) + ")");

            foreach (Match match in _regex.Matches(pTel)) {
                _tempTel = pTel.Replace(match.Value, match.Value + "-");
                _tempTel = _tempTel.Replace("--", "-");
                _tempTel = _tempTel.Replace(" ", "");
                _tempTel = _tempTel.Replace("+", "");
                _telList = _tempTel.Split('-');
            }
            if (_telList.Count() == 2) {
                return _telList;
            } else {
                return null;
            }
        }

        public List<GetCustomerTelbInfoResult> GetCustomerTelbInfo(GetCustomerTelbInfoRt pRt, ref string pMsg) {
            List<GetCustomerTelbInfoResult> _rtnList = null;
            try {
                using (TelebetDataContext _dc = new TelebetDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetCustomerTelbInfo(pRt.pCustomerRid).ToList();
                    pMsg = "OK";
                }
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetCustomerTelbInfo", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCustomerTelbV2Result> GetCustomerTelbV2(GetCustomerTelbV2Rt pRt, ref string pMsg) {
            List<GetCustomerTelbV2Result> _rtnList = null;
            try {
                using (TelebetDataContext _dc = new TelebetDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetCustomerTelbV2(pRt.pAgentCodeIn, pRt.pStatus, pRt.pCustCName, pRt.pTelbCustomerID, pRt.pUserLineGrp, pRt.pTelbSMS, pRt.pTelbAcctVer,
                        pRt.bSort, pRt.bPageNum, pRt.bPageSize).ToList();
                    pMsg = "OK";
                }
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetCustomerTelbV2", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetTelebetTranInfoResult> GetTelebetTranInfo(GetTelebetTranInfoRt pRt, ref string pMsg) {

            List<GetTelebetTranInfoResult> _rtnList = null;
            try {
                using (TelebetDataContext _dc = new TelebetDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetTelebetTranInfo(pRt.pCustomerRID, pRt.pCompNo, pRt.pCageCodeIn).ToList();
                    pMsg = "OK";
                }
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetTelebetTranInfo", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetTelebetTranLstResult> GetTelebetTranLst(GetTelebetTranLstRt pRt, ref string pMsg) {

            List<GetTelebetTranLstResult> _rtnList = null;
            try {
                using (TelebetDataContext _dc = new TelebetDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetTelebetTranLst(pRt.pRowID, pRt.pCustomerRID, pRt.pCompNo, pRt.pCageCodeIn).ToList();
                    pMsg = "OK";
                }
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetTelebetTranLst", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetTelebetTranDtlResult> GetTelebetTranDtl(GetTelebetTranDtlRt pRt, ref string pMsg) {

            List<GetTelebetTranDtlResult> _rtnList = null;
            try {
                using (TelebetDataContext _dc = new TelebetDataContext(connectionString_rpt)) {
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

        public List<GetTelebetTranDtl_ByRowIDResult> GetTelebetTranDtl_ByRowID(GetTelebetTranDtl_ByRowIDRt pRt, ref string pMsg) {

            List<GetTelebetTranDtl_ByRowIDResult> _rtnList = null;
            try {
                using (TelebetDataContext _dc = new TelebetDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetTelebetTranDtl_ByRowID(pRt.pRowID).ToList();
                    pMsg = "OK";
                }
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetTelebetTranDtl_ByRowID", _ex);
                throw new Exception(_ex.Message);
            }
        }





        public long SetProcessTelebetTranDtl(SetProcessTelebetTranDtlRt pRt, ref int? pErrCode, ref string pMsg) {
            long? _rtnRowId = null;

            if (pRt == null || pRt.pData == null) {
                throw new Exception(Share.Resources.Lang.global_msgInvalidInputData);
            }

            pRt.pData.wCageCodeIn = pRt.bCageCodeIn;

            try {
                using (TelebetDataContext _dc = new TelebetDataContext(connectionString)) {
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
                AcsUtils.WriteEvtLog("SetProcessTelebetTranDtl", _ex);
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
                using (TelebetDataContext _dc = new TelebetDataContext(connectionString)) {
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

        public long SetTelebetTranDtl_FundOut(SetTelebetTranDtl_FundOutRt pRt, ref int? pErrCode, ref string pMsg) {
            long? _rtnRowId = null;

            if (pRt == null || pRt.pData == null) {
                throw new Exception(Share.Resources.Lang.global_msgInvalidInputData);
            }

            pRt.pData.wCageCodeIn = pRt.bCageCodeIn;

            try {
                using (TelebetDataContext _dc = new TelebetDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    List<GetTelebetTranDtl_ByGuidResult> _lst = new List<GetTelebetTranDtl_ByGuidResult>();
                    _lst.Add(pRt.pData);

                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetTelebetTranDtl_ByGuidResult>(_lst).InnerXml;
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
                AcsUtils.WriteEvtLog("SetTelebetTranDtl_FundOut", _ex);
                throw new Exception(_ex.Message);
            }

        }

        public void SetProcessTelebetTran(SetProcessTelebetTranRt pRt, ref int? pErrCode, ref string pMsg, ref long? pTranRowId, ref long? pTranDtlRowId) {

            if (pRt == null || pRt.pData == null) {
                throw new Exception(Share.Resources.Lang.global_msgInvalidInputData);
            }

            pRt.pData.wCageCodeIn = pRt.bCageCodeIn;

            try {
                using (TelebetDataContext _dc = new TelebetDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    List<GetTelebetTranInfoResult> _lst = new List<GetTelebetTranInfoResult>();
                    _lst.Add(pRt.pData);

                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetTelebetTranInfoResult>(_lst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);

                    if (pRt.bActionType.ToString() == ConstantString.ACTIONTYPE_INSERT)
                        _dc.SetProcessTelebetTran(pXML, null, pRt.bActionType, pRt.pUpdateUserRid, pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg, ref pTranRowId, ref pTranDtlRowId);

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

        public void SetProcessTelebetRollingSettle(SetProcessTelebetRollingSettleRt pRt, ref int? pErrCode, ref string pMsg) {

            if (pRt == null || pRt.pDate == null) {
                throw new Exception(Share.Resources.Lang.global_msgInvalidInputData);
            }

            try {
                using (DataContext.SUNERP.TelebetContext.TelebetDataContext _dc = new DataContext.SUNERP.TelebetContext.TelebetDataContext(SUNERPConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    _dc.SetProcessTelebetRollingSettle(pRt.pDate, pRt.pUpdateUserRid, 0, "", ref pErrCode, ref pMsg);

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

        public long SetPropsChipTran(SetPropsChipTranRt pRt, ref int? pErrCode, ref string pMsg) {
            long? _rtnRowId = null;

            if (pRt == null || pRt.pData == null) {
                throw new Exception(Share.Resources.Lang.global_msgInvalidInputData);
            }

            pRt.pData.wCageCodeIn = pRt.bCageCodeIn;

            try {
                using (TelebetDataContext _dc = new TelebetDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    List<GetPropsChipTranResult> _lst = new List<GetPropsChipTranResult>();
                    _lst.Add(pRt.pData);

                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetPropsChipTranResult>(_lst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);


                    _dc.SetPropsChipTran(pXML, pRt.bActionType, pRt.bMainCompNo, pRt.bNonceToken, pRt.pUpdateBy, ref pErrCode, ref pMsg, ref _rtnRowId);

                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                //pMsg = string.IsNullOrEmpty(pMsg) ? "OK" : pMsg;

                return _rtnRowId ?? -1;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }

        }

        public long SetTelebetTran(SetTelebetTranRt pRt, ref int? pErrCode, ref string pMsg) {
            long? _rtnRowId = null;

            if (pRt == null || pRt.pData == null) {
                throw new Exception(Share.Resources.Lang.global_msgInvalidInputData);
            }

            try {
                using (TelebetDataContext _dc = new TelebetDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    List<GetTelebetTranLstResult> _lst = new List<GetTelebetTranLstResult>();
                    _lst.Add(pRt.pData);

                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetTelebetTranLstResult>(_lst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);

                    //if (pRt.bActionType.ToString() == ConstantString.ACTIONTYPE_INSERT)
                    _dc.SetTelebetTran(pXML, pRt.bActionType, pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg, ref _rtnRowId);

                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                //pMsg = string.IsNullOrEmpty(pMsg) ? "OK" : pMsg;

                return _rtnRowId ?? -1;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }

        }

        public long SetTelebetRollingRequest(SetTelebetRollingRequestRt pRt, ref int? pErrCode, ref string pMsg) {
            long? _rtnRowId = null;

            if (pRt == null || pRt.pData == null) {
                throw new Exception(Share.Resources.Lang.global_msgInvalidInputData);
            }


            try {
                using (TelebetDataContext _dc = new TelebetDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    List<GetTelebetRollingRequestResult> _lst = new List<GetTelebetRollingRequestResult>();
                    _lst.Add(pRt.pData);

                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetTelebetRollingRequestResult>(_lst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);

                    //if (pRt.bActionType.ToString() == ConstantString.ACTIONTYPE_INSERT)
                    _dc.SetTelebetRollingRequest(pXML, pRt.bActionType, pRt.bMainCompNo, pRt.bNonceToken, pRt.pRequestUpdBy, pRt.pUpdateBy, ref pErrCode, ref pMsg, ref _rtnRowId);

                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                //pMsg = string.IsNullOrEmpty(pMsg) ? "OK" : pMsg;

                return _rtnRowId ?? -1;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }

        }

        public List<GetPropsChipTranResult> GetPropsChipTran(GetPropsChipTranRt pRt, ref string pMsg) {

            List<GetPropsChipTranResult> _rtnList = null;
            try {
                using (TelebetDataContext _dc = new TelebetDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetPropsChipTran(pRt.pCompno, pRt.pCageCodeIn, pRt.pDate, pRt.pShift, pRt.pChipCode, pRt.pCurrCode, pRt.pBeginDt, pRt.pEndDt, pRt.bPageNum, pRt.bPageSize).ToList();
                    pMsg = "OK";
                }
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetPropsChipTran", _ex);
                throw new Exception(_ex.Message);
            }
        }
        public List<GetTelebetRollingRequestResult> GetTelebetRollingRequest(GetTelebetRollingRequestRt pRt, ref string pMsg) {

            List<GetTelebetRollingRequestResult> _rtnList = null;
            try {
                using (TelebetDataContext _dc = new TelebetDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetTelebetRollingRequest(pRt.pCompno, pRt.pCageCodeIn, pRt.pChipCode, pRt.pCurrCode).ToList();
                    pMsg = "OK";
                }
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetTelebetRollingRequest", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetTelebetTranLst_TelebetResult> GetTelebetTranLst_Telebet(GetTelebetTranLst_TelebetRt pRt, ref string pMsg) {

            List<GetTelebetTranLst_TelebetResult> _rtnList = null;
            try {
                using (TelebetDataContext _dc = new TelebetDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetTelebetTranLst_Telebet(pRt.pCustCName, pRt.pTelbCustomerID, pRt.pLocation, pRt.pCompNo, pRt.pCageCodeIn, pRt.pSessionID, pRt.pFmDate, pRt.pToDate, pRt.pAgentCodeIn, pRt.pSysStage, pRt.pStatus, pRt.pShowWithDraw, pRt.bPageNum, pRt.bPageSize, pRt.bSort).ToList();
                    pMsg = "OK";
                }
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetTelebetTranLst", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetTelebetTranDtlLst_TelebetResult> GetTelebetTranDtlLst_Telebet(GetTelebetTranLst_TelebetRt pRt, ref string pMsg) {

            List<GetTelebetTranDtlLst_TelebetResult> _rtnList = null;
            try {
                using (TelebetDataContext _dc = new TelebetDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetTelebetTranDtlLst_Telebet(pRt.pCustCName, pRt.pTelbCustomerID, pRt.pLocation, pRt.pCompNo, pRt.pCageCodeIn, pRt.pSessionID, pRt.pFmDate, pRt.pToDate, pRt.pAgentCodeIn, pRt.pStatus).ToList();
                    pMsg = "OK";
                }
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetTelebetTranDtl", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetTelebetTranDtlLst_ByRowIDResult> GetTelebetTranDtlLst_ByRowID(GetTelebetTranDtlLst_ByRowIDRt pRt, ref string pMsg) {

            List<GetTelebetTranDtlLst_ByRowIDResult> _rtnList = null;
            try {
                using (TelebetDataContext _dc = new TelebetDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetTelebetTranDtlLst_ByRowID(pRt.pRowID).ToList();
                    pMsg = "OK";
                }
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetTelebetTranDtlLst_ByRowID", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<SetTelebetExchangeResult> SetTelebetExchange(SetTelebetExchangeRt pRt, ref int? pErrCode, ref string pMsg, ref string pGuid) {
            List<SetTelebetExchangeResult> _rtn = null;

            try {
                using (TelebetDataContext _dc = new TelebetDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.SetTelebetExchange(pRt.bMainCompNo, pRt.bMainCageCodeIn, pRt.bMainCounter, "", pRt.pSessionID, pRt.pUpdateBy, pRt.pAuthBy, pRt.pTryRun, ref pErrCode, ref pMsg, ref pGuid).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }

                return _rtn;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetTelebetExchange", _ex);
                throw new Exception(_ex.Message);
            }

        }

        public void Add_ErrorLog(int pMainCompNo, int pCompNo, string pFormID, string pError, bool pGenRid = true) {
            int? _errCode = 0;
            string _errMessage = "";
            using (TelebetDataContext _dc = new TelebetDataContext(connectionString)) {
                _dc.WriteErrorLog(pMainCompNo, pCompNo, pFormID, pError, ref _errCode, ref _errMessage);
            }
        }

        public void Add_ApiLog(int pCompNo, string pApiName, string pQueryStr, string pPostData, string pTranType, string pSrc, string pResponse, int pFailCnt, long pReferRID, string pStatus, string pType, ref int? __errorCode, ref string __errMsg) {
            //ERROR LOG +System.Environment.StackTrace
            using (TelebetDataContext _dc = new TelebetDataContext(connectionString)) {
                _dc.WriteApiLog(pCompNo, pApiName, pQueryStr, pPostData, pTranType, pSrc, pResponse, pFailCnt, pReferRID, pStatus, DateTime.UtcNow.AddHours(8), pType, ref __errorCode, ref __errMsg);
            }
        }

        public List<GetBPlayCommResult> GetBPlayComm(GetBPlayCommRt pRt, ref string pMsg) {
            List<GetBPlayCommResult> _rtnList = null;
            try {
                using (TelebetDataContext _dc = new TelebetDataContext()) {
                    _rtnList = _dc.GetBPlayComm(pRt.pCompNo,
                        pRt.bCageCodeIn,
                        pRt.pCapitalType,
                        pRt.pCustType,
                        pRt.pAgentRatio,
                        pRt.pCurDateTime,
                        pRt.pChipCode,
                        pRt.pCurrCode,
                        pRt.pPlayType,
                        pRt.pAgentCodeIn,
                        pRt.pIsSecretPlay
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

        public List<SetTelebetFundOutResult> SetTelebetFundOut(SetTelebetFundOutRt pRt, ref int? pErrCode, ref string pMsg, ref string pGuid) {
            List<SetTelebetFundOutResult> _rtn = null;

            try {
                using (TelebetDataContext _dc = new TelebetDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.SetTelebetFundOut(pRt.bMainCompNo, pRt.bMainCageCodeIn, pRt.bMainCounter, "", pRt.pSession, pRt.pRefRid, pRt.pUpdateBy, pRt.pAuthBy, pRt.pTryRun, ref pGuid, ref pErrCode, ref pMsg).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }

                return _rtn;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetTelebetFundOut", _ex);
                throw new Exception(_ex.Message);
            }

        }

        public List<GetEasyBetGameHistBySessionIDResult> GetEasyBetGameHistBySessionID(GetEasyBetGameHistBySessionIDRt pRt, ref string pMsg) {
            List<GetEasyBetGameHistBySessionIDResult> _rtnList = null;
            try {
                using (TelebetDataContext _dc = new TelebetDataContext()) {
                    _rtnList = _dc.GetEasyBetGameHistBySessionID(pRt.pSessionID, pRt.bPageNum, pRt.bPageSize).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetEasyBetGameRollingHistBySessionIDResult> GetEasyBetGameRollingHistBySessionID(GetEasyBetGameRollingHistBySessionIDRt pRt, ref string pMsg) {
            List<GetEasyBetGameRollingHistBySessionIDResult> _rtnList = null;
            try {
                using (TelebetDataContext _dc = new TelebetDataContext()) {
                    _rtnList = _dc.GetEasyBetGameRollingHistBySessionID(pRt.pSessionID, pRt.bPageNum, pRt.bPageSize).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }


        public List<GetTelebetAgentWalletTranListResult> GetTelebetAgentWalletTranList(GetTelebetAgentWalletTranListRt pRt, ref string pMsg) {
            List<GetTelebetAgentWalletTranListResult> _rtnList = null;
            try {
                using (TelebetDataContext _dc = new TelebetDataContext()) {
                    _rtnList = _dc.GetTelebetAgentWalletTranList(pRt.pAgentCodeIn, pRt.pTranType, pRt.pActionType, pRt.pType, pRt.pCapitalType, pRt.pStatus, pRt.pCurrCode, pRt.pRatio, pRt.pCompNo, pRt.pCageCodeIn, pRt.pBeginDt, pRt.pEndDt, pRt.pLineGrp, pRt.bPageNum, pRt.bPageSize).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetTelebetAgentWalletTranByRowIDResult> GetTelebetAgentWalletTranByRowID(GetTelebetAgentWalletTranByRowIDRt pRt, ref string pMsg) {
            List<GetTelebetAgentWalletTranByRowIDResult> _rtnList = null;
            try {
                using (TelebetDataContext _dc = new TelebetDataContext()) {
                    _rtnList = _dc.GetTelebetAgentWalletTranByRowID(pRt.pRowID).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public long SetProcessTelebetAgentWalletTran(SetProcessTelebetAgentWalletTranRt pRt, ref int? pErrCode, ref string pMsg) {
            long? _rtnRowId = null;
            SetProcessTelebetAgentWalletTranResult _result = new SetProcessTelebetAgentWalletTranResult();
            try {
                using (TelebetDataContext _dc = new TelebetDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetTelebetAgentWalletTranByRowIDResult>(pRt.pData).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _result = _dc.SetProcessTelebetAgentWalletTran(pXML, pRt.bMainCompNo, 0, pRt.bNonceToken, 'Y', ref pErrCode, ref pMsg).FirstOrDefault();
                    _rtnRowId = _result == null ? 0 : _result.RowID;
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

        public List<SetTelebetAgentWalletCashoutResult> SetTelebetAgentWalletCashout(SetTelebetAgentWalletCashoutRt pRt, ref int? pErrCode, ref string pMsg, ref string pGuid) {
            List<SetTelebetAgentWalletCashoutResult> _rtn = null;

            try {
                using (TelebetDataContext _dc = new TelebetDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    XElement pXML2 = null;
                    string _pXMLStr = Transform.ToXML<GetTelebetAgentWalletTranByRowIDResult>(pRt.pData).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _rtn = _dc.SetTelebetAgentWalletCashout(pXML, pRt.bMainCompNo, pRt.bMainCageCodeIn, pRt.bMainCounter, pRt.bNonceToken, pRt.pUpdBy, pRt.pAuthBy, pRt.pTryRun, ref pErrCode, ref pMsg, ref pGuid).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }

                return _rtn;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetTelebetAgentWalletCashout", _ex);
                throw new Exception(_ex.Message);
            }

        }

        public List<GetTelebetAgentWalletBalByAgentCodeInResult> GetTelebetAgentWalletBalByAgentCodeIn(GetTelebetAgentWalletBalByAgentCodeInRt pRt, ref string pMsg) {
            List<GetTelebetAgentWalletBalByAgentCodeInResult> _rtnList = null;
            try {
                using (TelebetDataContext _dc = new TelebetDataContext()) {
                    _rtnList = _dc.GetTelebetAgentWalletBalByAgentCodeIn(pRt.pAgentCodeIn).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetTelebetCustomerIDAmountInfoResult> GetTelebetCustomerIDAmountInfo(GetTelebetCustomerIDAmountInfoRt pRt, ref string pMsg) {
            List<GetTelebetCustomerIDAmountInfoResult> _rtnList = null;
            try {
                using (TelebetDataContext _dc = new TelebetDataContext()) {
                    _rtnList = _dc.GetTelebetCustomerIDAmountInfo(pRt.pAgentCodeIn, pRt.pCurrCode, pRt.pRatio, pRt.bSort, pRt.bPageNum, pRt.bPageSize).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<SCMv3_ActionTelebetExchangeResult> SCMv3_ActionTelebetExchange(SCMv3_ActionTelebetExchangeRt pRt, ref int? pErrCode, ref string pMsg, ref string pGuid) {
            List<SCMv3_ActionTelebetExchangeResult> _rtnList = null;
            try {
                using (TelebetDataContext _dc = new TelebetDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.SCMv3_ActionTelebetExchange(pRt.bMainCompNo, pRt.bMainCageCodeIn, pRt.bMainCounter, pRt.pAdmissionID,
                        pRt.pUpdBy, pRt.pAuthBy, pRt.pTryRun, pRt.pRefRid, "", ref pErrCode, ref pMsg, ref pGuid).ToList();
                }
                //pMsg = "OK";
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<MTB_ActionTelebetExchangeResult> MTB_ActionTelebetExchange(MTB_ActionTelebetExchangeRt pRt, ref int? pErrCode, ref string pMsg, ref string pGuid) {
            List<MTB_ActionTelebetExchangeResult> _rtnList = null;
            try {
                using (TelebetDataContext _dc = new TelebetDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.MTB_ActionTelebetExchange(pRt.bMainCompNo, pRt.bMainCageCodeIn, pRt.bMainCounter, pRt.pAdmissionID,
                        pRt.pUpdBy, pRt.pAuthBy, pRt.pTryRun, pRt.pRefRid, "", ref pErrCode, ref pMsg, ref pGuid).ToList();
                }
                //pMsg = "OK";
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }


        #region "SUNERP"
        public List<DataContext.SUNERP.TelebetContext.GetPitLocationResult> GetPitLocation(GetPitLocationRt pRt, ref string pMsg) {
            List<DataContext.SUNERP.TelebetContext.GetPitLocationResult> _rtnList = null;
            try {
                using (DataContext.SUNERP.TelebetContext.TelebetDataContext _dc = new DataContext.SUNERP.TelebetContext.TelebetDataContext(SUNERPConnectionString)) {
                    _rtnList = _dc.GetPitLocation(pRt.pCompNo, pRt.pCageCodeIn, pRt.pRecStatus).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (Exception _ex) {

                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<DataContext.SUNERP.TelebetContext.GetTelebetRequestAccountLstResult> GetTelebetRequestAccountLst(GetTelebetRequestAccountLstRt pRt, ref string pMsg) {
            List<DataContext.SUNERP.TelebetContext.GetTelebetRequestAccountLstResult> _rtnList = null;
            try {
                using (DataContext.SUNERP.TelebetContext.TelebetDataContext _dc = new DataContext.SUNERP.TelebetContext.TelebetDataContext(SUNERPConnectionString)) {
                    _rtnList = _dc.GetTelebetRequestAccountLst(pRt.pFormDate, pRt.pToDate, pRt.pFirstName, pRt.pAddress, pRt.pTelbDialCode, pRt.pTelbTel, pRt.pApprovedStatus, pRt.pWorldCheckStatus, pRt.pRecStatus, pRt.bPageSize, pRt.bPageNum).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (Exception _ex) {

                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<DataContext.SUNERP.TelebetContext.GetTelebetWalletTranListResult> GetTelebetWalletTranList(GetTelebetWalletTranListRt pRt, ref string pMsg) {
            List<DataContext.SUNERP.TelebetContext.GetTelebetWalletTranListResult> _rtnList = null;
            try {
                using (DataContext.SUNERP.TelebetContext.TelebetDataContext _dc = new DataContext.SUNERP.TelebetContext.TelebetDataContext(SUNERPConnectionString)) {
                    _rtnList = _dc.GetTelebetWalletTranList(pRt.pAgentCodeIn, pRt.pTranType, pRt.pActionType, pRt.pStoreType, pRt.pCapitalType, pRt.pSysStatus, pRt.pCurrCode, pRt.pRatio, pRt.pCompNo, pRt.pCageCodeIn, pRt.pBeginDt, pRt.pEndDt, pRt.pLineGrp, pRt.bPageNum, pRt.bPageSize).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (Exception _ex) {

                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<DataContext.SUNERP.TelebetContext.GetTelebetRollingSettleTranResult> GetTelebetRollingSettleTran(GetTelebetRollingSettleTranRt pRt, ref string pMsg) {
            List<DataContext.SUNERP.TelebetContext.GetTelebetRollingSettleTranResult> _rtnList = null;
            try {
                using (DataContext.SUNERP.TelebetContext.TelebetDataContext _dc = new DataContext.SUNERP.TelebetContext.TelebetDataContext(SUNERPConnectionString)) {
                    _rtnList = _dc.GetTelebetRollingSettleTran(pRt.pAgentCodeIn, pRt.pCurrCode, pRt.pSysStatus, pRt.pBeginDt, pRt.pEndDt, pRt.bPageNum, pRt.bPageSize).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (Exception _ex) {

                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<DataContext.SUNERP.TelebetContext.GetTelebetWalletTranByRowIDResult> GetTelebetWalletTranByRowID(GetTelebetWalletTranByRowIDRt pRt, ref string pMsg) {
            List<DataContext.SUNERP.TelebetContext.GetTelebetWalletTranByRowIDResult> _rtnList = null;
            try {
                using (DataContext.SUNERP.TelebetContext.TelebetDataContext _dc = new DataContext.SUNERP.TelebetContext.TelebetDataContext(SUNERPConnectionString)) {
                    _rtnList = _dc.GetTelebetWalletTranByRowID(pRt.pRowID).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<DataContext.SUNERP.TelebetContext.GetTelebetWalletBalByAgentCodeInResult> GetTelebetWalletBalByAgentCodeIn(GetTelebetWalletBalByAgentCodeInRt pRt, ref string pMsg) {
            List<DataContext.SUNERP.TelebetContext.GetTelebetWalletBalByAgentCodeInResult> _rtnList = null;
            try {
                using (DataContext.SUNERP.TelebetContext.TelebetDataContext _dc = new DataContext.SUNERP.TelebetContext.TelebetDataContext(SUNERPConnectionString)) {
                    _rtnList = _dc.GetTelebetWalletBalByAgentCodeIn(pRt.pAgentCodeIn).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public long SetProcessTelebetWalletTran(SetProcessTelebetWalletTranRt pRt, ref int? pErrCode, ref string pMsg) {
            long? _rtnRowId = null;
            DataContext.SUNERP.TelebetContext.SetProcessTelebetWalletTranResult _result = new DataContext.SUNERP.TelebetContext.SetProcessTelebetWalletTranResult();
            try {
                using (DataContext.SUNERP.TelebetContext.TelebetDataContext _dc = new DataContext.SUNERP.TelebetContext.TelebetDataContext(SUNERPConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<DataContext.SUNERP.TelebetContext.GetTelebetWalletTranByRowIDResult>(pRt.pData).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _result = _dc.SetProcessTelebetWalletTran(pXML, pRt.bMainCompNo, 0, pRt.bNonceToken, 'Y', ref pErrCode, ref pMsg).FirstOrDefault();
                    _rtnRowId = _result == null ? 0 : _result.RowID;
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

        public void SetTelebetRequestAccountStatus(SetTelebetRequestAccountStatusRt pRt, ref int? pErrCode, ref string pMsg) {
            DataContext.SUNERP.TelebetContext.SetTelebetRequestAccountStatusResult _result = new DataContext.SUNERP.TelebetContext.SetTelebetRequestAccountStatusResult();
            try {
                using (DataContext.SUNERP.TelebetContext.TelebetDataContext _dc = new DataContext.SUNERP.TelebetContext.TelebetDataContext(SUNERPConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<TelebetAccountStatus>(pRt.pDataLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _dc.SetTelebetRequestAccountStatus(pXML, pRt.bMainCompNo, 0, pRt.bNonceToken, 'Y', ref pErrCode, ref pMsg).FirstOrDefault();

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

        public List<DataContext.SUNERP.TelebetContext.SetTelebetWalletCashoutResult> SetTelebetWalletCashout(SetTelebetWalletCashoutRt pRt, ref int? pErrCode, ref string pMsg, ref string pUUID) {
            List<DataContext.SUNERP.TelebetContext.SetTelebetWalletCashoutResult> _rtn = null;

            try {
                using (DataContext.SUNERP.TelebetContext.TelebetDataContext _dc = new DataContext.SUNERP.TelebetContext.TelebetDataContext(SUNERPConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    XElement pXML2 = null;
                    string _pXMLStr = Transform.ToXML<DataContext.SUNERP.TelebetContext.GetTelebetWalletTranByRowIDResult>(pRt.pData).InnerXml;
                    string _pXMLStr2 = Transform.ToXML<DataContext.SUNERP.TelebetContext.GetMarkerListForOrderingResult>(pRt.pData2).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    pXML2 = XElement.Parse(_pXMLStr2);
                    _rtn = _dc.SetTelebetWalletCashout(pXML, pXML2, pRt.bMainCompNo, pRt.bMainCageCodeIn, pRt.bMainCounter, pRt.bNonceToken, pRt.pUpdBy, pRt.pAuthBy, pRt.pTryRun, ref pErrCode, ref pMsg, ref pUUID).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }

                return _rtn;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetTelebetWalletCashout", _ex);
                throw new Exception(_ex.Message);
            }

        }

        public List<DataContext.SUNERP.TelebetContext.GetTelebetWalletTranAmountInfoResult> GetTelebetWalletTranAmountInfo(GetTelebetWalletTranAmountInfoRt pRt, ref string pMsg) {
            List<DataContext.SUNERP.TelebetContext.GetTelebetWalletTranAmountInfoResult> _rtnList = null;
            try {
                using (DataContext.SUNERP.TelebetContext.TelebetDataContext _dc = new DataContext.SUNERP.TelebetContext.TelebetDataContext(SUNERPConnectionString)) {
                    _rtnList = _dc.GetTelebetWalletTranAmountInfo(pRt.pAgentCodeIn, pRt.pCurrCode, pRt.pRatio, pRt.bSort, pRt.bPageNum, pRt.bPageSize).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<DataContext.SUNERP.TelebetContext.GetDocumentByRefRidResult> GetDocumentByRefRid(GetDocumentByRefRidRt pRt, ref string pMsg) {
            List<DataContext.SUNERP.TelebetContext.GetDocumentByRefRidResult> _rtnList = null;
            try {
                using (DataContext.SUNERP.TelebetContext.TelebetDataContext _dc = new DataContext.SUNERP.TelebetContext.TelebetDataContext(SUNERPConnectionString)) {
                    _rtnList = _dc.GetDocumentByRefRid(pRt.pRefRID, pRt.pCategory, pRt.pSizeType).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<DataContext.SUNERP.TelebetContext.GetTelebetTranFundInRequestResult> GetTelebetTranFundInRequest(GetTelebetTranFundInRequestRt pRt, ref string pMsg) {
            List<DataContext.SUNERP.TelebetContext.GetTelebetTranFundInRequestResult> _rtnList = null;
            try {
                using (DataContext.SUNERP.TelebetContext.TelebetDataContext _dc = new DataContext.SUNERP.TelebetContext.TelebetDataContext(SUNERPConnectionString)) {
                    _rtnList = _dc.GetTelebetTranFundInRequest(pRt.pCompNo, pRt.pCageCodeIn).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<DataContext.SUNERP.TelebetContext.GetTelebetTranFundInRequestByRowIDResult> GetTelebetTranFundInRequestByRowID(GetTelebetTranFundInRequestByRowIDRt pRt, ref string pMsg) {
            List<DataContext.SUNERP.TelebetContext.GetTelebetTranFundInRequestByRowIDResult> _rtnList = null;
            try {
                using (DataContext.SUNERP.TelebetContext.TelebetDataContext _dc = new DataContext.SUNERP.TelebetContext.TelebetDataContext(SUNERPConnectionString)) {
                    _rtnList = _dc.GetTelebetTranFundInRequestByRowID(pRt.pTelebetTranDtlRowID).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<DataContext.SUNERP.TelebetContext.GetTelebetPropsChipTranListByRowIDResult> GetTelebetPropsChipTranListByRowID(GetTelebetPropsChipTranListByRowIDRt pRt, ref string pMsg) {
            List<DataContext.SUNERP.TelebetContext.GetTelebetPropsChipTranListByRowIDResult> _rtnList = null;
            try {
                using (DataContext.SUNERP.TelebetContext.TelebetDataContext _dc = new DataContext.SUNERP.TelebetContext.TelebetDataContext(SUNERPConnectionString)) {
                    _rtnList = _dc.GetTelebetPropsChipTranListByRowID(pRt.pRowID).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public void CallFundInComplete(CallFundInCompleteRt pRt, ref int? pErrCode, ref string pMsg) {
            string _apiMsg = string.Empty;
            bool _apiSuccess = false;
            string _SCMEndPoint = string.Empty;
            decimal _availCredit = 0;
            try {
                using (DataContext.SUNERP.TelebetContext.TelebetDataContext _dcSUNERP = new DataContext.SUNERP.TelebetContext.TelebetDataContext(SUNERPConnectionString)) {
                    List<DataContext.SUNERP.TelebetContext.SCM_GetTelbCustInfoByAdmissionIDResult> _lst = new List<DataContext.SUNERP.TelebetContext.SCM_GetTelbCustInfoByAdmissionIDResult>();
                    _lst = _dcSUNERP.SCM_GetTelbCustInfoByAdmissionID(pRt.pAdmissionId).ToList();
                    if (_lst.Any()) {
                        _availCredit = _lst.Select(s => s.AvailCredit).FirstOrDefault() ?? 0;
                    }
                }

                using (TelebetDataContext _dc = new TelebetDataContext(connectionString)) {
                    _SCMEndPoint = _dc.GetSysTable().Where(w => w.wItemCode == "SCMv3_API_URL").Select(s => s.wValue).FirstOrDefault();

                    FundInCompleteRt _rt = new FundInCompleteRt();
                    _rt.admissionId = pRt.pAdmissionId;
                    _rt.memberLogin = pRt.pMmemberLogin;
                    _rt.fundInOutId = pRt.pFundInOutId;
                    _rt.externalFundInOutId = pRt.pExternalFundInOutId;
                    _rt.isApproved = pRt.pIsApproved;
                    _rt.availableFundInLimit = 0; //_availCredit - (pRt.pIsApproved ? pRt.pAmount : 0);//成功的時候，要扣回金額

                    try {
                        CallApiRpMsg _apiRtn = Utils.CallApi<CallApiRpMsg>(_SCMEndPoint, "/api/v3/common/fundInComplete", _rt);
                        if (_apiRtn != null && !AcsUtils.IsOutputMessageOK(_apiRtn.message, _apiRtn.code) && _apiRtn.code != 7013) {//這個api比較特別,7013：This transaction has been done already;我們就當成功了
                            _apiMsg = "Call Api fundInComplete Failed:" + "code:" + _apiRtn.code.ToString() + ((_apiRtn != null && !string.IsNullOrEmpty(_apiRtn.message)) ? ("Message:" + _apiRtn.message) : string.Empty);
                        } else {
                            _apiSuccess = true;
                        }
                    } catch (Exception _apiEx) {
                        _apiMsg = "Call Api fundInComplete Failed;" + ((_apiEx != null && !string.IsNullOrEmpty(_apiEx.Message)) ? _apiEx.Message : string.Empty);
                    }
                }


                using (DataContext.SUNERP.TelebetContext.TelebetDataContext _dcSUNERP = new DataContext.SUNERP.TelebetContext.TelebetDataContext(SUNERPConnectionString)) {
                    _dcSUNERP.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    //List<DataContext.SUNERP.TelebetContext.GetTelebetTranDtlByRowIDResult> _lst = _dcSUNERP.GetTelebetTranDtlByRowID(pRt.pExternalFundInOutId).ToList();
                    //if (_lst != null && _lst.Count > 0) {
                    //    foreach (DataContext.SUNERP.TelebetContext.GetTelebetTranDtlByRowIDResult _tempResult in _lst) {
                    //        if (_apiSuccess && pRt.pIsUpdateSysStatus) {//api有反應才update
                    //            _tempResult.SysStatus = pRt.pIsApproved ? 'C' : 'F';//確認為C，不批準為F
                    //        }

                    //        _tempResult.ResponseStatus = _apiSuccess ? 'S' : 'F';
                    //    }

                    //    XElement pXML = null;
                    //    string _pXMLStr = Transform.ToXML<DataContext.SUNERP.TelebetContext.GetTelebetTranDtlByRowIDResult>(_lst).InnerXml;
                    //    pXML = XElement.Parse(_pXMLStr);

                    //    long? _rtnRowId = -1;
                    //    _dcSUNERP.SetTelebetTranDtl(pXML, 'U', pRt.bMainCompNo, 0, pRt.bNonceToken, 'Y', ref pErrCode, ref pMsg, ref _rtnRowId);

                    //    _dcSUNERP.SetTeleBetApprovalAfterCallApiFundInComplete(pRt.pExternalFundInOutId, pRt.pIsApproved？"Y":"N", _apiSuccess ? "Y" : "N", pRt.pIsUpdateSysStatus ? "Y" : "N", pRt.pUpdBy, pRt.bMainCompNo, 0, pRt.bNonceToken, ref pErrCode, ref pMsg);
                    //}

                    //改為直接call sp
                    _dcSUNERP.SetTeleBetApprovalAfterCallApiFundInComplete(pRt.pExternalFundInOutId, pRt.pIsApproved ? "Y" : "N", _apiSuccess ? "Y" : "N", pRt.pIsUpdateSysStatus ? "Y" : "N", pRt.pUpdBy, pRt.bMainCompNo, 0, pRt.bNonceToken, ref pErrCode, ref pMsg);
                }


                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    if (_apiSuccess) {
                        pMsg = "OK";
                    } else {
                        pMsg = _apiMsg;
                    }
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("FundInComplete", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public void CallPropsChipComplete(CallPropsChipCompleteRt pRt, ref int? pErrCode, ref string pMsg) {
            string _apiMsg = string.Empty;
            bool _apiSuccess = false;
            string _SCMEndPoint = string.Empty;
            decimal _availCredit = 0;

            try {
                using (TelebetDataContext _dc = new TelebetDataContext(connectionString)) {
                    _SCMEndPoint = _dc.GetSysTable().Where(w => w.wItemCode == "SCMv3_API_URL").Select(s => s.wValue).FirstOrDefault();
                    //  _SCMEndPoint = @"http://scm-member-v3.qwerasdf.gq"; //for demo testing
                    try {
                        CallApiRpMsg _apiRtn = Utils.CallApi<CallApiRpMsg>(_SCMEndPoint, "/api/v3/common/propZoneWallet/fundInComplete", pRt);
                        if (_apiRtn != null && !AcsUtils.IsOutputMessageOK(_apiRtn.message, _apiRtn.code) && _apiRtn.code != 7013) {
                            _apiMsg = "Call Api fundInComplete Failed:" + "code:" + _apiRtn.code.ToString() + ((_apiRtn != null && !string.IsNullOrEmpty(_apiRtn.message)) ? ("Message:" + _apiRtn.message) : string.Empty);
                        } else {
                            _apiSuccess = true;
                        }
                    } catch (Exception _apiEx) {
                        _apiMsg = "Call Api fundInComplete Failed;" + ((_apiEx != null && !string.IsNullOrEmpty(_apiEx.Message)) ? _apiEx.Message : string.Empty);
                    }
                }
            } catch (Exception _ex) {
                pMsg += _ex.Message + "\n";
                AcsUtils.WriteEvtLog("PropsChipComplete", _ex);
                throw new Exception(_ex.Message);
            }

            try {
                using (DataContext.SUNERP.TelebetContext.TelebetDataContext _dcSUNERP = new DataContext.SUNERP.TelebetContext.TelebetDataContext(SUNERPConnectionString)) {
                    _dcSUNERP.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    //改為直接call sp

                    _dcSUNERP.SetTelebetPropsChipApprovalAfterCallApiFundInComplete(
                        pRt.fundInOutId
                        , pRt.externalFundInOutId
                        , pRt.isApproved ? "Y" : "N"
                        , _apiSuccess ? "Y" : "N"
                        , pRt.pUpdBy
                        , pRt.bMainCompNo
                        , 0
                        , pRt.bNonceToken
                        , ref pErrCode
                        , ref pMsg);
                }

                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    if (_apiSuccess) {
                        pMsg = "OK";
                    } else {
                        pMsg = _apiMsg;
                    }
                }
            } catch (Exception _ex) {
                pMsg += _ex.Message + "\n";
                AcsUtils.WriteEvtLog("SetTelebetPropsChipApprovalAfterCallApiFundInComplete", _ex);
                throw new Exception(_ex.Message);
            }
        }




        public void CallRetryTelebetPropsChipApprovalCallOutComplete(CallRetryTelebetPropsChipApprovalCallOutCompleteRt pRt, ref int? pErrCode, ref string pMsg) {
            string _apiMsg = string.Empty;
            bool _apiSuccess = false;
            string _SCMEndPoint = string.Empty;
            decimal _availCredit = 0;

            try {
                //call other Api
                using (TelebetDataContext _dc = new TelebetDataContext(connectionString)) {
                    _SCMEndPoint = _dc.GetSysTable().Where(w => w.wItemCode == "SCMv3_API_URL").Select(s => s.wValue).FirstOrDefault();
                    //  _SCMEndPoint = @"http://scm-member-v3.qwerasdf.gq"; //for demo testing
                    try {

                        CallApiRpMsg _apiRtn = Utils.CallApi<CallApiRpMsg>(_SCMEndPoint, "/api/v3/common/propZoneWallet/fundInComplete", pRt);
                        if (_apiRtn != null && !AcsUtils.IsOutputMessageOK(_apiRtn.message, _apiRtn.code) && _apiRtn.code != 7013) {//這個api比較特別,7013：This transaction has been done already;我們就當成功了
                            _apiMsg = "Call Api fundInComplete Failed:" + "code:" + _apiRtn.code.ToString() + ((_apiRtn != null && !string.IsNullOrEmpty(_apiRtn.message)) ? ("Message:" + _apiRtn.message) : string.Empty);
                        } else {
                            _apiSuccess = true;
                        }
                    } catch (Exception _apiEx) {
                        _apiMsg = "Call Api fundInComplete Failed;" + ((_apiEx != null && !string.IsNullOrEmpty(_apiEx.Message)) ? _apiEx.Message : string.Empty);
                    }
                }
            } catch (Exception _ex) {
                pMsg += _ex.Message + "\n";
                AcsUtils.WriteEvtLog("RetryTelebetPropsChipApprovalCallOutComplete", _ex);
                throw new Exception(_ex.Message);
            }

            try {
                //call system sp to update value
                using (DataContext.SUNERP.TelebetContext.TelebetDataContext _dcSUNERP = new DataContext.SUNERP.TelebetContext.TelebetDataContext(SUNERPConnectionString)) {
                    _dcSUNERP.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    //改為直接call sp

                    _dcSUNERP.RetryTelebetPropsChipApprovalCallOutComplete(
                        pRt.fundInOutId
                        , pRt.externalFundInOutId
                        , _apiSuccess ? "Y" : "N"
                        , pRt.pUpdBy
                        , pRt.bMainCompNo
                        , 0
                        , pRt.bNonceToken
                        , ref pErrCode
                        , ref pMsg);
                }

                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    if (_apiSuccess) {
                        pMsg = "OK";
                    } else {
                        pMsg = _apiMsg;
                    }
                }
            } catch (Exception _ex) {
                pMsg += _ex.Message + "\n";
                AcsUtils.WriteEvtLog("SetTelebetPropsChipApprovalAfterCallApiFundInComplete", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public void CallFundInRequest(CallFundInRequestRt pRt, ref int? pErrCode, ref string pMsg) {
            string _SCMEndPoint = string.Empty;
            List<DataContext.SUNERP.TelebetContext.GetTelbCageBuyChipInfoResult> _lst;
            try {
                using (DataContext.SUNERP.TelebetContext.TelebetDataContext _dcSUNERP = new DataContext.SUNERP.TelebetContext.TelebetDataContext(SUNERPConnectionString)) {
                    _lst = new List<DataContext.SUNERP.TelebetContext.GetTelbCageBuyChipInfoResult>();
                    _lst = _dcSUNERP.GetTelbCageBuyChipInfo(pRt.pCustomerRID, pRt.pCompNo, pRt.pCageCodeIn).ToList();
                }

                if (_lst != null && _lst.Any()) {
                    DataContext.SUNERP.TelebetContext.GetTelbCageBuyChipInfoResult _result = _lst.FirstOrDefault();
                    if (_result.AvailCredit >= pRt.pRollingChip) {
                        using (TelebetDataContext _dc = new TelebetDataContext(connectionString)) {
                            _SCMEndPoint = _dc.GetSysTable().Where(w => w.wItemCode == "SCMv3_API_URL").Select(s => s.wValue).FirstOrDefault();

                            FundInRequestRt _rt = new FundInRequestRt();
                            _rt.memberLogin = _result.TelbCustomerID;
                            _rt.memberName = _result.CustCName;
                            _rt.memberExternalId = _result.CustomerRID;
                            _rt.memberZoneCd = _result.ZoneCD;
                            _rt.memberCurrencyCd = pRt.pCurrCode;
                            _rt.countryDialingCd = "+" + pRt.pDialCd;
                            _rt.phoneNo = pRt.pPhoneNo;
                            _rt.isVoiceBetting = pRt.pIsVoiceBetting;
                            _rt.fundInRegularChip = 0;
                            _rt.fundInRollingChip = pRt.pRollingChip;
                            _rt.upperLevelMemberLogin = _result.UpLvlTelbCustomerID;
                            _rt.upperLevelMemberName = _result.UpLvlCustCName;
                            _rt.upperLevelMemberExternalId = _result.UpLvlCustomerRID ?? 0;
                            _rt.agentLogin = _result.AgentCodeIn;
                            _rt.agentName = _result.AgentCName;
                            _rt.agentExternalId = _result.AgentRID ?? 0;
                            _rt.availableFundInLimit = _result.AvailCredit ?? 0;

                            try {
                                CallApiRpMsg _rtn = Utils.CallApi<CallApiRpMsg>(_SCMEndPoint, "/api/v3/common/fundInRequest", _rt);
                                if (_rtn != null && !AcsUtils.IsOutputMessageOK(_rtn.message, _rtn.code)) {
                                    pErrCode = _rtn.code;
                                    pMsg = "Call Api CallFundInRequest Failed:" + "code:" + _rtn.code.ToString() + ((_rtn != null && !string.IsNullOrEmpty(_rtn.message)) ? ("Message:" + _rtn.message) : string.Empty);
                                }
                            } catch (Exception _apiEx) {
                                pMsg = "Call Api CallFundInRequest Failed;" + ((_apiEx != null && !string.IsNullOrEmpty(_apiEx.Message)) ? _apiEx.Message : string.Empty);
                            }
                        }
                    } else {
                        pMsg = string.Format("{0},{1}:{2}", Lang.global_msgAvailableFundInLimit, Lang.SMS_OUTSTORE_LIMIT, _result.AvailCredit.ToString());
                    }
                }

                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("fundInRequest", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<DataContext.SUNERP.TelebetContext.GetTelebetTranPlayTypeInfoListResult> GetTelebetTranPlayTypeInfoList(GetTelebetTranPlayTypeInfoListRt pRt, ref string pMsg) {
            List<DataContext.SUNERP.TelebetContext.GetTelebetTranPlayTypeInfoListResult> _rtnList = null;
            try {
                using (DataContext.SUNERP.TelebetContext.TelebetDataContext _dc = new DataContext.SUNERP.TelebetContext.TelebetDataContext(SUNERPConnectionString)) {
                    _rtnList = _dc.GetTelebetTranPlayTypeInfoList(pRt.pAdmissionID).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public void SetProcessTelebetTranPlayTypeInfo(SetProcessTelebetTranPlayTypeInfoRt pRt, ref int? pErrCode, ref string pMsg) {
            try {
                using (DataContext.SUNERP.TelebetContext.TelebetDataContext _dc = new DataContext.SUNERP.TelebetContext.TelebetDataContext(SUNERPConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    if (pRt.pData != null) {
                        if (pRt.pData.Where(s => s.PlayType == "OPERATE" && !string.IsNullOrEmpty(s.RefNo)).Any()) {
                            string _operateRefNo = pRt.pData.Where(s => s.PlayType == "OPERATE").Select(w => w.RefNo).FirstOrDefault();
                            List<WS_OPDB.OPDB_GetValue_SetProcessTelebetTranPlayTypeInfoResult> _list = new List<WS_OPDB.OPDB_GetValue_SetProcessTelebetTranPlayTypeInfoResult>();
                            _list = OPDB_GetValue_SetProcessTelebetTranPlayTypeInfo(new WS_OPDB.OPDB_GetValue_SetProcessTelebetTranPlayTypeInfoRt() {
                                pOperateRefNo = _operateRefNo
                            }, ref pMsg);

                            if (pMsg == "OK" && (_list == null || _list.Count == 0)) {
                                pMsg = Share.Resources.Lang.global_msgInvalidOperateRefNo;
                            }
                        }
                        if (string.IsNullOrEmpty(pMsg) || pMsg == "OK") {
                            XElement pXML = null;
                            string _pXMLStr = Transform.ToXML<DataContext.SUNERP.TelebetContext.GetTelebetTranPlayTypeInfoListResult>(pRt.pData).InnerXml;
                            pXML = XElement.Parse(_pXMLStr);
                            _dc.SetProcessTelebetTranPlayTypeInfo(pXML, pRt.bMainCompNo, 0, pRt.bNonceToken, 'N', ref pErrCode, ref pMsg);

                            if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode) && pRt.pData.Where(s => s.PlayType == "OPERATE" && !string.IsNullOrEmpty(s.RefNo)).Any() && pRt.pIsCallOperationMonitorTableApi) {
                                using (TelebetDataContext _rmDc = new TelebetDataContext(connectionString)) {
                                    string _SCMEndPoint = _SCMEndPoint = _rmDc.GetSysTable().Where(w => w.wItemCode == "SCMv3_API_URL").Select(s => s.wValue).FirstOrDefault();

                                    long _admissionID = pRt.pData.Where(s => s.PlayType == "OPERATE" && !string.IsNullOrEmpty(s.RefNo)).Select(t => t.AdmissionID).FirstOrDefault();
                                    if (_admissionID > 0) {
                                        OperationMonitorTableRt _rt = new OperationMonitorTableRt();
                                        _rt.admissionId = _admissionID;
                                        try {
                                            OperationMonitorTableRp _rtn = Utils.CallApi<OperationMonitorTableRp>(_SCMEndPoint, "/api/v3/common/operationMonitorTable", _rt, 5000, Utils.CallApiMethod.GET);
                                            if (_rtn != null && !string.IsNullOrEmpty(_rtn.tableName)) {
                                                _dc.SCM_OpTeleBetMonitoringSMS("BUYCHIP", _admissionID, _rtn.tableName, 0, 0);
                                            }
                                        } catch (Exception _apiEx) {
                                            //pMsg = "Call Api operationMonitorTable Failed";//暫時不提醒，不要影響現在的Flow
                                        }
                                    }
                                }

                            }
                        }
                    }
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

        public List<WS_OPDB.OPDB_GetValue_SetProcessTelebetTranPlayTypeInfoResult> OPDB_GetValue_SetProcessTelebetTranPlayTypeInfo(WS_OPDB.OPDB_GetValue_SetProcessTelebetTranPlayTypeInfoRt pRt, ref string pMsg) {
            var _rtnList = new List<WS_OPDB.OPDB_GetValue_SetProcessTelebetTranPlayTypeInfoResult>();
            WS_OPDB.OperateDbSoapClient _opDbS = new WS_OPDB.OperateDbSoapClient();
            try {
                _rtnList = _opDbS.OPDB_GetValue_SetProcessTelebetTranPlayTypeInfo(pRt, ref pMsg).ToList();
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("OperateRollsMaryNetwork", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<DataContext.SUNERP.TelebetContext.GetTelebetTranListResult> GetTelebetTranList(GetTelebetTranListRt pRt, ref string pMsg) {
            List<DataContext.SUNERP.TelebetContext.GetTelebetTranListResult> _rtnList = null;
            try {
                using (DataContext.SUNERP.TelebetContext.TelebetDataContext _dc = new DataContext.SUNERP.TelebetContext.TelebetDataContext(SUNERPConnectionString)) {
                    _rtnList = _dc.GetTelebetTranList(pRt.pCustCName, pRt.pTelbCustomerID, pRt.pLocation, pRt.pCompNo, pRt.pCageCodeIn, pRt.pAdmissionID, pRt.pFmDate, pRt.pToDate, pRt.pAgentCodeIn, pRt.pSysStage, pRt.pTelbTranVer, pRt.bPageNum, pRt.bPageSize, pRt.bSort).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetTelebetTranList", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<DataContext.SUNERP.TelebetContext.GetTelebetPropsChipTranListResult> GetTelebetPropsChipTranList(GetTelebetPropsChipTranListRt pRt, ref string pMsg) {
            List<DataContext.SUNERP.TelebetContext.GetTelebetPropsChipTranListResult> _rtnList = null;
            try {
                using (DataContext.SUNERP.TelebetContext.TelebetDataContext _dc = new DataContext.SUNERP.TelebetContext.TelebetDataContext(SUNERPConnectionString)) {
                    _rtnList = _dc.GetTelebetPropsChipTranList(pRt.pCompNo, pRt.pCageCodeIn, pRt.pCurrCode, pRt.pFmDate, pRt.pToDate, pRt.pYearMth, pRt.pChipCode, pRt.pECityPlayType, pRt.pSysStatus, pRt.pResponseStatus, pRt.bPageNum, pRt.bPageSize, pRt.bSort).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetTelebetPropsChipTranList", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<DataContext.SUNERP.TelebetContext.GetTelebetPropsChipTranListRequestResult> GetTelebetPropsChipTranListRequest(GetTelebetPropsChipTranListRequestRt pRt, ref string pMsg) {
            List<DataContext.SUNERP.TelebetContext.GetTelebetPropsChipTranListRequestResult> _rtnList = null;
            try {
                using (DataContext.SUNERP.TelebetContext.TelebetDataContext _dc = new DataContext.SUNERP.TelebetContext.TelebetDataContext(SUNERPConnectionString)) {
                    _rtnList = _dc.GetTelebetPropsChipTranListRequest(pRt.pCompNo, pRt.pCageCodeIn).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetTelebetPropsChipTranListRequest", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<DataContext.SUNERP.TelebetContext.GetTelebetTranDtlLst_ByAdmissionIDResult> GetTelebetTranDtlLst_ByAdmissionID(GetTelebetTranDtlLst_ByAdmissionIDRt pRt, ref string pMsg) {
            List<DataContext.SUNERP.TelebetContext.GetTelebetTranDtlLst_ByAdmissionIDResult> _rtnList = null;
            try {
                using (DataContext.SUNERP.TelebetContext.TelebetDataContext _dc = new DataContext.SUNERP.TelebetContext.TelebetDataContext(SUNERPConnectionString)) {
                    _rtnList = _dc.GetTelebetTranDtlLst_ByAdmissionID(pRt.pAdmissionID).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<DataContext.SUNERP.TelebetContext.GetTelebetTranList_ByAdmissionIDResult> GetTelebetTranList_ByAdmissionID(GetTelebetTranList_ByAdmissionIDRt pRt, ref string pMsg) {
            List<DataContext.SUNERP.TelebetContext.GetTelebetTranList_ByAdmissionIDResult> _rtnList = null;
            try {
                using (DataContext.SUNERP.TelebetContext.TelebetDataContext _dc = new DataContext.SUNERP.TelebetContext.TelebetDataContext(SUNERPConnectionString)) {
                    _rtnList = _dc.GetTelebetTranList_ByAdmissionID(pRt.pAdmissionID).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetTelebetTranList_ByAdmissionID", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public void SetProcessTelebetAdjustRolling(SetProcessTelebetAdjustRollingRt pRt, ref int? pErrCode, ref string pMsg) {
            try {
                using (DataContext.SUNERP.TelebetContext.TelebetDataContext _dc = new DataContext.SUNERP.TelebetContext.TelebetDataContext(SUNERPConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _dc.SetProcessTelebetAdjustRolling(pRt.pCompNo, pRt.pCageCodeIn, pRt.pAgentCodeIn, pRt.pDate, pRt.pShift, pRt.pRollingAmt, pRt.pAdmissionID, pRt.pChipCode, pRt.bMainCompNo, 0, "", 'N', ref pErrCode, ref pMsg);
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetProcessTelebetAdjustRolling", _ex);
                throw new Exception(_ex.Message);
            }

        }

        public void SendTelebetSMS(SendTelebetSMSRt pRt, ref int? pErrCode, ref string pMsg) {
            try {
                using (DataContext.SUNERP.TelebetContext.TelebetDataContext _dc = new DataContext.SUNERP.TelebetContext.TelebetDataContext(SUNERPConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _dc.SCM_SendTelebetSMS(pRt.pCustomerRID, pRt.pSMSType, ref pErrCode, ref pMsg);
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SendTelebetSMS", _ex);
                throw new Exception(_ex.Message);
            }

        }

        public List<DataContext.SUNERP.TelebetContext.GetTelebetTranDtlTransferAllTranResult> GetTelebetTranDtlTransferAllTran(GetTelebetTranDtlTransferAllTranRt pRt, ref string pMsg) {
            List<DataContext.SUNERP.TelebetContext.GetTelebetTranDtlTransferAllTranResult> _rtnList = null;
            try {
                using (DataContext.SUNERP.TelebetContext.TelebetDataContext _dc = new DataContext.SUNERP.TelebetContext.TelebetDataContext(SUNERPConnectionString)) {
                    _rtnList = _dc.GetTelebetTranDtlTransferAllTran(pRt.pTelebetTranDtlRID).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetTelebetTranDtlTransferAllTran", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<DataContext.SUNERP.TelebetContext.GetTelebetGameHistByAdmissionIDResult> GetTelebetGameHistByAdmissionID(GetTelebetGameHistByAdmissionIDRt pRt, ref string pMsg) {
            List<DataContext.SUNERP.TelebetContext.GetTelebetGameHistByAdmissionIDResult> _rtnList = new List<DataContext.SUNERP.TelebetContext.GetTelebetGameHistByAdmissionIDResult>();
            try {
                string _SCMEndPoint = string.Empty;
                using (TelebetDataContext _dc = new TelebetDataContext(connectionString)) {
                    _SCMEndPoint = _dc.GetSysTable().Where(w => w.wItemCode == "SCMv3_API_URL").Select(s => s.wValue).FirstOrDefault();

                    //改成了call api 去拼數據
                    GameRecordRp _rtn = null;
                    try {
                        GameRecordRt _rt = new GameRecordRt();
                        _rt.admissionId = pRt.pAdmissionID;
                        _rt.pageNo = pRt.bPageNum;
                        _rt.pageSize = pRt.bPageSize;

                        _rtn = Utils.CallApi<GameRecordRp>(_SCMEndPoint, "/api/v3/common/gameRecord", _rt, 5000, Utils.CallApiMethod.GET);
                        if (_rtn != null && !AcsUtils.IsOutputMessageOK(_rtn.message, _rtn.code)) {
                            pMsg = "Call Api gameRecord Failed:" + "code:" + _rtn.code.ToString() + ((_rtn != null && !string.IsNullOrEmpty(_rtn.message)) ? ("Message:" + _rtn.message) : string.Empty);
                        }
                    } catch (Exception _apiEx) {
                        pMsg = "Call Api gameRecord Failed:" + ((_apiEx != null && !string.IsNullOrEmpty(_apiEx.Message)) ? _apiEx.Message : string.Empty);
                    }

                    if (string.IsNullOrEmpty(pMsg) && _rtn != null && _rtn.gameRecords != null && _rtn.gameRecords.Count > 0) {
                        List<GetTelebetGameHistByAdmissionIDModel> _modelList = new List<GetTelebetGameHistByAdmissionIDModel>();
                        foreach (GameRecordModel _model in _rtn.gameRecords) {
                            _modelList.Add(new GetTelebetGameHistByAdmissionIDModel() {
                                TranDateTime = _model.tranDate,
                                ZoneCd = _model.zoneCd,
                                TranTypeCd = _model.transactionTypeCd,
                                WinLoss = _model.winLoss,
                                TranAmt = _model.balanceChange,
                                BalAmt = _model.tableBalance
                            });
                        }
                        XElement pXML = null;
                        string _pXMLStr = Transform.ToXML<GetTelebetGameHistByAdmissionIDModel>(_modelList).InnerXml;
                        pXML = XElement.Parse(_pXMLStr);

                        using (DataContext.SUNERP.TelebetContext.TelebetDataContext _dcSUNERP = new DataContext.SUNERP.TelebetContext.TelebetDataContext(SUNERPConnectionString)) {
                            _rtnList = _dcSUNERP.GetTelebetGameHistByAdmissionID(pRt.pAdmissionID, _rtn.totalCount, pXML, pRt.bPageNum, pRt.bPageSize).ToList();
                        }
                    }
                }

                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetTelebetGameHistByAdmissionID", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<DataContext.SUNERP.TelebetContext.GetTeleBetGameRollingHistByAdmissionIDResult> GetTeleBetGameRollingHistByAdmissionID(GetTeleBetGameRollingHistByAdmissionIDRt pRt, ref string pMsg) {
            List<DataContext.SUNERP.TelebetContext.GetTeleBetGameRollingHistByAdmissionIDResult> _rtnList = null;
            try {
                using (DataContext.SUNERP.TelebetContext.TelebetDataContext _dc = new DataContext.SUNERP.TelebetContext.TelebetDataContext(SUNERPConnectionString)) {
                    _rtnList = _dc.GetTeleBetGameRollingHistByAdmissionID(pRt.pAdmissionID, pRt.bPageNum, pRt.bPageSize).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetTeleBetGameRollingHistByAdmissionID", _ex);
                throw new Exception(_ex.Message);
            }
        }




        public long SCMv3_SetTelebetTranDtl(SCMv3_SetTelebetTranDtlRt pRt, ref int? pErrCode, ref string pMsg) {
            long? _rtnRowId = null;

            try {
                using (DataContext.SUNERP.TelebetContext.TelebetDataContext _dc = new DataContext.SUNERP.TelebetContext.TelebetDataContext(SUNERPConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    List<DataContext.SUNERP.TelebetContext.GetTelebetTranDtlByRowIDResult> _lst = _dc.GetTelebetTranDtlByRowID(pRt.pTelebetTranDtlRID).ToList();
                    if (_lst != null && _lst.Count > 0) {
                        bool _isDifferentUpdBy = false;
                        foreach (DataContext.SUNERP.TelebetContext.GetTelebetTranDtlByRowIDResult _tempResult in _lst) {
                            if (_tempResult.ReservedBy > 0 && _tempResult.ReservedBy != pRt.pUpdBy) {
                                _isDifferentUpdBy = true;
                            } else {
                                _tempResult.UpdBy = pRt.pUpdBy;
                                _tempResult.ReservedBy = pRt.pUpdBy;
                            }

                        }
                        if (_isDifferentUpdBy) {
                            pMsg = Lang.msgDifferentUpdBy;
                        } else {
                            XElement pXML = null;
                            string _pXMLStr = Transform.ToXML<DataContext.SUNERP.TelebetContext.GetTelebetTranDtlByRowIDResult>(_lst).InnerXml;
                            pXML = XElement.Parse(_pXMLStr);

                            _dc.SetTelebetTranDtl(pXML, 'U', pRt.bMainCompNo, 0, pRt.bNonceToken, 'Y', ref pErrCode, ref pMsg, ref _rtnRowId);
                        }
                    }
                }

                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }

                return _rtnRowId ?? -1;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SCMv3_SetTelebetTranDtl", _ex);
                throw new Exception(_ex.Message);
            }

        }

        public decimal GetTelbCustAvailCredit(GetTelbCustAvailCreditRt pRt, ref string pMsg) {
            decimal _rtn = 0;
            try {
                using (DataContext.SUNERP.TelebetContext.TelebetDataContext _dc = new DataContext.SUNERP.TelebetContext.TelebetDataContext(SUNERPConnectionString)) {
                    _rtn = _dc.GetTelbCustAvailCredit(pRt.pCustomerRID).Select(s => s.AvailCredit).FirstOrDefault() ?? 0;
                }
                pMsg = "OK";
                return _rtn;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetTelbCustAvailCredit", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<DataContext.SUNERP.TelebetContext.GetTelebetTranCheckOutByAdmissionIDResult> GetTelebetTranCheckOutByAdmissionID(GetTelebetTranCheckOutByAdmissionIDRt pRt, ref string pMsg) {
            List<DataContext.SUNERP.TelebetContext.GetTelebetTranCheckOutByAdmissionIDResult> _rtnList = null;
            try {
                using (DataContext.SUNERP.TelebetContext.TelebetDataContext _dc = new DataContext.SUNERP.TelebetContext.TelebetDataContext(SUNERPConnectionString)) {
                    _rtnList = _dc.GetTelebetTranCheckOutByAdmissionID(pRt.pAdmissionID, pRt.bPageNum, pRt.bPageSize).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetTelebetTranCheckOutByAdmissionID", _ex);
                throw new Exception(_ex.Message);
            }
        }


        public List<DataContext.SUNERP.TelebetContext.GetTelebetAgentRatioAmountLstResult> GetTelebetAgentRatioAmountLst(GetTelebetAgentRatioAmountLstRt pRt, ref string pMsg) {
            List<DataContext.SUNERP.TelebetContext.GetTelebetAgentRatioAmountLstResult> _rtnList = null;
            try {
                using (DataContext.SUNERP.TelebetContext.TelebetDataContext _dc = new DataContext.SUNERP.TelebetContext.TelebetDataContext(SUNERPConnectionString)) {
                    _rtnList = _dc.GetTelebetAgentRatioAmountLst(pRt.AgentCodeIn).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetTelebetAgentRatioAmountLst", _ex);
                throw new Exception(_ex.Message);
            }
        }



        public void RetryTeleBetApprovalFundInComplete(RetryTeleBetApprovalFundInCompleteRt pRt, ref int? pErrCode, ref string pMsg) {
            string _SCMEndPoint = string.Empty;
            DataContext.SUNERP.TelebetContext.GetTelebetApprovalFundInCompleteByRowIDResult _teleBetApprovalFundInCompleteResult;
            try {
                using (DataContext.SUNERP.TelebetContext.TelebetDataContext _dcSUNERP = new DataContext.SUNERP.TelebetContext.TelebetDataContext(SUNERPConnectionString)) {
                    _dcSUNERP.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _teleBetApprovalFundInCompleteResult = _dcSUNERP.GetTelebetApprovalFundInCompleteByRowID(pRt.pTelebetTranDtlRowID).FirstOrDefault();

                    if (_teleBetApprovalFundInCompleteResult != null) {
                        using (TelebetDataContext _dc = new TelebetDataContext(connectionString)) {
                            _SCMEndPoint = _dc.GetSysTable().Where(w => w.wItemCode == "SCMv3_API_URL").Select(s => s.wValue).FirstOrDefault();

                            FundInCompleteRt _rt = new FundInCompleteRt();
                            _rt.admissionId = _teleBetApprovalFundInCompleteResult.AdmissionID;
                            _rt.memberLogin = _teleBetApprovalFundInCompleteResult.TelbCustomerID;
                            _rt.fundInOutId = _teleBetApprovalFundInCompleteResult.RefRID;
                            _rt.externalFundInOutId = _teleBetApprovalFundInCompleteResult.RowID;
                            _rt.isApproved = true;
                            _rt.availableFundInLimit = 0; //(_teleBetApprovalFundInCompleteResult.AvailCredit ?? 0);//Retry的時候SysStatus已經為C了

                            CallApiRpMsg _rtn = null;
                            try {
                                _rtn = Utils.CallApi<CallApiRpMsg>(_SCMEndPoint, "/api/v3/common/fundInComplete", _rt);
                                if (_rtn != null && !AcsUtils.IsOutputMessageOK(_rtn.message, _rtn.code) && _rtn.code != 7013) {//這個api比較特別,7013：This transaction has been done already;我們就當成功了
                                    pErrCode = _rtn.code;
                                    pMsg = "Call Api fundInComplete Failed:" + "code:" + _rtn.code.ToString() + ((_rtn != null && !string.IsNullOrEmpty(_rtn.message)) ? ("Message:" + _rtn.message) : string.Empty);
                                }
                            } catch (Exception _apiEx) {
                                pMsg = "Call Api fundInComplete Failed;" + ((_apiEx != null && !string.IsNullOrEmpty(_apiEx.Message)) ? _apiEx.Message : string.Empty);
                            }

                            if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                                _dcSUNERP.RetryTeleBetApprovalFundInComplete(pRt.pTelebetTranDtlRowID, 'S', pRt.bMainCompNo, 0, pRt.bNonceToken, ref pErrCode, ref pMsg);
                            }
                        }
                    }
                }

                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("RetryTeleBetApprovalFundInComplete", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<SCMv3_ActionExtGrpConfirmResult> SCMv3_ActionExtGrpConfirm(SCMv3_ActionExtGrpConfirmRt pRt, ref int? pErrCode, ref string pMsg, ref string pUUID) {
            List<SCMv3_ActionExtGrpConfirmResult> _rtnList = null;
            try {
                using (TelebetDataContext _dc = new TelebetDataContext(connectionString)) {
                    _rtnList = _dc.SCMv3_ActionExtGrpConfirm(pRt.bMainCompNo, pRt.bMainCageCodeIn, pRt.bMainCounter, pRt.pTelebetTranDtlRID,
                        pRt.pUpdBy, pRt.pAuthBy, pRt.pTryRun, "", ref pErrCode, ref pMsg, ref pUUID).ToList();

                    if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode) && pRt.pTryRun != 'Y') {
                        using (DataContext.SUNERP.TelebetContext.TelebetDataContext _dcSUNERP = new DataContext.SUNERP.TelebetContext.TelebetDataContext(SUNERPConnectionString)) {
                            _dcSUNERP.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                            DataContext.SUNERP.TelebetContext.GetTelebetApprovalFundInCompleteByRowIDResult _teleBetApprovalFundInCompleteResult = _dcSUNERP.GetTelebetApprovalFundInCompleteByRowID(pRt.pTelebetTranDtlRID).FirstOrDefault();

                            if (_teleBetApprovalFundInCompleteResult != null) {

                                string _SCMEndPoint = _dc.GetSysTable().Where(w => w.wItemCode == "SCMv3_API_URL").Select(s => s.wValue).FirstOrDefault();

                                FundInCompleteRt _rt = new FundInCompleteRt();
                                _rt.admissionId = _teleBetApprovalFundInCompleteResult.AdmissionID;
                                _rt.memberLogin = _teleBetApprovalFundInCompleteResult.TelbCustomerID;
                                _rt.fundInOutId = _teleBetApprovalFundInCompleteResult.RefRID;
                                _rt.externalFundInOutId = _teleBetApprovalFundInCompleteResult.RowID;
                                _rt.isApproved = true;
                                _rt.availableFundInLimit = 0; //(_teleBetApprovalFundInCompleteResult.AvailCredit ?? 0);//這個時候SysStatus已經為C了

                                bool _apiSuccess = false;
                                try {
                                    CallApiRpMsg _rtn = Utils.CallApi<CallApiRpMsg>(_SCMEndPoint, "/api/v3/common/fundInComplete", _rt);
                                    if (_rtn != null && !AcsUtils.IsOutputMessageOK(_rtn.message, _rtn.code) && _rtn.code != 7013) {//這個api比較特別,7013：This transaction has been done already;我們就當成功了
                                        _apiSuccess = false;
                                    } else {
                                        _apiSuccess = true;
                                    }
                                } catch (Exception _apiEx) {
                                    //call api error暫時不提醒，並且不要影響現有操作
                                }

                                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                                    _dcSUNERP.SetProcessTeleBetExtGroupApprovalFundInComplete(pRt.pTelebetTranDtlRID, _apiSuccess ? 'S' : 'F', pRt.bMainCompNo, 0, pRt.bNonceToken, ref pErrCode, ref pMsg);
                                }
                            }
                        }
                    }

                }

                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }

                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        //2019-05-10 添加卡錢、出M
        public long SetTelebetTranDtlExt(SetTelebetTranDtlExtRt pRt, ref int? pErrCode, ref string pMsg) {
            long? _rtnRowId = null;
            long pRtRowId = 0;

            if (pRt == null) {
                throw new Exception(Share.Resources.Lang.global_msgInvalidInputData);
            }

            try {
                using (DataContext.SUNERP.TelebetContext.TelebetDataContext _dc = new DataContext.SUNERP.TelebetContext.TelebetDataContext(SUNERPConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _dc.SetTelebetTranDtlExt(pRtRowId, pRt.pTelebetTranDtlRID, pRt.pCapitalType, pRt.pRatio, pRt.pAmountChipB, pRt.pAmountMarker, pRt.pUpdBy, 'I', 0, 0, 'Y', ref pErrCode, ref pMsg, ref _rtnRowId);

                }
                return _rtnRowId ?? -1;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetTelebetTranDtlExt", _ex);
                throw new Exception(_ex.Message);
            }

        }

        // MTB APlay / BPlay 出碼CONFIRM
        public void SetMTBActionWalletFundIn(SetMTBActionWalletFundInRt pRt, ref int? pErrCode, ref string pMsg) {
            string _SCMEndPoint = string.Empty;
            DataContext.SUNERP.TelebetContext.GetTelebetApprovalFundInCompleteByRowIDResult _teleBetApprovalFundInCompleteResult;
            if (pRt == null) {
                throw new Exception(Share.Resources.Lang.global_msgInvalidInputData);
            }

            try {
                using (DataContext.SUNERP.TelebetContext.TelebetDataContext _dcSUNERP = new DataContext.SUNERP.TelebetContext.TelebetDataContext(SUNERPConnectionString)) {
                    _dcSUNERP.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _dcSUNERP.MTB_ActionWalletFundIn(pRt.pTelebetTranDtlRID, pRt.pAmountChipB, pRt.pAmountMarker, pRt.pUpdBy, 0, ref pErrCode, ref pMsg);

                    //Call FUND_IN_COMPLETE
                    if (pErrCode == 0) {
                        _teleBetApprovalFundInCompleteResult = _dcSUNERP.GetTelebetApprovalFundInCompleteByRowID(pRt.pTelebetTranDtlRID).FirstOrDefault();

                        if (_teleBetApprovalFundInCompleteResult != null) {

                            using (TelebetDataContext _dc = new TelebetDataContext(connectionString)) {
                                _SCMEndPoint = _dc.GetSysTable().Where(w => w.wItemCode == "SCMv3_API_URL").Select(s => s.wValue).FirstOrDefault();

                                FundInCompleteRt _rt = new FundInCompleteRt();
                                _rt.admissionId = _teleBetApprovalFundInCompleteResult.AdmissionID;
                                _rt.memberLogin = _teleBetApprovalFundInCompleteResult.TelbCustomerID;
                                _rt.fundInOutId = _teleBetApprovalFundInCompleteResult.RefRID;
                                _rt.externalFundInOutId = _teleBetApprovalFundInCompleteResult.RowID;
                                _rt.isApproved = true;
                                _rt.availableFundInLimit = 0; //(_teleBetApprovalFundInCompleteResult.AvailCredit ?? 0);//Retry的時候SysStatus已經為C了

                                CallApiRpMsg _rtn = null;
                                try {
                                    _rtn = Utils.CallApi<CallApiRpMsg>(_SCMEndPoint, "/api/v3/common/fundInComplete", _rt);
                                    if (_rtn != null && !AcsUtils.IsOutputMessageOK(_rtn.message, _rtn.code) && _rtn.code != 7013) {//這個api比較特別,7013：This transaction has been done already;我們就當成功了
                                        pErrCode = _rtn.code;
                                        pMsg = "Call Api fundInComplete Failed:" + "code:" + _rtn.code.ToString() + ((_rtn != null && !string.IsNullOrEmpty(_rtn.message)) ? ("Message:" + _rtn.message) : string.Empty);
                                    }
                                } catch (Exception _apiEx) {
                                    pMsg = "Call Api fundInComplete Failed;" + ((_apiEx != null && !string.IsNullOrEmpty(_apiEx.Message)) ? _apiEx.Message : string.Empty);
                                }

                                _dcSUNERP.SetTeleBetApprovalAfterCallApiFundInComplete(pRt.pTelebetTranDtlRID, "Y", (pErrCode == 0) ? "Y" : "N", "Y", pRt.pUpdBy, pRt.bMainCompNo, 0, pRt.bNonceToken, ref pErrCode, ref pMsg);

                            }
                        }
                    }

                    // Update 
                }

            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetMTBAPlayFundIn", _ex);
                throw new Exception(_ex.Message);
            }

        }

        public List<DataContext.SUNERP.TelebetContext.GetTelebetCompanySiteListResult> GetTelebetCompanySiteList(RollsMary.Data.RequestModels.OnlyBaseRt pRt, ref string pMsg) {
            List<DataContext.SUNERP.TelebetContext.GetTelebetCompanySiteListResult> _rtnList = null;
            try {
                using (DataContext.SUNERP.TelebetContext.TelebetDataContext _dc = new DataContext.SUNERP.TelebetContext.TelebetDataContext(SUNERPConnectionString)) {
                    _rtnList = _dc.GetTelebetCompanySiteList().ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (Exception _ex) {

                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }
        public List<DataContext.SUNERP.TelebetContext.GetTelebetCompSetOptLstResult> GetTelebetCompSetOptLst(RollsMary.Data.RequestModels.OnlyBaseRt pRt, ref string pMsg) {
            List<DataContext.SUNERP.TelebetContext.GetTelebetCompSetOptLstResult> _rtnList = null;
            try {
                using (DataContext.SUNERP.TelebetContext.TelebetDataContext _dc = new DataContext.SUNERP.TelebetContext.TelebetDataContext(SUNERPConnectionString)) {
                    _rtnList = _dc.GetTelebetCompSetOptLst().ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (Exception _ex) {

                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<DataContext.SUNERP.TelebetContext.GetTelebetCommSetResult> GetTelebetCommSet(GetTelebetCommSetRt pRt, ref string pMsg) {
            List<DataContext.SUNERP.TelebetContext.GetTelebetCommSetResult> _rtnList = null;
            try {
                using (DataContext.SUNERP.TelebetContext.TelebetDataContext _dc = new DataContext.SUNERP.TelebetContext.TelebetDataContext(SUNERPConnectionString)) {
                    _rtnList = _dc.GetTelebetCommSet(pRt.pCompNo, pRt.pYearMth).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (Exception _ex) {

                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<DataContext.SUNERP.TelebetContext.SetTelebetCommSetResult> SetTelebetCommSet(SetTelebetCommSetRt pRt, ref int? pErrCode, ref string pMsg) {
            List<DataContext.SUNERP.TelebetContext.SetTelebetCommSetResult> _rtnLst = null;
            try {
                using (DataContext.SUNERP.TelebetContext.TelebetDataContext _dc = new DataContext.SUNERP.TelebetContext.TelebetDataContext(SUNERPConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<DataContext.SUNERP.TelebetContext.GetTelebetCommSetResult>(pRt.pLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _rtnLst = _dc.SetTelebetCommSet(pXML, pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnLst;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public long SetTelebetPropsChipTran(SetTelebetPropsChipTranRt pRt, ref int? pErrCode, ref string pMsg) {
            long? _rtnRowId = null;

            if (pRt == null || pRt.pData == null) {
                throw new Exception(Share.Resources.Lang.global_msgInvalidInputData);
            }
            try {
                using (DataContext.SUNERP.TelebetContext.TelebetDataContext _dc = new DataContext.SUNERP.TelebetContext.TelebetDataContext(SUNERPConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    List<TelebetPropsChipTran> _lst = new List<TelebetPropsChipTran>();
                    _lst.Add(pRt.pData);


                    string _pJson = JsonConvert.SerializeObject(pRt.pData);

                    _dc.SetTelebetPropsChipTran(_pJson, pRt.bActionType, pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg, ref _rtnRowId);

                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                //pMsg = string.IsNullOrEmpty(pMsg) ? "OK" : pMsg;

                return _rtnRowId ?? -1;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetTelebetPropsChipTran", _ex);
                throw new Exception(_ex.Message);
            }

        }

        public List<DataContext.SUNERP.TelebetContext.GetMarkerListForOrderingResult> GetMarkerListForOrdering(GetMarkerListForOrderingRt pRt, ref string pMsg) {
            List<DataContext.SUNERP.TelebetContext.GetMarkerListForOrderingResult> _rtnList = null;
            try {
                using (DataContext.SUNERP.TelebetContext.TelebetDataContext _dc = new DataContext.SUNERP.TelebetContext.TelebetDataContext(SUNERPConnectionString)) {
                    _rtnList = _dc.GetMarkerListForOrdering(pRt.pAgentCodeIn).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            }
            catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }


        #endregion "SUNERP"


    }
}
