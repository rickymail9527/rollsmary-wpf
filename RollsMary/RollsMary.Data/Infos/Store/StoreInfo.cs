using AcsFabric.Data.Helper;
using Newtonsoft.Json;
using RollsMary.Data.Api.RequestModels;
using RollsMary.Data.Api.ResponseModels;
using RollsMary.Data.DataContext.StoreContext;
using RollsMary.Data.RequestModels.Store;
using RollsMary.Share;
using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Xml.Linq;

namespace RollsMary.Data.Infos.Store {

    public class StoreInfo {
        private string connectionString = RollsMary.Data.Properties.Settings.Default.RollsMaryConnectionString;
        private string SUNERPConnectionString = RollsMary.Data.Properties.Settings.Default.SUNERPConnectionString;
        public List<GetChipTranResult> GetChipTran(GetChipTranRt pRt, ref string pMsg) {
            List<GetChipTranResult> _rtnList = null;
            try {
                using (StoreDataContext _dc = new StoreDataContext(connectionString)) {
                    _rtnList = _dc.GetChipTran(pRt.pAgentCodeIn, pRt.pAgentCName, pRt.pLineGrp, pRt.pLocation, pRt.pLocationGrp, pRt.pCompNo, pRt.bCageCodeIn, pRt.pCurrCode, pRt.pFmDate, pRt.pToDate, pRt.pType, pRt.pTranType, pRt.pStatus, pRt.pDepositor, pRt.pIsInternal, pRt.pIsForeignGrp, pRt.pIsShowBPlay_B, pRt.bSort, pRt.bPageNum, pRt.bPageSize, pRt.pIsSysTran).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetAgentChipsByCageResult> GetAgentChipsByCage(GetAgentChipsByCageRt pRt, ref string pMsg) {
            List<GetAgentChipsByCageResult> _rtnList = null;
            try {
                using (StoreDataContext _dc = new StoreDataContext(connectionString)) {
                    _rtnList = _dc.GetAgentChipsByCage(pRt.pAgentCodeIn, pRt.pLocationGrp, pRt.pCurrCode, pRt.puserRid.ToString()).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetIOUOutstandingByAgentResult> GetIOUOutstandingByAgent(GetIOUOutstandingByAgentRt pRt, ref string pMsg) {
            List<GetIOUOutstandingByAgentResult> _rtnList = null;
            try {
                using (StoreDataContext _dc = new StoreDataContext(connectionString)) {
                    _rtnList = _dc.GetIOUOutstandingByAgent(pRt.pAgentCodeIn, pRt.pCompNo, pRt.pLocationGrp, pRt.pLineGrp, pRt.pCurrCode, pRt.pShowSubsidiary).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetIOUOutstandingByAgent_IOUStoreResult> GetIOUOutstandingByAgent_IOUStore(GetIOUOutstandingByAgentRt pRt, ref string pMsg) {
            List<GetIOUOutstandingByAgent_IOUStoreResult> _rtnList = null;
            try {
                using (StoreDataContext _dc = new StoreDataContext(connectionString)) {
                    _rtnList = _dc.GetIOUOutstandingByAgent_IOUStore(pRt.pAgentCodeIn, pRt.pCompNo, pRt.bCageCodeIn, pRt.pLocationGrp, pRt.pLineGrp, pRt.pCurrCode).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetChipIIOURefNo_ByAgentResult> GetChipIIOURefNo_ByAgent(GetChipIIOURefNo_ByAgentRt pRt, ref string pMsg) {
            List<GetChipIIOURefNo_ByAgentResult> _rtnList = null;
            try {
                using (StoreDataContext _dc = new StoreDataContext(connectionString)) {
                    _rtnList = _dc.GetChipIIOURefNo_ByAgent(pRt.pAgentCodeIn, pRt.pCurrCode, pRt.pLocationGrp).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetChipIIOURefNo_ByAgentAllResult> GetChipIIOURefNo_ByAgentAll(GetChipIIOURefNo_ByAgentRt pRt, ref string pMsg) {
            List<GetChipIIOURefNo_ByAgentAllResult> _rtnList = null;
            try {
                using (StoreDataContext _dc = new StoreDataContext(connectionString)) {
                    _rtnList = _dc.GetChipIIOURefNo_ByAgentAll(pRt.pAgentCodeIn, pRt.pCurrCode, pRt.pLocationGrp).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCapitalTran_StoreResult> GetCapitalTran_Store(GetCapitalTran_StoreRt pRt, ref string pMsg) {
            List<GetCapitalTran_StoreResult> _rtnList = null;
            try {
                using (StoreDataContext _dc = new StoreDataContext(connectionString)) {
                    _rtnList = _dc.GetCapitalTran_Store(pRt.pAgentCodeIn, pRt.pAgentCName, pRt.pLineGrp, pRt.pType, pRt.pStatus, pRt.pTranType, pRt.pRefNo,
                                                        pRt.pCompNo, pRt.bCageCodeIn, pRt.pCurrCode, pRt.pLocation, pRt.pLocationGrp, pRt.pFmDate, pRt.pToDate,
                                                        pRt.pShowStoreOutstanding, (short)pRt.pDayIssueInterest, pRt.pIOUTType, pRt.pIOURefNo, pRt.pDept, pRt.pEstUnHoldDate , pRt.bSort, pRt.bPageNum, pRt.bPageSize).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }
        public GetCapitalTran_Store_RowIDResult GetCapitalTran_Store_RowID(RollsMary.Data.RequestModels.GetByRowIdRt pRt, ref string pMsg) {
            GetCapitalTran_Store_RowIDResult _rtn = null;
            try {
                using (StoreDataContext _dc = new StoreDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetCapitalTran_Store_RowID(pRt.RowID).FirstOrDefault();
                }
                pMsg = "OK";
                return _rtn;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public GetCapitalTran_Store_RefNoResult GetCapitalTran_Store_RefNo(GetCapitalTran_Store_RefNoRt pRt, ref string pMsg) {
            GetCapitalTran_Store_RefNoResult _rtn = null;
            try {
                using (StoreDataContext _dc = new StoreDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetCapitalTran_Store_RefNo(pRt.pRowID, pRt.pRefNo, pRt.pTranType).FirstOrDefault();
                }
                pMsg = "OK";
                return _rtn;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetMonthlyInterestWorkListResult> GetMonthlyInterestWorkList(GetMonthlyInterestWorkListRt pRt, ref string pMsg) {
            List<GetMonthlyInterestWorkListResult> _rtnList = null;
            try {
                using (StoreDataContext _dc = new StoreDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetMonthlyInterestWorkList(pRt.pCompNo, pRt.bCageCodeIn, pRt.pLocationGrp, pRt.pDate, pRt.pStatus, pRt.pAction, pRt.pLineGrp, pRt.pAgentCodeIn, pRt.bPageSize, pRt.bPageNum).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetMonthlyInterestWorkPartialPointListResult> GetMonthlyInterestWorkPartialPointList(GetMonthlyInterestWorkPartialPointListRt pRt, ref string pMsg) {
            List<GetMonthlyInterestWorkPartialPointListResult> _rtnList = null;
            try {
                using (StoreDataContext _dc = new StoreDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetMonthlyInterestWorkPartialPointList(pRt.pCompNo, pRt.bCageCodeIn, pRt.pLocationGrp, pRt.pYearMth, pRt.pStatus, pRt.pAction, pRt.pLineGrp, pRt.pAgentCodeIn, pRt.bPageSize, pRt.bPageNum).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<SetProcessMonthlyInterestResult> SetProcessMonthlyInterest(SetProcessMonthlyInterestRt pRt, ref int? pErrCode, ref string pMsg) {
            List<SetProcessMonthlyInterestResult> _rtn = new List<SetProcessMonthlyInterestResult>();
            try {
                using (StoreDataContext _dc = new StoreDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    XElement pXMLToQueue = null;

                    string _pXMLStr = Transform.ToXML<GetMonthlyInterestResult>(pRt.pData).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);

                    var _setQueue = false;

                    // perpare data for queue param
                    foreach (var _r in pRt.pData) {
                        if (_r.wStatus == 'P') {
                            _r.wStatus = 'S';
                            _setQueue = true;
                        }
                    }

                    var _guid = "";

                    _rtn = _dc.SetProcessMonthlyInterest(
                        pXML,
                        pRt.pCageCodeIn,
                        pRt.pCompNo,
                        pRt.pInputDate,
                        pRt.pInputShift,
                        pRt.pPeriodCodeIn,
                        pRt.pCounter,
                        pRt.pLineGrp,
                        pRt.pIsMonthlySendInterest,
                        pRt.bActionType, pRt.bMainCompNo, pRt.bMainCageCodeIn, pRt.bMainCounter, pRt.bNonceToken, ref _guid, ref pErrCode, ref pMsg).ToList();

                    if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                        pMsg = "OK";

                        if (_setQueue == true) {
                            foreach (var _r in pRt.pData) {
                                _r.RowID = _rtn.FirstOrDefault().RowID ?? -1;
                            }

                            // xml for queue
                            string _pXMLToQueueStr = Transform.ToXML<GetMonthlyInterestResult>(pRt.pData).InnerXml;
                            pXMLToQueue = XElement.Parse(_pXMLToQueueStr);

                            _dc.SetQueProcsMonthlyInt(
                                    pXMLToQueue,
                                    pRt.pCageCodeIn,
                                    pRt.pCompNo,
                                    pRt.pInputDate,
                                    pRt.pInputShift,
                                    pRt.pPeriodCodeIn,
                                    pRt.pCounter,
                                    pRt.pLineGrp,
                                    pRt.pIsMonthlySendInterest,
                                    pRt.bActionType,
                                    pRt.bMainCompNo,
                                    pRt.bMainCageCodeIn,
                                    pRt.bMainCounter,
                                    pRt.bNonceToken,
                                    ref pErrCode,
                                    ref pMsg
                            );
                        }
                    }
                }

                //pMsg = string.IsNullOrEmpty(pMsg) ? "OK" : pMsg;

                return _rtn;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetIOU_OSListResult> GetIOU_OSList(GetIOU_OSListRt pRt, ref string pMsg) {
            List<GetIOU_OSListResult> _rtnList = null;
            try {
                using (StoreDataContext _dc = new StoreDataContext(connectionString)) {
                    _rtnList = _dc.GetIOU_OSList(pRt.pCompNo, pRt.bCageCodeIn, pRt.pAgentCodeIn, pRt.pDnAgentCodeIn, pRt.pIncludeSpecial, pRt.pIsExpire, pRt.pWithRefNo, pRt.pMType, pRt.pLocationGrp).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public GetChipTran_RowIDResult GetChipTran_RowID(RollsMary.Data.RequestModels.GetByRowIdRt pRt, ref string pMsg) {
            GetChipTran_RowIDResult _rtn = null;
            try {
                using (StoreDataContext _dc = new StoreDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetChipTran_RowID(pRt.RowID).FirstOrDefault();
                }
                pMsg = "OK";
                return _rtn;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public GetChipTran_RefNoResult GetChipTran_RefNo(GetChipTran_RefNoRt pRt, ref string pMsg) {
            GetChipTran_RefNoResult _rtn = null;
            try {
                using (StoreDataContext _dc = new StoreDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetChipTran_RefNo(pRt.pRowID, pRt.pRefNo, pRt.pTranType).FirstOrDefault();
                }
                pMsg = "OK";
                return _rtn;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public int GetChipTranWithSameRefNo(GetChipTranWithSameRefNoRt pRt, ref string pMsg) {
            int _rtnRecordCount = 0;
            try {
                using (StoreDataContext _dc = new StoreDataContext(connectionString)) {
                    _rtnRecordCount = _dc.GetChipTranWithSameRefNo(pRt.pRowID, pRt.pRefNo).FirstOrDefault().wRecordCount ?? 0;
                }
                pMsg = "OK";
                return _rtnRecordCount;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetAgentAuthByCodeInResult> GetAgentAuthByCodeIn(GetAgentAuthByCodeInRt pRt, ref string pMsg) {
            List<GetAgentAuthByCodeInResult> _rtnList = new List<GetAgentAuthByCodeInResult>();
            try {
                using (StoreDataContext _dc = new StoreDataContext(connectionString)) {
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

        //GetIOUTran_ByRowID
        public GetIOUTran_ByRowID_StoreResult GetIOUTran_ByRowID_Store(GetIOUTran_ByRowID_StoreRt pRt, ref string pMsg) {
            GetIOUTran_ByRowID_StoreResult _rtn = null;
            try {
                using (StoreDataContext _dc = new StoreDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetIOUTran_ByRowID_Store(pRt.pRowID, pRt.pRefNo).FirstOrDefault();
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

        public List<GetChipTran_BySearchResult> GetChipTran_BySearch(GetChipTran_BySearchRt pRt, ref string pMsg) {
            List<GetChipTran_BySearchResult> _rtn = new List<GetChipTran_BySearchResult>();
            try {
                using (StoreDataContext _dc = new StoreDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetChipTran_BySearch(pRt.pRefNo, pRt.pAgentCode, pRt.pAgentCName, pRt.pAgentEName, pRt.pLineGrp, pRt.bPageNum, pRt.bPageSize).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetChipTran_BySearch", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public List<GetCapitalTranWithSameRefNoResult> GetCapitalTranWithSameRefNo(GetCapitalTranWithSameRefNoRt pRt, ref string pMsg) {
            List<GetCapitalTranWithSameRefNoResult> _rtnList = new List<GetCapitalTranWithSameRefNoResult>();

            try {
                using (StoreDataContext _dc = new StoreDataContext(connectionString)) {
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

        public List<GetCapitalTran_ByAgent_HoldResult> GetCapitalTran_ByAgent_Hold(GetCapitalTranRt pRt, ref string pMsg) {
            List<GetCapitalTran_ByAgent_HoldResult> _rtnList = null;
            try {
                using (StoreDataContext _dc = new StoreDataContext(connectionString)) {
                    _rtnList = _dc.GetCapitalTran_ByAgent_Hold(pRt.pAgentCodeIn, pRt.pLocationGrp, pRt.pCurrCode).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCapitalTran_ByAgent_MthResult> GetCapitalTran_ByAgent_Mth(GetCapitalTranRt pRt, ref string pMsg) {
            List<GetCapitalTran_ByAgent_MthResult> _rtnList = null;
            try {
                using (StoreDataContext _dc = new StoreDataContext(connectionString)) {
                    _rtnList = _dc.GetCapitalTran_ByAgent_Mth(pRt.pAgentCodeIn, pRt.pLocationGrp, pRt.pCurrCode).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCapitalTran_ByAgent_StoreResult> GetCapitalTran_ByAgent_Store(GetCapitalTranRt pRt, ref string pMsg) {
            List<GetCapitalTran_ByAgent_StoreResult> _rtnList = null;
            try {
                using (StoreDataContext _dc = new StoreDataContext(connectionString)) {
                    _rtnList = _dc.GetCapitalTran_ByAgent_Store(pRt.pAgentCodeIn, pRt.pLocationGrp, pRt.pCurrCode).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetIOUAllowFreeze_ByAgentResult> GetIOUAllowFreeze_ByAgent(GetCapitalTranRt pRt, ref string pMsg) {
            List<GetIOUAllowFreeze_ByAgentResult> _rtnList = null;
            try {
                using (StoreDataContext _dc = new StoreDataContext(connectionString)) {
                    _rtnList = _dc.GetIOUAllowFreeze_ByAgent(pRt.pAgentCodeIn, pRt.pLocationGrp, pRt.pCurrCode, pRt.pSubsidiary).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCapitalTran_ByAgent_FreezeResult> GetCapitalTran_ByAgent_Freeze(GetCapitalTranRt pRt, ref string pMsg) {
            List<GetCapitalTran_ByAgent_FreezeResult> _rtnList = null;
            try {
                using (StoreDataContext _dc = new StoreDataContext(connectionString)) {
                    _rtnList = _dc.GetCapitalTran_ByAgent_Freeze(pRt.pAgentCodeIn, pRt.pCurrCode).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCapitalTran_ByAgent_GroupMResult> GetCapitalTran_ByAgent_GroupM(GetCapitalTranRt pRt, ref string pMsg) {
            List<GetCapitalTran_ByAgent_GroupMResult> _rtnList = null;
            try {
                using (StoreDataContext _dc = new StoreDataContext(connectionString)) {
                    _rtnList = _dc.GetCapitalTran_ByAgent_GroupM(pRt.pAgentCodeIn, pRt.pLocationGrp, pRt.pCurrCode).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetAgentHoldAmount_ByCurrCodeResult> GetAgentHoldAmount_ByCurrCode(GetAgentChipsByCageRt pRt, ref string pMsg) {
            List<GetAgentHoldAmount_ByCurrCodeResult> _rtnList = null;
            try {
                using (StoreDataContext _dc = new StoreDataContext(connectionString)) {
                    _rtnList = _dc.GetAgentHoldAmount_ByCurrCode(pRt.pAgentCodeIn, pRt.pCurrCode).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public GetIOUTran_RptAustResult GetIOUTran_RptAust(GetIOUTran_RptAustRt pRt) {
            GetIOUTran_RptAustResult _result = new GetIOUTran_RptAustResult();
            try {
                using (StoreDataContext _dc = new StoreDataContext(connectionString)) {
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

        public GetPrintData_IOUTranResult GetPrintData_IOUTran(GetPrintData_IOUTranRt pRt, ref string pMsg) {
            GetPrintData_IOUTranResult _rtn = new GetPrintData_IOUTranResult();
            try {
                using (StoreDataContext _dc = new StoreDataContext(connectionString)) {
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

        public List<GetCreditTranCapitalAmtResult> GetCreditTranCapitalAmt(GetCreditTranCapitalAmtRt pRt, ref string pMsg) {
            List<GetCreditTranCapitalAmtResult> _rtnList = null;
            try {
                using (StoreDataContext _dc = new StoreDataContext(connectionString)) {
                    _rtnList = _dc.GetCreditTranCapitalAmt(pRt.pAgentCodeIn, pRt.pCurrCode, pRt.pStatus).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<SetChipTranDtlTelebetResult> SetChipTranDtlTelebet(SetChipTranDtlTelebetRt pRt, ref int? pErrCode, ref string pMsg) {
            List<SetChipTranDtlTelebetResult> _rtn = new List<SetChipTranDtlTelebetResult>();
            try {
                using (StoreDataContext _dc = new StoreDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetChipTranDtlTelebetResult>(pRt.pData).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    //throw new NotImplementedException();

                    _rtn = _dc.SetChipTranDtlTelebet(
                        pXML,
                        pRt.bMainCompNo,
                        ref pErrCode,
                        ref pMsg).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }

                return _rtn;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetChipTranMapping_ByAgentResult> GetChipTranMapping_ByAgent(GetChipTranMapping_ByAgentRt pRt, ref string pMsg) {
            List<GetChipTranMapping_ByAgentResult> _rtnList = null;
            try {
                using (StoreDataContext _dc = new StoreDataContext(connectionString)) {
                    _rtnList = _dc.GetChipTranMapping_ByAgent(pRt.pAgentCodeIn, pRt.pCurrCode, pRt.pType).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetChipTranMapping_ByAgent", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetChipTranMapping_ByChipTranRIDResult> GetChipTranMapping_ByChipTranRID(GetChipTranMapping_ByChipTranRIDRt pRt, ref string pMsg) {
            List<GetChipTranMapping_ByChipTranRIDResult> _rtnList = null;
            try {
                using (StoreDataContext _dc = new StoreDataContext(connectionString)) {
                    _rtnList = _dc.GetChipTranMapping_ByChipTranRID(pRt.pChipTranRID, pRt.pType).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetChipTranMapping_ByChipTranRID", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public GetGroupMarkerInfo_ByAgentResult GetGroupMarkerInfo_ByAgent(GetGroupMarkerInfo_ByAgentRt pRt, ref string pMsg) {
            GetGroupMarkerInfo_ByAgentResult _rtn = null;
            try {
                using (StoreDataContext _dc = new StoreDataContext(connectionString)) {
                    _rtn = _dc.GetGroupMarkerInfo_ByAgent(pRt.pAgentCodeIn, pRt.pCompNo, pRt.pYearMth).FirstOrDefault();
                }
                pMsg = "OK";
                return _rtn;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetRollTranForGroupMarkerInfoResult> GetRollTranForGroupMarkerInfo(GetRollTranForGroupMarkerInfoRt pRt, ref string pMsg) {
            List<GetRollTranForGroupMarkerInfoResult> _rtnList = null;
            try {
                using (StoreDataContext _dc = new StoreDataContext(connectionString)) {
                    _rtnList = _dc.GetRollTranForGroupMarkerInfo(pRt.pAgentCodeIn, pRt.pCompNo).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetWinLossDtlForGroupMarkerInfoResult> GetWinLossDtlForGroupMarkerInfo(GetWinLossDtlForGroupMarkerInfoRt pRt, ref string pMsg) {
            List<GetWinLossDtlForGroupMarkerInfoResult> _rtnList = null;
            try {
                using (StoreDataContext _dc = new StoreDataContext(connectionString)) {
                    _rtnList = _dc.GetWinLossDtlForGroupMarkerInfo(pRt.pAgentCodeIn, pRt.pYearMth).ToList();
                }
                pMsg = "OK";
                return _rtnList;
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
                using (StoreDataContext _dc = new StoreDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    List<GetPropsChipTran_StoreResult> _lst = new List<GetPropsChipTran_StoreResult>();
                    _lst.Add(pRt.pData);

                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetPropsChipTran_StoreResult>(_lst).InnerXml;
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

        public List<GetTelebetTranDtlResult> GetTelebetTranDtl(GetTelebetTranDtlRt pRt, ref string pMsg) {

            List<GetTelebetTranDtlResult> _rtnList = null;
            try {
                using (StoreDataContext _dc = new StoreDataContext(connectionString)) {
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
                using (StoreDataContext _dc = new StoreDataContext(connectionString)) {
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

        public List<GetTelebetTranInfo_StoreResult> GetTelebetTranInfo_Store(GetTelebetTranInfo_StoreRt pRt, ref string pMsg) {

            List<GetTelebetTranInfo_StoreResult> _rtnList = null;
            try {
                using (StoreDataContext _dc = new StoreDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetTelebetTranInfo_Store(pRt.pCustomerRID, pRt.pCompNo, pRt.pCageCodeIn, pRt.pTelebetTranDtlRid).ToList();
                    pMsg = "OK";
                }
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetTelebetTranLst", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetTelebetTranLstResult> GetTelebetTranLst(GetTelebetTranLstRt pRt, ref string pMsg) {

            List<GetTelebetTranLstResult> _rtnList = null;
            try {
                using (StoreDataContext _dc = new StoreDataContext(connectionString)) {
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

        public long SetTelebetTran(SetTelebetTranRt pRt, ref int? pErrCode, ref string pMsg) {
            long? _rtnRowId = null;

            if (pRt == null || pRt.pData == null) {
                throw new Exception(Share.Resources.Lang.global_msgInvalidInputData);
            }

            try {
                using (StoreDataContext _dc = new StoreDataContext(connectionString)) {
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

        public SCMv2APIRespModel CallPreFundInComplete(GetTelebetTranInfo_StoreResult pData, long pTelebetTranDtlRid) {
            SCMv2APIRespModel _rtn = new SCMv2APIRespModel();
            XElement _dataXML = new XElement("X", "X");
            Dictionary<string, string> _dict = new Dictionary<string, string>();
            List<GetTelebetCompSet_StoreResult> _telebetCompSetList = new List<GetTelebetCompSet_StoreResult>();
            string _res = string.Empty;
            string _syncURL = string.Empty;
            string _zoneCd = string.Empty;

            using (StoreDataContext _dc = new StoreDataContext(connectionString)) {
                _syncURL = _dc.GetSysTable().Where(w => w.wItemCode == "Telebet_API_URL").Select(s => s.wValue).FirstOrDefault();
                _telebetCompSetList = _dc.GetTelebetCompSet_Store(pData.wCompNo, pData.wCageCodeIn, "").ToList();
                if (_telebetCompSetList.Any()) {
                    _zoneCd = _telebetCompSetList.Select(s => s.wZoneCD).FirstOrDefault() ?? "";
                }

                _syncURL += "/api/V2/Rollex/PreFundInComplete";

                try {
                    _dict.Add("memberUserId", pData.wCustomerID);
                    _dict.Add("memberUserDesc", pData.wCustCName);
                    _dict.Add("zoneCd", _zoneCd);
                    _dict.Add("rollexFundIOLongRowId", pTelebetTranDtlRid.ToString());
                    _dict.Add("memberSessionId", pData.wSessionID.ToString());
                    _dict.Add("rollingCreditAmt", pData.wAmount.ToString());
                    _dict.Add("rollingNRefCreditAmt", "0");
                    _dict.Add("currCode", pData.wCurrCode);
                    _dict.Add("chipCd", pData.wChipCode);
                    _dict.Add("customerRid", pData.wCustomerRid.ToString());
                    _dict.Add("agentLoginId", pData.wAgentCode_Old);
                    _dict.Add("agentCodeIn", pData.wAgentCodeIn);
                    //_dict.Add("rollTypeCD", pData.wRollTypeCode);

                    _res = Utils.PostDataToREST_SCMV2(_syncURL, Utils.CreateFormattedPostRequest(_dict));
                } catch (Exception ex) {
                    AcsUtils.WriteEvtLog("PreFundInComplete", ex);
                }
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

                int? __errorCode = 0;
                string __errMsg = "";
                _dc.WriteApiLog(99, "PreFundInComplete", _syncURL, Utils.CreateFormattedPostRequest(_dict), "O", "RollsMary", _res, 0, pTelebetTranDtlRid, "C", DateTime.UtcNow.AddHours(8), "", ref __errorCode, ref __errMsg);
                //WriteApiLog(99, "PreFundIn", _syncURL, CreateFormattedPostRequest(_dict), "O", "Rollex", _res, pRowID, "C");
                return _rtn;
            }
        }

        public SCMv2APIRespModel CallPreFundInUpdate(long pTelebetTranDtlRowID) {
            SCMv2APIRespModel _rtn = new SCMv2APIRespModel();
            Dictionary<string, string> _dict = new Dictionary<string, string>();
            GetTelebetTranDtl_ByRowIDResult _telebetTranDtl = new GetTelebetTranDtl_ByRowIDResult();
            string _res = string.Empty;
            string _syncURL = string.Empty;
            string _zoneCd = string.Empty;

            using (StoreDataContext _dc = new StoreDataContext(connectionString)) {
                _syncURL = _dc.GetSysTable().Where(w => w.wItemCode == "Telebet_API_URL").Select(s => s.wValue).FirstOrDefault();
                _telebetTranDtl = _dc.GetTelebetTranDtl_ByRowID(pTelebetTranDtlRowID).FirstOrDefault();
                if (_telebetTranDtl != null) {

                    _syncURL += "/api/V2/Rollex/PreFundInCompleteUpdate";

                    try {
                        _dict.Add("memberSessionId", _telebetTranDtl.wSessionID.ToString());
                        _dict.Add("rollexFundIOLongRowId", _telebetTranDtl.RowID.ToString());
                        _dict.Add("rollingCreditAmt", _telebetTranDtl.wAmount.ToString());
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

        public SCMv2APIRespModel CallPreFundInComplete_EasyBet(long pTelebetTranDtlRowID, GetTelebetTranLstResult pTelebetTran) {
            SCMv2APIRespModel _rtn = new SCMv2APIRespModel();
            Dictionary<string, string> _dict = new Dictionary<string, string>();
            GetTelebetTranDtl_ByRowIDResult _telebetTranDtl = new GetTelebetTranDtl_ByRowIDResult();
            List<GetTelebetCompSet_TelebetResult> _telebetCompSetList = new List<GetTelebetCompSet_TelebetResult>();
            GetTelebetTranInfo_StoreResult _telebetTranInfo = new GetTelebetTranInfo_StoreResult();

            string _res = string.Empty;
            string _syncURL = string.Empty;
            string _zoneCd = string.Empty;

            using (StoreDataContext _dc = new StoreDataContext(connectionString)) {
                _syncURL = _dc.GetSysTable().Where(w => w.wItemCode == "Telebet_API_URL").Select(s => s.wValue).FirstOrDefault();
                _telebetTranDtl = _dc.GetTelebetTranDtl_ByRowID(pTelebetTranDtlRowID).FirstOrDefault();
                _telebetTranInfo = _dc.GetTelebetTranInfo_Store(pTelebetTran.wCustomerRid, pTelebetTran.wCompNo, pTelebetTran.wCageCodeIn, pTelebetTranDtlRowID).FirstOrDefault();

                _telebetCompSetList = _dc.GetTelebetCompSet_Telebet(_telebetTranDtl.wCompNo, _telebetTranDtl.wCageCodeIn, "").ToList();
                if (_telebetCompSetList.Any()) {
                    _zoneCd = _telebetCompSetList.Select(s => s.wZoneCD).FirstOrDefault() ?? "";
                }

                if (_telebetTranDtl != null) {

                    _syncURL += "/api/V2/Rollex/PreFundInComplete";

                    try {
                        _dict.Add("memberUserId", _telebetTranInfo.wCustomerID);
                        _dict.Add("memberUserDesc", _telebetTranInfo.wCustCName);
                        _dict.Add("zoneCd", _zoneCd);
                        _dict.Add("rollexFundIOLongRowId", pTelebetTranDtlRowID.ToString());
                        _dict.Add("memberSessionId", _telebetTranInfo.wSessionID.ToString());
                        _dict.Add("rollingCreditAmt", _telebetTranDtl.wAmount.ToString());
                        _dict.Add("currCode", _telebetTranInfo.wCurrCode);
                        _dict.Add("chipCd", _telebetTranInfo.wChipCode);
                        _dict.Add("openBal_S", _telebetTranDtl.wAmount_S.ToString());
                        _dict.Add("openBal_MI", _telebetTranDtl.wAmount_MI.ToString());
                        _dict.Add("openBal_C", _telebetTranDtl.wAmount_C.ToString());
                        _dict.Add("openBal_I", _telebetTranDtl.wAmount_I.ToString());
                        _dict.Add("openBal_CI", _telebetTranDtl.wAmount_CI.ToString());
                        _dict.Add("telbBPlayRatio", _telebetTranDtl.wTelbBPlayRatio.ToString());
                        _dict.Add("bPlayRatio", _telebetTranDtl.wBPlayRatio.ToString());
                        _dict.Add("bPlayRatioHold", _telebetTranDtl.wBPlayRatioHold.ToString());
                        _dict.Add("customerRid", _telebetTranInfo.wCustomerRid.ToString());
                        _dict.Add("agentLoginId", _telebetTranInfo.wAgentCode_Old);
                        _dict.Add("agentCodeIn", _telebetTranInfo.wAgentCodeIn);

                        _res = Utils.PostDataToREST_SCMV2(_syncURL, Utils.CreateFormattedPostRequest(_dict));
                    } catch (Exception ex) {
                        AcsUtils.WriteEvtLog("PreFundInUpdate", ex);
                    }
                }
                if (!_res.StartsWith("{\"errCd\"")) {
                    SCMv2APIRespModel _resObj = JsonConvert.DeserializeObject<SCMv2APIRespModel>(_res);
                    if (_resObj != null) {
                        _rtn = _resObj;
                        _rtn.errCd = _resObj.errCd;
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

        public List<SetBatchMonthlyInterestResult> SetBatchMonthlyInterest(SetProcessMonthlyInterestRt pRt, ref int? pErrCode, ref string pMsg) {
            List<SetBatchMonthlyInterestResult> _rtnList = null;

            try {
                using (StoreDataContext _dc = new StoreDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;

                    string _pXMLStr = Transform.ToXML(pRt.pData).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);

                    _rtnList = _dc.SetBatchMonthlyInterest(
                        pXML,
                        pRt.pCageCodeIn,
                        pRt.pCompNo,
                        pRt.pInputDate,
                        pRt.pInputShift,
                        pRt.pPeriodCodeIn,
                        pRt.pCounter,
                        pRt.pLineGrp,
                        pRt.pIsMonthlySendInterest,
                        pRt.bMainCompNo,
                        pRt.bMainCageCodeIn,
                        pRt.bMainCounter,
                        pRt.bNonceToken,
                        ref pErrCode,
                        ref pMsg
                    ).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetBatchMonthlyInterest", _ex);
                throw new Exception(_ex.Message);
            }
        }


        public List<SetChipTranMappingResult> SetChipTranMapping(SetChipTranMappingRt pRt, ref int? pErrCode, ref string pMsg) {
            List<SetChipTranMappingResult> _rtn = new List<SetChipTranMappingResult>();
            try {
                using (StoreDataContext _dc = new StoreDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<ChipTranMappingDtl>(pRt.pData).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    //throw new NotImplementedException();

                    _rtn = _dc.SetChipTranMapping(pXML, pRt.bMainCompNo, pRt.bToken, 'Y', ref pErrCode, ref pMsg).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }

                return _rtn;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public long SetProcessTelebetAgentWalletTran(SetProcessTelebetAgentWalletTranRt pRt, ref int? pErrCode, ref string pMsg) {
            long? _rtnRowId = null;
            SetProcessTelebetAgentWalletTranResult _rst = new SetProcessTelebetAgentWalletTranResult();
            if (pRt == null || pRt.pData == null) {
                throw new Exception(Share.Resources.Lang.global_msgInvalidInputData);
            }
            if (pRt.pData != null && pRt.pData.Count() > 0) {
                pRt.pData.Where(r => string.IsNullOrEmpty(r.wCageCodeIn)).ToList().ForEach(r => r.wCageCodeIn = pRt.bCageCodeIn);
            }

            try {
                using (StoreDataContext _dc = new StoreDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetTelebetAgentWalletTranByRowIDResult>(pRt.pData).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _rst = _dc.SetProcessTelebetAgentWalletTran(pXML, pRt.bMainCompNo, 0, pRt.bNonceToken, 'Y', ref pErrCode, ref pMsg).FirstOrDefault();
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

        public List<GetTelebetAgentWalletTranByRowIDResult> GetTelebetAgentWalletTranByRowID(GetTelebetAgentWalletTranByRowIDRt pRt, ref string pMsg) {

            List<GetTelebetAgentWalletTranByRowIDResult> _rtnList = null;
            try {
                using (StoreDataContext _dc = new StoreDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetTelebetAgentWalletTranByRowID(pRt.pRowID).ToList();
                    pMsg = "OK";
                }
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetTelebetAgentWalletTranByRowID", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetIVRActionVerifyRequestDtlByRid_StoreResult> GetIVRActionVerifyRequestDtlByRid_Store(GetIVRActionVerifyRequestDtlByRid_StoreRt pRt, ref string pMsg) {

            List<GetIVRActionVerifyRequestDtlByRid_StoreResult> _rtnList = null;
            try {
                using (StoreDataContext _dc = new StoreDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetIVRActionVerifyRequestDtlByRid_Store(pRt.pIVRActionVerifyRequestRowId).ToList();
                    pMsg = "OK";
                }
                return _rtnList;

            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetIVRActionVerifyRequestDtlByRid_Store", _ex);
                throw new Exception(_ex.Message);
            }
        }
        public long SetIVRActionVerifyRequestDtl(SetIVRActionVerifyRequestDtlRt pRt, ref int? pErrCode, ref string pMsg) {
            long? _rtnRowId = null;

            if (pRt == null) {
                throw new Exception(Share.Resources.Lang.global_msgInvalidInputData);
            }

            try {
                using (StoreDataContext _dc = new StoreDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetIVRActionVerifyRequestDtlByRid_StoreResult>(pRt.pData).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _rtnRowId = _dc.SetIVRActionVerifyRequestDtl(pXML, pRt.bMainCompNo, 0, pRt.bNonceToken, 'Y', ref pErrCode, ref pMsg).Select(s => s.RowID).FirstOrDefault();

                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }


                return _rtnRowId ?? -1;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetIVRActionVerifyRequestDtl", _ex);
                throw new Exception(_ex.Message);
            }

        }

        public GetAgentIsCreateQualifiedResult GetAgentIsCreateQualified(GetAgentIsCreateQualifiedRt pRt, ref string pMsg) {
            GetAgentIsCreateQualifiedResult _rtn = null;
            try {
                using (StoreDataContext _dc = new StoreDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    XElement _pCashChipXML = null;
                    if (pRt.pCashChipXML != null) {
                        string _pXMLStr = Transform.ToXML<GetAgentIsCreateQualifiedCashChipModel>(pRt.pCashChipXML).InnerXml;
                        _pCashChipXML = XElement.Parse(_pXMLStr);
                    }

                    _rtn = _dc.GetAgentIsCreateQualified(pRt.pAgentCodeIn, pRt.pCheckType, _pCashChipXML).FirstOrDefault();
                    pMsg = "OK";
                    return _rtn;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetAgentIsCreateQualified", _ex);
                throw new Exception(_ex.Message);
            }

        }


        public void CheckAgentIsCreateQualified(CheckAgentIsCreateQualifiedRt pRt, ref int? pErrCode, ref string pMsg) {
            try {
                using (StoreDataContext _dc = new StoreDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _dc.CheckAgentIsCreateQualified(pRt.pAgentCodeIn, ref pErrCode, ref pMsg);
                    if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                        pMsg = "OK";
                    }
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("CheckAgentIsCreateQualified", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetBPlayTranDtl_StoreResult> GetBPlayTranDtl_Store(GetBPlayTranDtl_StoreRt pRt, ref string pMsg) {
            List<GetBPlayTranDtl_StoreResult> _rtnList = null;
            try {
                using (StoreDataContext _dc = new StoreDataContext(connectionString)) {

                    _rtnList = _dc.GetBPlayTranDtl_Store(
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

        public List<DataContext.SUNERP.StoreContext.GetAgentProfileHoldChipTranListResult> GetAgentProfileHoldChipTranList(GetAgentProfileHoldChipTranListRt pRt, ref string pMsg) {
            List<DataContext.SUNERP.StoreContext.GetAgentProfileHoldChipTranListResult> _rtnList = null;
            try {
                using (DataContext.SUNERP.StoreContext.StoreDataContext _dc = new DataContext.SUNERP.StoreContext.StoreDataContext(SUNERPConnectionString)) {
                    _rtnList = _dc.GetAgentProfileHoldChipTranList(
                            pRt.bMainCompNo,
                            pRt.pAgentCodeIn,
                            pRt.pRefNo,
                            pRt.pStartDate,
                            pRt.pEndDate,
                            pRt.pHoldStatus,
                            pRt.bPageSize,
                            pRt.bPageNum
                        ).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        //2019-08-19 客人名稱名稱中客人黑名單時需要彈出提示
        public List<DataContext.SUNERP.StoreContext.GetBlackListInfoByMatchKeyV2Result> GetBlackListInfoByMatchKeyV2(GetBlackListInfoByMatchKeyV2Rt pRt, ref string pMsg) {
            List<DataContext.SUNERP.StoreContext.GetBlackListInfoByMatchKeyV2Result> _rtn = null;

            try {
                using (DataContext.SUNERP.StoreContext.StoreDataContext _dc = new DataContext.SUNERP.StoreContext.StoreDataContext(SUNERPConnectionString)) {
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
               

        public List<GetAgentDailyCashOutResult> GetAgentDailyCashOut(GetAgentDailyCashOutRt pRt, ref string pMsg) {
            List<GetAgentDailyCashOutResult> _rtn = null;

            try {
                using (StoreDataContext _dc = new StoreDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    string strOut = string.Empty;

                    XElement _pAgentListXML = null;
                    if (pRt.pTranAgentList != null) {
                        string _pXMLStr = Transform.ToXML<GetAgentDailyCashOut_AgentListRt>(pRt.pTranAgentList).InnerXml;
                        _pAgentListXML = XElement.Parse(_pXMLStr);
                    }

                    _rtn = _dc.GetAgentDailyCashOut(pRt.pAgentCodeIn, _pAgentListXML, pRt.pCashOut, pRt.pCashOutHKD, pRt.pCurrCode, pRt.pCustCName, pRt.pCustIDNo, pRt.pIsTransfer).ToList();
                }
                pMsg = "OK";
                return _rtn;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetAgentDailyCashOut", _ex);
                throw new Exception(_ex.Message);
            }
        }

        //public List<GetUsrSMSTel_CountTelResult> GetUsrSMSTel_CountTel(GetUsrSMSTel_CountTelRt pRt, ref string pMsg) {
        //    List<GetUsrSMSTel_CountTelResult> _rtn = null;

        //    try {
        //        using (StoreDataContext _dc = new StoreDataContext(connectionString)) {
        //            _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
        //            string strOut = string.Empty;

        //            XElement _pAgentListXML = null;
        //            if (pRt.pTranAgentList != null) {
        //                string _pXMLStr = Transform.ToXML<AgentListRt>(pRt.pTranAgentList).InnerXml;
        //                _pAgentListXML = XElement.Parse(_pXMLStr);
        //            }

        //            _rtn = _dc.GetUsrSMSTel_CountTel(_pAgentListXML, pRt.pUserLineGrp).ToList();
        //        }
        //        pMsg = "OK";
        //        return _rtn;
        //    } catch (Exception _ex) {
        //        pMsg = _ex.Message;
        //        AcsUtils.WriteEvtLog("GetAgentDailyCashOut", _ex);
        //        throw new Exception(_ex.Message);
        //    }
        //}

        public string SendSunERPSMSResult(SendSunERPSMSResultRt pRt, ref string pMsg) {


            string _rtn = string.Empty;
            string _res = string.Empty;
            string _syncURL = string.Empty;
            int? pErrCode = 0;
            int? __ApierrorCode = 0;
            string __ApierrMsg = "";

            try {
                using (StoreDataContext _dc = new StoreDataContext(connectionString)) {
                    _syncURL = _dc.GetSysTable_ByItemCode("SMS_API_URL").ToList().FirstOrDefault().wValue;
                    _syncURL += "/ApiSMS/v1/Send";
                    _res = Utils.PostDataToRESTSimple(_syncURL, JsonConvert.SerializeObject(pRt), "SendSunERPSMSResult", 5000, true, "PostDataToRESTSimple");

                    if (!_res.StartsWith("[Err]")) {

                        _rtn = _res;

                    } else {
                        pErrCode = 999;
                        pMsg = _res;
                    }
                    return _rtn;
                }
            } catch (System.Exception _ex) {
                AcsUtils.WriteEvtLog("SendSunERPSMSResult", _ex);
                throw new Exception(_ex.Message);
            }
        }

        // "SUNERP db"
        #region "SUNERP db"

        public void SendOpTeleBetMonitoringSMS(SendOpTeleBetMonitoringSMSRt pRt, ref int? pErrCode, ref string pMsg) {
            try {
                using (StoreDataContext _dc = new StoreDataContext(connectionString)) {
                    string _SCMEndPoint = _SCMEndPoint = _dc.GetSysTable().Where(w => w.wItemCode == "SCMv3_API_URL").Select(s => s.wValue).FirstOrDefault();

                    using (DataContext.SUNERP.StoreContext.StoreDataContext _sunerpDc = new DataContext.SUNERP.StoreContext.StoreDataContext(SUNERPConnectionString)) {
                        _sunerpDc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                        OperationMonitorTableRt _rt = new OperationMonitorTableRt();
                        _rt.admissionId = pRt.pAdmissionID;
                        OperationMonitorTableRp _rtn = null;
                        try {
                            _rtn = Utils.CallApi<OperationMonitorTableRp>(_SCMEndPoint, "/api/v3/common/operationMonitorTable", _rt, 5000, Utils.CallApiMethod.GET);
                            if (_rtn != null && !AcsUtils.IsOutputMessageOK(_rtn.message, _rtn.code)) {
                                pErrCode = _rtn.code;
                                pMsg = "Call Api operationMonitorTable Failed:" + "code:" + _rtn.code.ToString() + ((_rtn != null && !string.IsNullOrEmpty(_rtn.message)) ? ("Message:" + _rtn.message) : string.Empty);
                            }
                        } catch (Exception _apiEx) {
                            pMsg = "Call Api operationMonitorTable Failed;" + ((_apiEx != null && !string.IsNullOrEmpty(_apiEx.Message)) ? _apiEx.Message : string.Empty);
                        }

                        if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode) && _rtn != null && !string.IsNullOrEmpty(_rtn.tableName)) {
                            _sunerpDc.SCM_OpTeleBetMonitoringSMS("BUYCHIP", pRt.pAdmissionID, _rtn.tableName, 0, 0);
                        }
                    }
                    if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                        pMsg = "OK";
                    }
                }

            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SendTelebetSMS", _ex);
                throw new Exception(_ex.Message);
            }

        }

        public void SetTelebetPropsChipTranByRowId(SetTelebetPropsChipTranByRowIdRt pRt, ref int? pErrCode, ref string pMsg) {
            string _apiMsg = string.Empty;
            bool _apiSuccess = false;
            string _SCMEndPoint = string.Empty;
            decimal _availCredit = 0;

            try {
                using (DataContext.SUNERP.StoreContext.StoreDataContext _dcSUNERP = new DataContext.SUNERP.StoreContext.StoreDataContext(SUNERPConnectionString)) {
                    _dcSUNERP.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    //改為直接call sp

                    _dcSUNERP.SetTelebetPropChipByRowId(
                        pRt.pRowID
                        , pRt.pUuidChipB
                        , pRt.pUuidRolling
                        , pRt.pIsUuidChipB
                        , pRt.pIsUuidRolling
                        , pRt.pUpdBy
                        , 0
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
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetTelebetPropsChipTranByRowId_Store", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<DataContext.SUNERP.StoreContext.GetTelebetPropsChipTranListByRowIDResult> GetTelebetPropsChipTranListByRowID(GetTelebetPropsChipTranListByRowIDRt pRt, ref string pMsg) {
            List<DataContext.SUNERP.StoreContext.GetTelebetPropsChipTranListByRowIDResult> _rtnList = null;
            try {
                using (DataContext.SUNERP.StoreContext.StoreDataContext _dc = new DataContext.SUNERP.StoreContext.StoreDataContext(SUNERPConnectionString)) {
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

        public List<DataContext.SUNERP.StoreContext.GetAgentOverdueMarkerSummaryByAgentCodeInResult> GetAgentOverdueMarkerSummaryByAgentCodeIn(GetAgentOverdueMarkerSummaryByAgentCodeInRt pRt, ref string pMsg) {
            List<DataContext.SUNERP.StoreContext.GetAgentOverdueMarkerSummaryByAgentCodeInResult> _rtnList = null;
            try {
                using (DataContext.SUNERP.StoreContext.StoreDataContext _dc = new DataContext.SUNERP.StoreContext.StoreDataContext(SUNERPConnectionString)) {
                    _rtnList = _dc.GetAgentOverdueMarkerSummaryByAgentCodeIn(pRt.pAgentCodeIn).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetAgentOverdueMarkerSummaryByAgentCodeIn", _ex);
                throw new Exception(_ex.Message);
            }
        }


        public List<DataContext.SUNERP.StoreContext.GetProgramCentreAgentResult> GetProgramCentreAgent(GetProgramCentreAgentRt pRt, out string pMsg) {
            try {
                using (DataContext.SUNERP.StoreContext.StoreDataContext _dc = new DataContext.SUNERP.StoreContext.StoreDataContext(SUNERPConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    pMsg = "OK";
                    return _dc.GetProgramCentreAgent(pRt.pAgentCodeIn).ToList();
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetProgramCentreAgent", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<DataContext.SUNERP.StoreContext.GetRollingApplication_ByAgentCodeInResult> GetRollingApplication_ByAgentCodeIn(GetRollingApplication_ByAgentCodeInRt pRt, out string pMsg) {
            try {
                using (DataContext.SUNERP.StoreContext.StoreDataContext _dc = new DataContext.SUNERP.StoreContext.StoreDataContext(SUNERPConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    pMsg = "OK";
                    return _dc.GetRollingApplication_ByAgentCodeIn(pRt.pAgentCodeIn, pRt.pCurrCode, pRt.pMainType).ToList();
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetRollingApplication_ByAgentCodeIn", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<DataContext.SUNERP.StoreContext.GetRollingApplicationAgent_ByAPPRIDResult> GetRollingApplicationAgent_ByAPPRID(GetRollingApplicationAgent_ByAPPRIDRt pRt, out string pMsg) {
            try {
                using (DataContext.SUNERP.StoreContext.StoreDataContext _dc = new DataContext.SUNERP.StoreContext.StoreDataContext(SUNERPConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    pMsg = "OK";
                    return _dc.GetRollingApplicationAgent_ByAPPRID(pRt.pAPPRID).ToList();
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetRollingApplicationAgent_ByAPPRID", _ex);
                throw new Exception(_ex.Message);
            }
        }

        #endregion  "SUNERP db"

    }
}