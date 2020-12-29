using AcsFabric.Data.Helper;
using RollsMary.Data.DataContext.ExpenseContext;
using RollsMary.Data.RequestModels.Expense;
using RollsMary.Share.Global.Constants;
using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.Net;
using System.Text;
using System.Web;
using System.Xml;
using System.Xml.Linq;

namespace RollsMary.Data.Infos.Expense {

    public class ExpenseInfo {
        private string connectionString = RollsMary.Data.Properties.Settings.Default.RollsMaryConnectionString;
        private string connectionString_rpt = RollsMary.Data.Properties.Settings.Default.RollsMaryRptConnectionString;

        public List<GetExpTranCardResult> GetExpTranCard(GetExpTranCardRt pRt, ref string pMsg) {
            List<GetExpTranCardResult> _rtnList = null;
            try {
                using (ExpenseDataContext _dc = new ExpenseDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetExpTranCard(pRt.bMainCompNo, pRt.pLineGrp, pRt.pCompNo, pRt.pCageCodeIn, pRt.pAgentCodeIn, pRt.pExpCode, pRt.pExpCategory, pRt.pPrtGrp,
                        pRt.pYearMth, pRt.pFromDate, pRt.pToDate, pRt.pVoucherNo, pRt.pRoomNo, pRt.pExpGroup, pRt.pExpSite, pRt.pLocationGrp,
                        pRt.pCurrCode, pRt.pCardNo, pRt.bSort, pRt.bPageNum, pRt.bPageSize).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public GetExpTranCard_ByRowIDResult GetExpTranCard_ByRowId(RollsMary.Data.RequestModels.GetByRowIdRt pRt, ref string pMsg) {
            GetExpTranCard_ByRowIDResult _rtn = null;
            try {
                using (ExpenseDataContext _dc = new ExpenseDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    var _lineGrp = "";
                    _dc.GetLineGrp(String.IsNullOrWhiteSpace(pRt.bUsrId) ? pRt.bFromIPadUserId : pRt.bUsrId, ref _lineGrp);
                    _rtn = _dc.GetExpTranCard_ByRowID(pRt.RowID, _lineGrp).FirstOrDefault();
                }
                pMsg = "OK";
                return _rtn;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<SetProcessExpTranResult> SetExpTranCard(SetExpTranCardRt pRt, ref int? pErrCode, ref string pMsg) {
            List<SetProcessExpTranResult> _lst = new List<SetProcessExpTranResult>();
            try {
                using (ExpenseDataContext _dc = new ExpenseDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetExpTranCard_ByRowIDResult>(pRt.pExpTranData).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _lst = _dc.SetProcessExpTran(pXML, pRt.bActionType, pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();
                }

                // pMsg = (pMsg == "" ? "OK" : pMsg);
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _lst;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }



        public List<GetCompCageListResult> GetCompCageLst(RollsMary.Data.RequestModels.GetCompCageRt pRt, ref string pMsg) {
            List<GetCompCageListResult> _rtnList = null;
            try {
                if (pRt != null) {
                    using (ExpenseDataContext _dc = new ExpenseDataContext(connectionString)) {
                        _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                        _rtnList = _dc.GetCompCageList(pRt.bMainCompNo, pRt.wShowCompNo, pRt.wShowCageCodeIn, pRt.wShowType, pRt.wLineGrp).ToList();
                    }
                    pMsg = "OK";
                }
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetAgentCardResult> GetAgentCard(GetAgentCardRt pRt, ref string pMsg) {
            List<GetAgentCardResult> _rtnList = null;


            try {
                using (ExpenseDataContext _dc = new ExpenseDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetAgentCard(pRt.pAgentCodeIn, pRt.pHolderName, pRt.pStatus, pRt.pCardGroup, pRt.bUserLineGrp, pRt.bPageSize, pRt.bPageNum).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public GetAgentCard_ByRowIDResult GetAgentCard_ByRowId(RollsMary.Data.RequestModels.GetByRowIdRt pRt, ref string pMsg) {
            GetAgentCard_ByRowIDResult _rtn = null;
            try {
                using (ExpenseDataContext _dc = new ExpenseDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetAgentCard_ByRowID(pRt.RowID).FirstOrDefault();
                }
                pMsg = "OK";
                return _rtn;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public string SetAgentCard(SetAgentCardRt pRt, ref int? pErrCode, ref string pMsg) {
            try {
                using (ExpenseDataContext _dc = new ExpenseDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetAgentCard_ByRowIDResult>(pRt.pAgentCardData).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _dc.SetAgentCard(pXML, pRt.bActionType, pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg);
                }

                // pMsg = (pMsg == "" ? "OK" : pMsg);
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";

                    foreach (GetAgentCard_ByRowIDResult _data in pRt.pAgentCardData) {
                        if (pRt.pSetCredit) {
                            UpdateAgentCardCredit(pRt.bMainCompNo, _data.wCardCodeIn);
                        } else {
                            UpdateMAgentCard(pRt.bMainCompNo, _data.RowID);
                        }
                    }


                }

                return pMsg;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetBFTranResult> GetBFTran(GetBFTranRt pRt, ref string pMsg) {
            List<GetBFTranResult> _rtnList = null;
            try {
                using (ExpenseDataContext _dc = new ExpenseDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    var _lineGrp = "";
                    _dc.GetLineGrp(String.IsNullOrWhiteSpace(pRt.bUsrId) ? pRt.bFromIPadUserId : pRt.bUsrId, ref _lineGrp);
                    pRt.pLineGrp = _lineGrp;
                    _rtnList = _dc.GetBFTran(pRt.pCompLocation, pRt.pCompLocationGrp, pRt.pCurrCode, pRt.pCompNo, pRt.pCageCodeIn, pRt.pItemGrp,
                        pRt.pActionType, pRt.pAgentCodeIn, pRt.pYearMth, pRt.pYearMth_Process, pRt.pIsShowCurrentMth, pRt.pShowType,
                        pRt.pLineGrp, pRt.bSort, pRt.bPageNum, pRt.bPageSize, pRt.pExpirePeriod).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public GetBFTran_ByRowIDResult GetBFTran_ByRowID(RollsMary.Data.RequestModels.GetByRowIdRt pRt, ref string pMsg) {
            GetBFTran_ByRowIDResult _rtn = null;
            try {
                using (ExpenseDataContext _dc = new ExpenseDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    var _lineGrp = "";
                    _dc.GetLineGrp(String.IsNullOrWhiteSpace(pRt.bUsrId) ? pRt.bFromIPadUserId : pRt.bUsrId, ref _lineGrp);
                    _rtn = _dc.GetBFTran_ByRowID(pRt.RowID).Where(q => _lineGrp == "" || q.wLineGrp == _lineGrp || q.wViewGrp == _lineGrp).FirstOrDefault();
                }
                pMsg = "OK";
                return _rtn;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public GetBFTran_ByRowIDResult GetBFTranByRowId(RollsMary.Data.RequestModels.GetByRowIdRt pRt, ref string pMsg) {
            GetBFTran_ByRowIDResult _rtn = null;
            try {
                using (ExpenseDataContext _dc = new ExpenseDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    var _lineGrp = "";
                    _dc.GetLineGrp(String.IsNullOrWhiteSpace(pRt.bUsrId) ? pRt.bFromIPadUserId : pRt.bUsrId, ref _lineGrp);
                    _rtn = _dc.GetBFTran_ByRowID(pRt.RowID).FirstOrDefault();
                }
                pMsg = "OK";
                return _rtn;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetBFTranRtn_ByBFRIDResult> GetBFTranRtn_ByBFRID(RollsMary.Data.RequestModels.GetByRowIdRt pRt, ref string pMsg) {
            List<GetBFTranRtn_ByBFRIDResult> _rtnList = null;
            try {
                using (ExpenseDataContext _dc = new ExpenseDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetBFTranRtn_ByBFRID(pRt.RowID).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public string SetBFTran(SetBFTranRt pRt, ref int? pErrCode, ref string pMsg) {
            try {
                using (ExpenseDataContext _dc = new ExpenseDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    if (pRt.pBFTranData.Count == 1 && (pRt.bActionType == 'I' || pRt.bActionType == 'R')) {
                        var pRec = pRt.pBFTranData[0];
                        pRec.wUpdDt = pRt.pBFTranData[0].wCurDateTime = DateTime.UtcNow.AddHours(8);
                        pRec.wPeriodCodeIn = String.IsNullOrWhiteSpace(pRec.wPeriodCodeIn) ? pRec.wCompNo.ToString() + "_" + pRec.wYearMth + "_00" : pRec.wPeriodCodeIn;
                        pRec.wPeriodCodeIn_Process = (pRec.wActionType == "") ? GetNextPeriodCodeIn(pRec.wCompNo, pRec.wYearMth) :
                                                        pRec.wCompNo.ToString() + "_" + pRec.wYearMth + "_00";
                    }
                    string _pXMLStr = Transform.ToXML<GetBFTran_ByRowIDResult>(pRt.pBFTranData).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _dc.SetProcessBFTran(pXML, pRt.bActionType, pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg);
                }
                //pMsg = string.IsNullOrEmpty(pMsg) ? "OK" : pMsg;
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return pMsg;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        private string GetNextPeriodCodeIn(int pCompNo, string pCurYearMth) {
            DateTime _datetime = Convert.ToDateTime(pCurYearMth.Substring(0, 4) + "/" + pCurYearMth.Substring(4, 2) + "/01");
            _datetime = _datetime.AddMonths(1);

            string _periodCodeIn = pCompNo.ToString() + "_" + _datetime.ToString(ConstantString.STR_DATE_YEARMTH) + "_00";
            return _periodCodeIn;
        }

        public List<GetExpenseManagementResult> GetExpenseManagement(RollsMary.Data.RequestModels.OnlyBaseRt pRt, ref string pMsg) {
            List<GetExpenseManagementResult> _rtnList = null;
            try {
                using (ExpenseDataContext _dc = new ExpenseDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetExpenseManagement(pRt.bMainCompNo).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public decimal? GetExpDefault(GetExpDefaultRt pRt, ref string pMsg) {
            decimal? _rtn = 0;
            try {
                using (ExpenseDataContext _dc = new ExpenseDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _dc.GetExpDefault(pRt.pExpTypeCode, pRt.pExpTargetCode, pRt.pExpCode, pRt.pExpSubCode1, ref _rtn);
                }
                pMsg = "OK";
                return _rtn;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                //AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public GetBFTranOutStandingResult GetBFTranOutStanding(GetBFTranOutStandingRt pRt, ref string pMsg) {
            GetBFTranOutStandingResult _rtn = null;
            try {
                using (ExpenseDataContext _dc = new ExpenseDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetBFTranOutStanding(pRt.pCompNo, pRt.pCageCodeIn, pRt.pYearMth, pRt.pAgentCodeIn, pRt.pItemGrp, pRt.pCurrCode, pRt.pPointType).FirstOrDefault();
                }
                pMsg = "OK";
                return _rtn;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }


        public List<GetAgentCardCreditTranResult> GetAgentCardCreditTran(GetAgentCardTranRt pRt, ref string pMsg) {
            List<GetAgentCardCreditTranResult> _rtnList = null;
            try {
                using (ExpenseDataContext _dc = new ExpenseDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetAgentCardCreditTran(pRt.pCardCodeIn, pRt.bPageSize, pRt.bPageNum).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public string SetAgentCardCreditTran(SetAgentCardCreditTranRt pRt, ref int? pErrCode, ref string pMsg) {
            try {
                using (ExpenseDataContext _dc = new ExpenseDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetAgentCardCreditTran_ByCardCodeInResult>(pRt.pAgentCardData).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _dc.SetAgentCardCreditTran(pXML, pRt.bActionType, pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg);
                }

                // pMsg = (pMsg == "" ? "OK" : pMsg);
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";

                    // UO Api
                    foreach (GetAgentCardCreditTran_ByCardCodeInResult _data in pRt.pAgentCardData) {
                        updateUOTempCredit(pRt.bMainCompNo, _data.wCardCodeIn);
                    }
                }

                return pMsg;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public GetAgentCardCreditTran_ByCardCodeInResult GetAgentCardCreditTran_ByCardCodeIn(GetAgentCardTranRt pRt, ref string pMsg) {
            GetAgentCardCreditTran_ByCardCodeInResult _rtn = null;
            try {
                using (ExpenseDataContext _dc = new ExpenseDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetAgentCardCreditTran_ByCardCodeIn(pRt.pCardCodeIn, pRt.pYear, pRt.pMonth).FirstOrDefault();
                }
                pMsg = "OK";
                return _rtn;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetAgentCardCashTranResult> GetAgentCardCashTran(GetAgentCardTranRt pRt, ref string pMsg) {
            List<GetAgentCardCashTranResult> _rtnList = null;
            try {
                using (ExpenseDataContext _dc = new ExpenseDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetAgentCardCashTran(pRt.pCardCodeIn).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public string SetAgentCardCashTran(SetAgentCardCashTranRt pRt, ref int? pErrCode, ref string pMsg) {
            try {
                List<SetAgentCardCashTranResult> _rtn = null;
                using (ExpenseDataContext _dc = new ExpenseDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetAgentCardCashTran_ByRowIDResult>(pRt.pAgentCardData).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _rtn = _dc.SetAgentCardCashTran(pXML, pRt.bActionType, pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();
                }

                // pMsg = (pMsg == "" ? "OK" : pMsg);
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";

                    // UO Api
                    if (pRt.bActionType == 'I')
                        foreach (SetAgentCardCashTranResult _data in _rtn) {
                            InsertCardCashTran(pRt.bMainCompNo, _data.RowID, pRt.bNonceToken);
                        }
                }
                return pMsg;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public GetAgentCardCashTran_ByRowIDResult GetAgentCardCashTran_ByRowId(RollsMary.Data.RequestModels.GetByRowIdRt pRt, ref string pMsg) {
            GetAgentCardCashTran_ByRowIDResult _rtn = null;
            try {
                using (ExpenseDataContext _dc = new ExpenseDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetAgentCardCashTran_ByRowID(pRt.RowID).FirstOrDefault();
                }
                pMsg = "OK";
                return _rtn;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetOutstandingBFExpListByAgent_ExpenseResult> GetOutstandingBFExpListByAgent_Expense(GetOutstandingBFExpListByAgent_ExpenseRt pRt, ref string pMsg) {
            List<GetOutstandingBFExpListByAgent_ExpenseResult> _rtn = null;
            try {
                using (ExpenseDataContext _dc = new ExpenseDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetOutstandingBFExpListByAgent_Expense(pRt.pAgentCodeIn, pRt.pYearMth).ToList();
                }
                pMsg = "OK";
                return _rtn;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        #region ApiLog
        // Sync to BTM Card 
        private string UOBTMAddress() {

            //    = AcsUtils.GetWebConfigValue("UOProtocol") + "://" + AcsUtils.GetWebConfigValue("UOAddress");

            using (ExpenseDataContext _dc = new ExpenseDataContext(connectionString_rpt)) {
                _dc.CommandTimeout = AcsUtils.GetTimeoutTime();

                return _dc.GetSysTable_ByItemCode_Expense("UO_URL").Select(s => s.wValue).FirstOrDefault();
            }
        }


        // Sync to SunCity App
        private string UOAppAddress() {

            //= AcsUtils.GetWebConfigValue("UOAppProtocol") + "://" + AcsUtils.GetWebConfigValue("UOAppAddress");

            using (ExpenseDataContext _dc = new ExpenseDataContext(connectionString_rpt)) {
                _dc.CommandTimeout = AcsUtils.GetTimeoutTime();

                return _dc.GetSysTable_ByItemCode_Expense("UOAPP_URL").Select(s => s.wValue).FirstOrDefault().Trim() ?? "";
            }

        }



        public void UpdateMAgentCard(int? mainCompNo, long pRowID) {
            GetAgentCardForUOApiResult _rtn = null;
            GetAgentForUOApiResult _uoRtn = null;
            using (ExpenseDataContext _dc = new ExpenseDataContext(connectionString)) {
                _dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                _rtn = _dc.GetAgentCardForUOApi(pRowID, "").FirstOrDefault();

                if (_rtn != null) {
                    String _consumption_method = "";
                    if (_rtn.wCreditType == "SOLE")
                        _consumption_method = "D";
                    else if (_rtn.wCreditType == "SHARE")
                        _consumption_method = "S";
                    else
                        _consumption_method = "N";
                    Dictionary<string, string> _dict = new Dictionary<string, string>()
                    {
                        {"system_id","ACSRollex"},
                        {"license_key","42e1b32782cf58bc453499d5177c6c7d"},
                        {"card_no", _rtn.wCardNo},
                        {"pri_card_no", _rtn.wMainCardNo},
                        {"card_type", _rtn.wType},
                        {"first_name", _rtn.wCName_First},
                        {"last_name", _rtn.wCName_Last},
                        {"e_first_name", _rtn.wEName_First},
                        {"e_last_name", _rtn.wEName_Last},
                        {"birthday", (_rtn.wBirthDay!=null) ? _rtn.wBirthDay.Value.ToString(ConstantString.STR_DATE) : ""},
                        {"id_no", _rtn.wIdNo},
                        {"tel_num", _rtn.wTelNo},
                        {"tel_country_code", _rtn.wTelCountryCode},
                        {"agent_code", _rtn.wAgentCode},
                        {"parent_agent_code", _rtn.wMainAgentCode},
                        {"credit", (_rtn.wCreditAmt??0).ToString()},
                        {"consumption_method", _consumption_method},
                        {"casino_id", mainCompNo.ToString()},
                        {"action", "2"}
                    };

                    PostDataToRESTSimple(mainCompNo, _dc, UOBTMAddress() + "/rest/agent_card.php", _dict, "agent_card", _rtn.RowID, false);

                    int? __errorCode = 0;
                    string __errMsg = "";
                    //_dc.WriteApiLog(mainCompNo, "updateMemberCard", "", "", "O", "RollsMary", "", 0, _rtn.RowID, "O", null, "", ref __errorCode, ref __errMsg); -- Cancel CRM2011 Old API 20160323


                    if (_rtn.wType == "3") {
                        if (UOAppAddress() != "") {
                            _uoRtn = _dc.GetAgentForUOApi(_rtn.wAgentCodeIn).FirstOrDefault();
                            if (_uoRtn != null) {
                                _dict = new Dictionary<string, string>()
                                {
                                    {"acsid", _uoRtn.wAgentCodeIn},
                                    {"AgentType", _uoRtn.wType},
                                    {"AgentCode", _uoRtn.wAgentCode},
                                    {"CardNo", _uoRtn.wStatus == 'A' ? _rtn.wCardNo : string.Empty},
                                    {"AgentCName", _uoRtn.wCName},
                                    {"AgentEName", _uoRtn.wEName},
                                    {"Sex", _uoRtn.wSex.ToString()},
                                    {"Nationality", _uoRtn.wNationality},
                                    {"AccountTypeName", ""},
                                    {"BirthDate", _uoRtn.wBirthDate == null? "" : _uoRtn.wBirthDate.Value.ToString(ConstantString.STR_DATE)},
                                    {"Tel", ""},
                                    {"IdCardNo", _uoRtn.wIDNo},
                                    {"IdCardType", _uoRtn.wIDType},
                                    {"ActionType", "U"},
                                    {"Status", _uoRtn.wStatus == 'A' ? "A" : "D"},
                                };

                                PostDataToRESTSimple(mainCompNo, _dc, UOAppAddress() + "CustomerData/CustomerInformation", _dict, "UOAppAgent", _uoRtn.RowId, false);
                            }
                        }
                    }
                }
            }
        }

        public int UpdateAgentCardCredit(int? mainCompNo, string pCardCodeIn) {
            GetAgentCardForUOApiResult _rtn = null;
            using (ExpenseDataContext _dc = new ExpenseDataContext(connectionString)) {
                _dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                _rtn = _dc.GetAgentCardForUOApi(0, pCardCodeIn).FirstOrDefault();

                if (_rtn != null) {

                    Dictionary<string, string> _dict = new Dictionary<string, string>()
                        {
                        {"system_id","ACSRollex"},
                        {"license_key","42e1b32782cf58bc453499d5177c6c7d"},
                        {"card_no", _rtn.wCardNo},
                        {"adj_credit_type", "1"},
                        {"code", "A123456"},
                        {"adj_credit_value", _rtn.wCreditAmt.ToString()}
                    };
                    string _response = PostDataToRESTSimple(mainCompNo, _dc, UOBTMAddress() + "/rest/agent_credit_adj.php", _dict, "agent_credit_adj", _rtn.RowID, false);

                    return 1;
                } else {
                    new ApplicationException("No Active Card");
                    return 0;
                }
            }
        }


        private void updateUOTempCredit(int? mainCompNo, string pCardCodeIn) {
            GetAgentCardForUOApiResult _rtn = null;
            using (ExpenseDataContext _dc = new ExpenseDataContext(connectionString)) {
                _dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                //_rtn = _dc.GetAgentCardByCardNo(pCardCodeIn).FirstOrDefault();
                _rtn = _dc.GetAgentCardForUOApi(0, pCardCodeIn).FirstOrDefault();

                if (_rtn != null) {
                    Dictionary<string, string> _dict = new Dictionary<string, string>()
                {
                    {"system_id","ACSRollex"},
                    {"license_key","42e1b32782cf58bc453499d5177c6c7d"},
                    {"card_no", _rtn.wCardNo},
                    {"adj_credit_type", "2"},
                    {"code", "1020"},
                    {"adj_credit_value", _rtn.wTempCreditAmt.ToString()}
                };
                    PostDataToRESTSimple(mainCompNo, _dc, UOBTMAddress() + "/rest/agent_credit_adj.php", _dict, "agent_credit_adj", _rtn.RowID, false);
                }
            }
        }

        public void InsertCardCashTran(int? mainCompNo, long? pCashTranRowID, string pNonceToken) {
            GetAgentCardForUOApiResult _rtn = null;
            GetAgentCardCashTran_ByRowIDResult _ctRtn = null;
            using (ExpenseDataContext _dc = new ExpenseDataContext(connectionString)) {
                _dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                _ctRtn = _dc.GetAgentCardCashTran_ByRowID(pCashTranRowID).FirstOrDefault();
                _rtn = _dc.GetAgentCardForUOApi(0, _ctRtn.wCardCodeIn).FirstOrDefault();

                if (_rtn != null && _ctRtn != null) {
                    string _txNo = string.Empty;
                    decimal _bal = 0;

                    Dictionary<string, string> _dict = new Dictionary<string, string>()
                    {
                        {"system_id","ACSRollex"},
                        {"license_key","42e1b32782cf58bc453499d5177c6c7d"},
                        {"card_no", _rtn.wCardNo},
                        {"tx_amount", _ctRtn.wCashInAmt.ToString()},
                        {"acsid", _ctRtn.RowID.ToString()}
                    };

                    try {
                        string _res = PostDataToRESTSimple(mainCompNo, _dc, UOBTMAddress() + "/rest/member_cash_deposit.php", _dict, "member_cash_deposit", _ctRtn.RowID);
                        XmlDocument _xml = new XmlDocument();
                        _xml.LoadXml(_res);

                        if (_xml.GetElementsByTagName("ResponseCode").Count == 1) {
                            if (_xml.GetElementsByTagName("ResponseCode").Item(0).InnerText.Equals("1")) {
                                _bal = Convert.ToDecimal(_xml.GetElementsByTagName("Balance").Item(0).InnerText);
                                _txNo = _xml.GetElementsByTagName("TxNo").Item(0).InnerText;
                            }
                        } else {
                            new ApplicationException("API Return Error");
                        }
                    } catch {
                        new ApplicationException("API Return Error");
                    }

                    if (_txNo != string.Empty) {
                        _ctRtn.wTxNo = _txNo;
                        _ctRtn.wBal = _bal;

                        XElement pXML = null;
                        string _pXMLStr = Transform.ToXML<GetAgentCardCashTran_ByRowIDResult>(new List<GetAgentCardCashTran_ByRowIDResult>() { _ctRtn }).InnerXml;
                        pXML = XElement.Parse(_pXMLStr);
                        int? __errorCode = 0;
                        string __errMsg = "";
                        _dc.SetAgentCardCashTran(pXML, 'U', mainCompNo, pNonceToken, ref __errorCode, ref __errMsg).ToList();
                    }
                } else {
                    new ApplicationException("wCardCodeIn missing");
                }
            }
        }


        public List<GetAgentCardApplicationResult> GetAgentCardApplication(GetAgentCardApplicationRt pRt, ref string pMsg) {
            List<GetAgentCardApplicationResult> _rtnList = null;
            try {
                using (ExpenseDataContext _dc = new ExpenseDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetAgentCardApplication(pRt.pAgentCodeIn, pRt.pHolderName, pRt.pStatus, pRt.pApplicationType, pRt.bPageSize, pRt.bPageNum).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public GetAgentCardApplication_ByRowIDResult GetAgentCardApplication_ByRowId(RollsMary.Data.RequestModels.GetByRowIdRt pRt, ref string pMsg) {
            GetAgentCardApplication_ByRowIDResult _rtn = null;
            try {
                using (ExpenseDataContext _dc = new ExpenseDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetAgentCardApplication_ByRowID(pRt.RowID).FirstOrDefault();
                }
                pMsg = "OK";
                return _rtn;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public string SetAgentCardApplication(SetAgentCardApplicationRt pRt, ref int? pErrCode, ref string pMsg) {
            try {
                using (ExpenseDataContext _dc = new ExpenseDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetAgentCardApplication_ByRowIDResult>(pRt.pAgentCardApplicationData).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _dc.SetAgentCardApplication(pXML, pRt.bActionType, pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg);
                }

                // pMsg = (pMsg == "" ? "OK" : pMsg);
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";

                    //foreach (GetAgentCardApplication_ByRowIDResult _data in pRt.pAgentCardApplicationData) {
                    //    if (pRt.pSetCredit) {
                    //        UpdateAgentCardCredit(pRt.bMainCompNo, _data.wCardCodeIn);
                    //    } else {
                    //        UpdateMAgentCard(pRt.bMainCompNo, _data.RowID);
                    //    }
                    //}


                }

                return pMsg;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public string PostDataToRESTSimple(int? pCompMainNo, ExpenseDataContext _dc, string endPoint, Dictionary<string, string> paramters, string pApiName = "", Int64? pReferRID = null, bool? pIsNow = true
            , DateTime? pActionDt = null, string pApiLogType = "") {
            //SKIP API TO VLine first
            if (pApiName.StartsWith("v")) return "";

            string _responseStr = string.Empty;
            var populatedEndPoint = CreateFormattedPostRequest(paramters);
            byte[] bytes = Encoding.UTF8.GetBytes(populatedEndPoint);
            int _timeout = 5000;
            string _isLive = "";

            int.TryParse(AcsUtils.GetWebConfigValue("smsTimeOut"), out _timeout);
            _isLive = AcsUtils.GetWebConfigValue("IsLive");

            if ((pIsNow ?? false) && _isLive == "Y") {
                try {
                    HttpWebRequest _request = CreateWebRequest(endPoint, bytes.Length);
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
            int? __errorCode = 0;
            string __errMsg = "";
            _dc.WriteApiLog(pCompMainNo, pApiName, endPoint, populatedEndPoint.ToString(), "O", "RollsMary", String.Empty, 0, pReferRID, ((pIsNow ?? false) || _isLive != "Y") ? "C" : "O", pActionDt, pApiLogType, ref __errorCode, ref __errMsg);
            return _responseStr;
        }

        private string CreateFormattedPostRequest(ICollection<KeyValuePair<string, string>> values) {
            var paramterBuilder = new StringBuilder();
            var counter = 0;
            foreach (var value in values) {
                paramterBuilder.AppendFormat("{0}={1}", value.Key, HttpUtility.UrlEncode(value.Value, Encoding.UTF8));

                if (counter != values.Count - 1) {
                    paramterBuilder.Append("&");
                }

                counter++;
            }

            return paramterBuilder.ToString();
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
        #endregion
    }
}