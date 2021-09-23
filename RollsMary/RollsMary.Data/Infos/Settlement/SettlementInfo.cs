using AcsFabric.Data.Helper;
using RollsMary.Data.DataContext.SettlementContext;
using RollsMary.Data.RequestModels.Settlement;
using RollsMary.Share;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Xml.Linq;
//using RollsMary.Data.RequestModels.Expense;

namespace RollsMary.Data.Infos.Settlement {
    public class SettlementInfo {
        private readonly string connectionString = RollsMary.Data.Properties.Settings.Default.RollsMaryConnectionString;
        private readonly string connectionString_rpt = RollsMary.Data.Properties.Settings.Default.RollsMaryRptConnectionString;
        private readonly string connectionString_sunerp = RollsMary.Data.Properties.Settings.Default.SUNERPConnectionString;
        private readonly string connectionString_sunerp_rpt = RollsMary.Data.Properties.Settings.Default.SUNERPRptConnectionString;

        #region SettleItemLst
        public List<GetChipResult> GetChip(GetChipRt pRt, ref string pMsg) {
            List<GetChipResult> _rtnList = new List<GetChipResult>();
            try {
                using (SettlementDataContext _dc = new SettlementDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetChip(pRt.pCompNo, pRt.bPageSize, pRt.bPageNum).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetChip", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetChip_ByLocationResult> GetChip_ByLocation(GetChip_ByLocationRt pRt, ref string pMsg) {
            List<GetChip_ByLocationResult> _rtnList = new List<GetChip_ByLocationResult>();
            try {
                using (SettlementDataContext _dc = new SettlementDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetChip_ByLocation(pRt.pLocation).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetChip_ByLocation", _ex);
                throw new Exception(_ex.Message);
            }

            return _rtnList;
        }

        public List<GetRollTypeResult> GetRollType(GetRollTypeRt pRt, ref string pMsg) {
            List<GetRollTypeResult> _rtnList = new List<GetRollTypeResult>();
            try {
                using (SettlementDataContext _dc = new SettlementDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetRollType(pRt.pCompNo).ToList();

                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetRollType", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetSettleItemSetResult> GetSettleItemSet(GetSettleItemSetRt pRt, ref string pMsg) {
            List<GetSettleItemSetResult> _rtnList = new List<GetSettleItemSetResult>();
            try {
                using (SettlementDataContext _dc = new SettlementDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetSettleItemSet(pRt.pCompNo, pRt.pCageCodeIn, pRt.pYearMth, pRt.pRollTypeCode, pRt.pPlayTypeCode, pRt.pChipCode,
                        pRt.pCurrCode, pRt.pType, pRt.pStatus, pRt.pAgentCodeIn, pRt.pAgentSrcMode, pRt.pAgentCName, pRt.pAgentEName, pRt.pTel,
                        pRt.pLang, pRt.pOpenFrDate, pRt.pOpenToDate, pRt.pCommRate, pRt.pDrinkRate, pRt.pRollingOnly, pRt.pLineGrp).ToList();

                    pMsg = "OK";

                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetSettlementSet", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<SetSettleItemSetResult> SetSettleItemSet(SetSettleItemSetRt pRt, ref long? pRtnRecRID, ref int? pErrCode, ref string pMsg) {
            List<SetSettleItemSetResult> _rtnList = new List<SetSettleItemSetResult>();
            try {
                using (SettlementDataContext _dc = new SettlementDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetSettleItemSetResult>(pRt.pData).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _rtnList = _dc.SetSettleItemSet(pXML, pRt.pCompNo, pRt.pLineGrp, pRt.pUpdBy, ref pRtnRecRID, pRt.bActionType, pRt.bMainCompNo, pRt.bNonceToken, pRt.pSpecificCommissionApplicationRID, ref pErrCode, ref pMsg).ToList();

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

        public List<DataContext.SUNERP.SettlementDataContext.GetSpecificCommissionApplicationAgentAndAgentFollowDetailResult> GetSpecificCommissionApplicationAgentAndAgentFollowDetail(GetSpecificCommissionApplicationAgentAndAgentFollowDetailRt pRt, ref string pMsg) {
            List<DataContext.SUNERP.SettlementDataContext.GetSpecificCommissionApplicationAgentAndAgentFollowDetailResult> _rtnList;
            try {
                using (DataContext.SUNERP.SettlementDataContext.SettlementDataContext _dc = new DataContext.SUNERP.SettlementDataContext.SettlementDataContext(connectionString_sunerp_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetSpecificCommissionApplicationAgentAndAgentFollowDetail(pRt.pAppRID).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetSpecificCommissionApplicationAgentAndAgentFollowDetailResult", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetAgentByCodeResult> GetAgentByCode(GetAgentByCodeRt pRt, ref string pMsg) {
            List<GetAgentByCodeResult> _rtnList = new List<GetAgentByCodeResult>();
            try {
                using (SettlementDataContext _dc = new SettlementDataContext(connectionString)) {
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

        public List<GetAgentByCodeWithStatusResult> GetAgentByCodeWithStatus(GetAgentByCodeWithStatusRt pRt, ref string pMsg) {
            List<GetAgentByCodeWithStatusResult> _rtnList = new List<GetAgentByCodeWithStatusResult>();
            try {
                using (SettlementDataContext _dc = new SettlementDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetAgentByCodeWithStatus(pRt.pAgentCode, pRt.pLineGrp, pRt.pIncludeTerminate).ToList();

                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetAgentByCodeWithStatus", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }
        #endregion

        #region IOUPenalty
        public List<GetIOUPenaltyResult> GetIOUPenalty(GetIOUPenaltyRt pRt, ref string pMsg) {
            List<GetIOUPenaltyResult> _rtnList = new List<GetIOUPenaltyResult>();
            try {
                using (SettlementDataContext _dc = new SettlementDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetIOUPenalty(pRt.pMType, pRt.pCompLocation, pRt.pCompLocationGrp, pRt.pCurrCode, pRt.pCompNo, pRt.pCageCodeIn, pRt.pActionType, pRt.pLineGrp,
                                pRt.pRefNo, pRt.pAgentCodeIn, pRt.pYearMth, pRt.pIsShowCurrentMth, pRt.pShowType, pRt.bPageSize, pRt.bPageNum, ref pMsg).ToList();
                    pMsg = string.IsNullOrEmpty(pMsg) ? "OK" : pMsg;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetIOUPenalty", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetIOUPenaltyListResult> GetIOUPenaltyList(GetIOUPenaltyListRt pRt, ref string pMsg) {
            List<GetIOUPenaltyListResult> _rtnList = new List<GetIOUPenaltyListResult>();
            try {
                using (SettlementDataContext _dc = new SettlementDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetIOUPenaltyList(pRt.pMType, pRt.pCompLocation, pRt.pCompLocationGrp, pRt.pCurrCode, pRt.pCompNo, pRt.pCageCodeIn, pRt.pActionType, pRt.pLineGrp,
                                pRt.pRefNo, pRt.pAgentCodeIn, pRt.pYearMth, pRt.pIsShowCurrentMth, pRt.pShowType, pRt.bPageSize, pRt.bPageNum, ref pMsg).ToList();
                    pMsg = string.IsNullOrEmpty(pMsg) ? "OK" : pMsg;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetIOUPenaltyList", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetIOUPenaltyRtnListResult> GetIOUPenaltyRtnList(GetIOUPenaltyRtnListRt pRt, ref string pMsg) {
            List<GetIOUPenaltyRtnListResult> _rtnList = new List<GetIOUPenaltyRtnListResult>();
            try {
                using (SettlementDataContext _dc = new SettlementDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetIOUPenaltyRtnList(pRt.pMType, pRt.pCompLocation, pRt.pCompLocationGrp, pRt.pCurrCode, pRt.pCompNo, pRt.pCageCodeIn, pRt.pActionType, pRt.pLineGrp,
                                pRt.pRefNo, pRt.pAgentCodeIn, pRt.pYearMth, pRt.pIsShowCurrentMth, pRt.pShowType, pRt.bPageSize, pRt.bPageNum, ref pMsg).ToList();
                    pMsg = string.IsNullOrEmpty(pMsg) ? "OK" : pMsg;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetIOUPenaltyRtnList", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public GetIOUPenalty_ByRowIDResult GetIOUPenalty_ByRowID(RollsMary.Data.RequestModels.GetByRowIdRt pRt, ref string pMsg) {
            GetIOUPenalty_ByRowIDResult _rtn;
            try {
                using (SettlementDataContext _dc = new SettlementDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetIOUPenalty_ByRowID(pRt.RowID).FirstOrDefault();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetIOUPenalty_ByRowID", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public List<GetIOUPenaltyRtnResult> GetIOUPenaltyRtn(GetIOUPenaltyRtnRt pRt, ref string pMsg) {
            List<GetIOUPenaltyRtnResult> _rtnList = new List<GetIOUPenaltyRtnResult>();
            try {
                using (SettlementDataContext _dc = new SettlementDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetIOUPenaltyRtn(pRt.pPenaltyRID).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetIOUPenaltyRtn", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetIOUPenaltyDailyDtlResult> GetIOUPenaltyDailyDtl(GetIOUPenaltyDailyDtlRt pRt, ref string pMsg) {
            List<GetIOUPenaltyDailyDtlResult> _rtnList = new List<GetIOUPenaltyDailyDtlResult>();
            try {
                using (SettlementDataContext _dc = new SettlementDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetIOUPenaltyDailyDtl(pRt.pAgentCodeIn, pRt.pRefNo, pRt.pYearMth, pRt.pPenaltyRID, pRt.pMType).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetIOUPenaltyDailyDtl", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetIOUTran_ByRefNoResult> GetIOUTran_ByRefNo(GetIOUTran_ByRefNoRt pRt, ref string pMsg) {
            List<GetIOUTran_ByRefNoResult> _rtnList = new List<GetIOUTran_ByRefNoResult>();
            try {
                using (SettlementDataContext _dc = new SettlementDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetIOUTran_ByRefNo(pRt.pRefNo, pRt.pLineGrp).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetIOUTran_ByRefNo", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetSpecialIOUTran_ByRefNoTypeResult> GetSpecialIOUTran_ByRefNoType(GetSpecialIOUTran_ByRefNoTypeRt pRt, ref string pMsg) {
            List<GetSpecialIOUTran_ByRefNoTypeResult> _rtnList = new List<GetSpecialIOUTran_ByRefNoTypeResult>();
            try {
                using (SettlementDataContext _dc = new SettlementDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetSpecialIOUTran_ByRefNoType(pRt.pRefNo, pRt.pType, pRt.pLineGrp).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetSpecialIOUTran_ByRefNoType", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public SetProcessSettleItemDrinkSetResult SetProcessSettleItemDrinkSet(SetProcessSettleItemDrinkSetRt pRt, ref int? pErrCode, ref string pMsg) {
            SetProcessSettleItemDrinkSetResult _rtnList;
            try {
                using (SettlementDataContext _dc = new SettlementDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetSettleItemDrinkSetLstResult>(pRt.pData).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);

                    //throw new Exception("test");
                    _rtnList = _dc.SetProcessSettleItemDrinkSet(pXML, pRt.bActionType, pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg).FirstOrDefault();
                    if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                        pMsg = "OK";
                    }
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetProcessSettleItemDrinkSet", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public SetProcessIOUPenaltyResult SetProcessIOUPenalty(SetProcessIOUPenaltyRt pRt, ref int? pErrCode, ref string pMsg) {
            SetProcessIOUPenaltyResult _rtnList;
            try {
                using (SettlementDataContext _dc = new SettlementDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetIOUPenalty_ByRowIDResult>(pRt.pData).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);

                    XElement pXMLDtl = null;
                    string _pXMLDtlStr = Transform.ToXML<GetIOUPenaltyDailyDtlResult>(pRt.pDataDtl).InnerXml;
                    pXMLDtl = XElement.Parse(_pXMLDtlStr);
                    //throw new Exception("test");
                    _rtnList = _dc.SetProcessIOUPenalty(pXML, pXMLDtl, pRt.bActionType, pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg).FirstOrDefault();
                    if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                        pMsg = "OK";
                    }
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetProcessIOUPenalty", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public decimal GetIOUPenaltyOutstanding(GetIOUPenaltyOutstandingRt pRt) {
            decimal? value = 0;
            try {
                using (SettlementDataContext _dc = new SettlementDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    _dc.GetIOUPenaltyOutstanding(pRt.pCompNo, pRt.pAgentCodeIn, pRt.pCurrCode, ref value);

                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetIOUPenaltyOutstanding", _ex);
                throw new Exception(_ex.Message);
            }
            return value ?? 0;
        }

        public List<GetSettleItemSetOtherResult> GetSettleItemSetOther(GetSettleItemSetOtherRt pRt, ref string pMsg) {
            List<GetSettleItemSetOtherResult> _rtnList = new List<GetSettleItemSetOtherResult>();
            try {
                using (SettlementDataContext _dc = new SettlementDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetSettleItemSetOther(pRt.pLineGrp, pRt.pYearMth, pRt.pAgentCodeIn, pRt.pSetCode, pRt.bSort, pRt.bPageNum, pRt.bPageSize).ToList();

                    pMsg = "OK";

                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetSettleItemSetOtherResult", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public GetSettleItemSetOther_ByRowIDResult GetSettleItemSetOther_ByRowID(RollsMary.Data.RequestModels.GetByRowIdRt pRt, ref string pMsg) {
            GetSettleItemSetOther_ByRowIDResult _rtn = null;
            try {
                using (SettlementDataContext _dc = new SettlementDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetSettleItemSetOther_ByRowID(pRt.RowID).FirstOrDefault();

                    pMsg = "OK";
                    return _rtn;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public string SetSettleItemSetOther(SetSettleItemSetOtherRt pRt, ref int? pErrCode, ref string pMsg) {
            try {
                using (SettlementDataContext _dc = new SettlementDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetSettleItemSetOther_ByRowIDResult>(pRt.pData).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _dc.SetSettleItemSetOther(pXML, pRt.bActionType, pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg);
                    if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                        pMsg = "OK";
                    }
                    return pMsg;
                }
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }
        #endregion

        public List<GetSettleItemDrinkSetLstResult> GetSettleItemDrinkSetLst(GetSettleItemDrinkSetLstRt pRt, ref string pMsg) {
            List<GetSettleItemDrinkSetLstResult> _rtnList = new List<GetSettleItemDrinkSetLstResult>();
            try {
                using (SettlementDataContext _dc = new SettlementDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetSettleItemDrinkSetLst(pRt.pCompNo, pRt.pAgentCodeIn, pRt.pCurrCode, pRt.pLineGrp, pRt.pIsDefault, pRt.bPageNum, pRt.bPageSize).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetSettleItemDrinkSetLst", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetSettleItemDrinkSetResult> GetSettleItemDrinkSet(GetSettleItemDrinkSetRt pRt, ref string pMsg) {
            List<GetSettleItemDrinkSetResult> _rtnList = new List<GetSettleItemDrinkSetResult>();
            try {
                using (SettlementDataContext _dc = new SettlementDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetSettleItemDrinkSet(pRt.pCompNo, pRt.pYearMth, pRt.pRollTypeCode, pRt.pType, pRt.pStatus,
                            pRt.pAgentCodeIn, pRt.pAgentSrcMode, pRt.pAgentCName, pRt.pAgentEName, pRt.pTel, pRt.pLang, pRt.pOpenFrDate,
                            pRt.pOpenToDate, pRt.pDrinkPeriod, pRt.pLineGrp, pRt.bPageNum, pRt.bPageSize).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetSettleItemDrinkSet", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public string SetSettleItemDrinkSet(SetSettleItemDrinkSetRt pRt, ref int? pErrCode, ref string pMsg) {
            try {
                using (SettlementDataContext _dc = new SettlementDataContext(connectionString)) {
                    XElement Xml = null;
                    string _pXMLStr = Transform.ToXML<SettleItemDrinkEx>(pRt.pData).InnerXml;
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    Xml = XElement.Parse(_pXMLStr);
                    _dc.SetSettleItemDrinkSet(Xml, pRt.pUpdBy, pRt.pMainCompNo, pRt.pNonceToken, ref pErrCode, ref pMsg);
                    if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                        pMsg = "OK";
                    }
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetSettleItemDrinkSet", _ex);
                throw new Exception(_ex.Message);
            }
            return pMsg;
        }

        public List<GetIOUPenaltySetListResult> GetIOUPenaltySetList(GetIOUPenaltySetListRt pRt, ref string pMsg) {
            List<GetIOUPenaltySetListResult> _rtnList = new List<GetIOUPenaltySetListResult>();
            try {
                using (SettlementDataContext _dc = new SettlementDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetIOUPenaltySetList(pRt.pLineGrp, pRt.pShareGroup, pRt.pAgentCodeIn_Share, pRt.pAgentCodeIn,
                            pRt.pCompLocationGrp, pRt.pCurrCode, pRt.pRollSource, pRt.bSort, pRt.pIncludeOutLineGrp, pRt.bPageNum, pRt.bPageSize).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetIOUPenaltySetList", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        #region DrinkBFLst
        public List<GetBFTranResult> GetBFTran(GetBFTranRt pRt, ref string pMsg) {
            List<GetBFTranResult> _rtnList = null;
            try {
                using (SettlementDataContext _dc = new SettlementDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    string _lineGrp = "";
                    _dc.GetLineGrp(string.IsNullOrWhiteSpace(pRt.bUsrId) ? pRt.bFromIPadUserId : pRt.bUsrId, ref _lineGrp);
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
                using (SettlementDataContext _dc = new SettlementDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    string _lineGrp = "";
                    _dc.GetLineGrp(string.IsNullOrWhiteSpace(pRt.bUsrId) ? pRt.bFromIPadUserId : pRt.bUsrId, ref _lineGrp);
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

        public List<GetBFTranRtn_ByBFRIDResult> GetBFTranRtn_ByBFRID(RollsMary.Data.RequestModels.GetByRowIdRt pRt, ref string pMsg) {
            List<GetBFTranRtn_ByBFRIDResult> _rtnList = null;
            try {
                using (SettlementDataContext _dc = new SettlementDataContext(connectionString)) {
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

        public GetBFTranOutStandingResult GetBFTranOutStanding(GetBFTranOutStandingRt pRt, ref string pMsg) {
            GetBFTranOutStandingResult _rtn = null;
            try {
                using (SettlementDataContext _dc = new SettlementDataContext(connectionString)) {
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

        public List<SetAdditionalFeeExpTranResult> SetAdditionalFeeExpTran(SetAdditionalFeeExpTranRt pRt, ref int? pErrCode, ref string pMsg) {
            List <SetAdditionalFeeExpTranResult> _rtnList = null;
            try {
                using (SettlementDataContext _dc = new SettlementDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.SetAdditionalFeeExpTran(pRt.pCompNo, pRt.pAgentCodeIn, pRt.pCustName, pRt.pExpenseDateTime, pRt.pInvoiceDatetime, pRt.pCurrency, pRt.pExpDesc, pRt.pAmount, pRt.pExtUpdBy, pRt.pRemark, pRt.pAuthorizerName, pRt.pYearMth, ref pErrCode, ref pMsg).ToList();
                }
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }


        public string SetBFTran(SetBFTranRt pRt, ref int? pErrCode, ref string pMsg) {
            try {
                using (SettlementDataContext _dc = new SettlementDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    if (pRt.pBFTranData.Count == 1 && (pRt.bActionType == 'I' || pRt.bActionType == 'R')) {
                        GetBFTran_ByRowIDResult pRec = pRt.pBFTranData[0];
                        pRec.wUpdDt = pRt.pBFTranData[0].wCurDateTime = DateTime.UtcNow.AddHours(8);
                        pRec.wPeriodCodeIn = string.IsNullOrWhiteSpace(pRec.wPeriodCodeIn) ? pRec.wCompNo.ToString() + "_" + pRec.wYearMth + "_00" : pRec.wPeriodCodeIn;
                        pRec.wPeriodCodeIn_Process = (pRec.wActionType == "") ? GetNextPeriodCodeIn(pRec.wCompNo, pRec.wYearMth) :
                                                        pRec.wCompNo.ToString() + "_" + pRec.wYearMth + "_00";
                    }
                    string _pXMLStr = Transform.ToXML<GetBFTran_ByRowIDResult>(pRt.pBFTranData).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _dc.SetProcessBFTran(pXML, pRt.bActionType, pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg);
                    if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                        pMsg = "OK";
                    }
                    return pMsg;
                }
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
        #endregion

        public string SetIOUPenalyteSet(SetIOUPenalyteSetRt pRt, ref int? pErrCode, ref string pMsg) {
            List<GetIOUPenaltySetListResult> _List = new List<GetIOUPenaltySetListResult>();
            _List = pRt.pDataLst;
            try {
                using (SettlementDataContext _dc = new SettlementDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement XML = null;
                    string _pStrXML = Transform.ToXML<GetIOUPenaltySetListResult>(_List).InnerXml;
                    XML = XElement.Parse(_pStrXML);
                    _dc.SetIOUPenaltySet(XML, pRt.bActionType, pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg);
                    if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                        pMsg = "OK";
                    }
                    return pMsg;
                }
            } catch (Exception _ex) {
                pMsg = (_ex.Message ?? "") + (pMsg ?? "");
                AcsUtils.WriteEvtLog("SetIOUPenalyteSet", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public string UpdIOU_CreditDay_Rate(UpdIOU_CreditDay_RateRt pRt, ref string pMsg) {
            try {
                using (SettlementDataContext _dc = new SettlementDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _dc.UpdIOU_CreditDay_Rate(pRt.pCompNo, pRt.pCageCodeIn, pRt.pAgentCodeIn_Group, pRt.pAgentCodeIn_Share, pRt.pAgentCodeIn,
                                            pRt.pFromDate, pRt.pToDate, pRt.pIOURefNo, pRt.pConditionType, pRt.pAgentCodeInRoll, pRt.pCreditDay,
                                            pRt.pPenaltyRate, pRt.pUpdby, pRt.pLocationGrp, pRt.pType, pRt.pCurrCode, pRt.pRollSource);
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = (_ex.Message ?? "") + (pMsg ?? "");
                AcsUtils.WriteEvtLog("UpdIOU_CreditDay_Rate", _ex);
                throw new Exception(_ex.Message);
            }
            return pMsg;
        }

        #region RollingAgentForMonthlyAdjust
        public List<GetRollingAgentForMonthlyAdjustResult> GetRollingAgentForMonthlyAdjust(GetRollingAgentForMonthlyAdjustRt pRt, ref string pMsg) {
            List<GetRollingAgentForMonthlyAdjustResult> _rtnList = null;
            try {
                using (SettlementDataContext _dc = new SettlementDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetRollingAgentForMonthlyAdjust(pRt.pYearMonth, pRt.pCompNo, pRt.pCageCodeIn, pRt.pLineGrp, pRt.bSort, pRt.bPageNum, pRt.bPageSize).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetRollingAgentForMonthlyAdjust", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public string SetProcessRollingAgentForMonthlyAdjust(SetProcessRollingAgentForMonthlyAdjustRt pRt, ref int? pErrCode, ref string pMsg) {
            try {
                using (SettlementDataContext _dc = new SettlementDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetRollingAgentForMonthlyAdjustResult>(pRt.pData).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _dc.SetProcessRollingAgentForMonthlyAdjust(pXML, pRt.bActionType, pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg);
                    if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                        pMsg = "OK";
                    }
                    return pMsg;
                }
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }
        #endregion

        public List<GetSettleInstantSetResult> GetSettleInstantSet(GetSettleInstantSetRt pRt, ref string pMsg) {
            List<GetSettleInstantSetResult> _rtnList = new List<GetSettleInstantSetResult>();
            try {
                using (SettlementDataContext _dc = new SettlementDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetSettleInstantSet(pRt.pSettleType, pRt.pItemCode, null).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetSettleInstantSet", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetSettleInstantSetResult> SetSettleInstantSet(SetSettleInstantSetRt pRt, ref string pMsg) {
            List<GetSettleInstantSetResult> _rtnList = new List<GetSettleInstantSetResult>();
            try {
                using (SettlementDataContext _dc = new SettlementDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement XML = null;
                    string _pStrXML = Transform.ToXML<GetSettleInstantSetResult>(pRt.pData).InnerXml;
                    XML = XElement.Parse(_pStrXML);
                    _rtnList = _dc.GetSettleInstantSet("", "", XML).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetSettleInstantSet", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetCompRateByLineGrpResult> GetCompRateByLineGrp(GetCompRateByLineGrpRt pRt, ref string pMsg) {
            List<GetCompRateByLineGrpResult> _rtnList = new List<GetCompRateByLineGrpResult>();
            try {
                using (SettlementDataContext _dc = new SettlementDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetCompRateByLineGrp(pRt.pLineGrp, pRt.pLocationGrp, pRt.pYearMth).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetCompRateByLineGrp", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }


        public List<GetSettleTranResult> GetSettleTran(GetSettleTranRt pRt, ref string pMsg) {
            List<GetSettleTranResult> _rtnList = new List<GetSettleTranResult>();
            List<GetSettleTran_TryRunResult> _tryList = new List<GetSettleTran_TryRunResult>();
            try {
                using (SettlementDataContext _dc = new SettlementDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    if (!pRt.pIsTryRun) {
                        _rtnList = _dc.GetSettleTran(pRt.pYearMth, pRt.pUserLineGrp, pRt.pLocationGrp, pRt.pAgentCodeIn, pRt.pPaidCompNo, pRt.pAgentCName, pRt.pPaidDtFrom, pRt.pPaidDtTo, pRt.pStatus, pRt.pShowType,
                            pRt.bSort, pRt.bPageSize, pRt.bPageNum, ref pMsg).ToList();
                    } else {
                        _tryList = _dc.GetSettleTran_TryRun(pRt.pYearMth, pRt.pUserLineGrp, pRt.pLocationGrp, pRt.pAgentCodeIn, pRt.pPaidCompNo, pRt.pAgentCName, pRt.pPaidDtFrom, pRt.pPaidDtTo, pRt.pStatus, pRt.pShowType,
                        pRt.bSort, pRt.bPageSize, pRt.bPageNum, ref pMsg).ToList();
                        _tryList.ForEach(e => _rtnList.Add(e.CastWithPropertyNames<GetSettleTranResult>()));
                    }
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetSettleTran", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        //public List<GetSettleTranResult> GetSettleTran_TryRun(GetSettleTranRt pRt, ref string pMsg) {
        //    List<GetSettleTranResult> _lst = new List<GetSettleTranResult>();
        //    List<GetSettleTran_TryRunResult> _rtnList = new List<GetSettleTran_TryRunResult>();
        //    try {
        //        using (SettlementDataContext _dc = new SettlementDataContext(connectionString)) {
        //            _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
        //            _rtnList = _dc.GetSettleTran_TryRun(pRt.pYearMth, pRt.pUserLineGrp, pRt.pLocationGrp, pRt.pAgentCodeIn, pRt.pPaidCompNo, pRt.pAgentCName, pRt.pPaidDtFrom, pRt.pPaidDtTo, pRt.pStatus, pRt.pStatus,
        //                pRt.bSort, pRt.bPageSize, pRt.bPageNum, ref pMsg).ToList();
        //            pMsg = "OK";

        //        }
        //    }
        //    catch (Exception _ex) {
        //        pMsg = _ex.Message;
        //        AcsUtils.WriteEvtLog("GetSettleTran_TryRun", _ex);
        //        throw new Exception(_ex.Message);
        //    }
        //    return _rtnList;
        //}

        public List<GetCommissionSummaryResult> GetCommissionSummary(GetCommissionSummaryRt pRt, ref string pMsg) {
            List<GetCommissionSummaryResult> _rtnList = new List<GetCommissionSummaryResult>();
            try {
                using (SettlementDataContext _dc = new SettlementDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetCommissionSummary(pRt.pYearMth, pRt.pUserLineGrp, pRt.pLocationGrp, pRt.pAgentCodeIn, pRt.pAgentCName, pRt.pPaidCompNo, pRt.pPaidDateFrom, pRt.pPaidDateTo,
                        pRt.pStatus, pRt.pShowType, pRt.pIsTryRun).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetCommissionSummary", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetSettleTranDtlSumResult> GetSettleTranDtlSum(GetSettleTranDtlSumRt pRt, ref string pMsg) {
            List<GetSettleTranDtlSumResult> _rtnList = new List<GetSettleTranDtlSumResult>();
            try {
                using (SettlementDataContext _dc = new SettlementDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetSettleTranDtlSum(pRt.pYearMth, pRt.pSettleTranNo, pRt.pAgentCodeIn, pRt.pLocationGrp, pRt.pLineGrp, pRt.pTryRun, pRt.pType).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetSettleTranDtlSum", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetSettleLocationPeriodResult> GetSettleLocationPeriod(GetSettleLocationPeriodRt pRt, ref string pMsg) {
            List<GetSettleLocationPeriodResult> _rtnList = new List<GetSettleLocationPeriodResult>();
            try {
                using (SettlementDataContext _dc = new SettlementDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetSettleLocationPeriod(pRt.pUserLineGrp, pRt.pLocationGrp).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetSettleLocationPeriod", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetCommissionCardResult> GetCommissionCard(GetCommissionCardRt pRt, ref string pMsg) {
            List<GetCommissionCardResult> _rtnList = new List<GetCommissionCardResult>();
            try {
                using (SettlementDataContext _dc = new SettlementDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetCommissionCard(pRt.pYearMth).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetCommissionCard", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetAgentSummary_IOUStatusResult> GetAgentSummary_IOUStatus(GetAgentSummary_IOUStatusRt pRt, ref string pMsg) {
            List<GetAgentSummary_IOUStatusResult> _rtnList = new List<GetAgentSummary_IOUStatusResult>();
            try {
                using (SettlementDataContext _dc = new SettlementDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetAgentSummary_IOUStatus(pRt.pAgentCodeIn, pRt.pShow2ndShareIOU).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetAgentSummary_IOUStatus", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public void UpdateMSYSValueByRowID(UpdateMSYSValueByRowIDRt pRt, ref string pMsg) {
            try {
                using (SettlementDataContext _dc = new SettlementDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _dc.UpdateMSYSValueByRowID(pRt.bMainCompNo, pRt.pYearMth, pRt.pUserLineGrp, pRt.pLocationGrp, pRt.pRowId, pRt.pValue, ref pMsg);
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("UpdateMSYSValueByRowID", _ex);
                throw new Exception(_ex.Message);
            }

        }

        public void SetProcessSettleTran(SetSettleTranRt pRt, ref int? pErrCode, ref string pMsg) {
            try {
                using (SettlementDataContext _dc = new SettlementDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement Xml = null;
                    string _pXMLStr = Transform.ToXML<GetSettleTranResult>(pRt.pData).InnerXml;
                    Xml = XElement.Parse(_pXMLStr);
                    _dc.SetProcessSettleTran(Xml, pRt.bActionType, pRt.bMainCompNo, pRt.bNonceToken,
                            Lang.txtfrmSettle, Lang.txtIsSettle, Lang.wCommissionCutoff, Lang.global_txtTenk, Lang.global_btnTransfer, Lang.txtTo, Lang.global_btnCancel,
                        ref pErrCode, ref pMsg);
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("SetSettleTran", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public void SetSettleTran(SetSettleTranRt pRt, ref int? pErrCode, ref string pMsg) {
            try {
                using (SettlementDataContext _dc = new SettlementDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement Xml = null;
                    string _pXMLStr = Transform.ToXML<GetSettleTranResult>(pRt.pData).InnerXml;
                    Xml = XElement.Parse(_pXMLStr);
                    long? rtnId = 0;
                    _dc.SetSettleTran(Xml, pRt.bActionType, pRt.bMainCompNo, pRt.bNonceToken, 'N', ref rtnId, ref pErrCode, ref pMsg);
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("SetSettleTran", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public long? UpdateCustomerForSettleTranInstant(SetSettleInstantInfoRt pRt, ref int? pErrCode, ref string pMsg) {
            long? _rtnId = null;
            try {
                using (SettlementDataContext _dc = new SettlementDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement Xml = null;
                    string _pXMLStr = Transform.ToXML<SetSettleInstantResult>(pRt.pData).InnerXml;
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    Xml = XElement.Parse(_pXMLStr);
                    _dc.SetCustomer_Entity(Xml, pRt.bMainCompNo, pRt.bNonceToken, "spqGetSettleInstantInfoResult", ref pErrCode, ref pMsg, ref _rtnId);
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("UpdateCustomerForSettleTranInstant", _ex);
                throw new Exception(_ex.Message);
            }

            return _rtnId;
        }

        public string SetGroupMarkerSettle(SetGroupMarkerSettleRt pRt, ref int? pErrCode, ref string pMsg) {

            try {
                using (SettlementDataContext _dc = new SettlementDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement Xml = null;
                    string _pXMLStr = Transform.ToXML<GetGroupMarkerSettleResult>(pRt.pData).InnerXml;
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    Xml = XElement.Parse(_pXMLStr);
                    _dc.SetGroupMarkerSettle(Xml, pRt.bMainCompNo, pRt.pRtnTable, pRt.bNonceToken, ref pErrCode, ref pMsg);
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return pMsg;
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("SetGroupMarkerSettle", _ex);
                throw new Exception(_ex.Message);
            }


        }

        public string SetGenGroupMarkerSettle(SetGenGroupMarkerSettleRt pRt, ref int? pErrCode, ref string pMsg) {

            try {
                using (SettlementDataContext _dc = new SettlementDataContext(connectionString)) {

                    _dc.SetGenGroupMarkerSettle(pRt.pYearMth, pRt.bMainCompNo, pRt.pLocationGrp, pRt.pAgentCodeIn, pRt.pUpdBy, pRt.bNonceToken, ref pErrCode, ref pMsg);
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return pMsg;
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("SetGroupMarkerSettle", _ex);
                throw new Exception(_ex.Message);
            }


        }



        public int? GetMthEndPeriod(GetMthEndPeriodRt pRt, ref string pMsg) {
            int? _rtn = 0;
            try {
                using (SettlementDataContext _dc = new SettlementDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _dc.GetMthEndPeriod(pRt.pLineGrp, ref _rtn);
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetMthEndPeriod", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public List<spqGetSettlementCurrListResult> GetSettlementCurrList(GetSettlementCurrListRt pRt, ref string pMsg) {
            List<spqGetSettlementCurrListResult> _rtn = new List<spqGetSettlementCurrListResult>();
            try {
                using (SettlementDataContext _dc = new SettlementDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.spqGetSettlementCurrList(pRt.pLocationGrp, pRt.pSettlePeriod, pRt.pAgentCodeIn).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetSettlementCurrList", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public List<GetSettlementCurrListResult> GetSettlementCurrLst(GetSettlementCurrLstRt pRt, ref string pMsg) {
            List<GetSettlementCurrListResult> _rtn = new List<GetSettlementCurrListResult>();
            List<GetSettlementCurrListResult> _check = new List<GetSettlementCurrListResult>();
            try {
                using (SettlementDataContext _dc = new SettlementDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    if (pRt.pLocationGrp == "") {
                        List<GetCountryListResult> _locGrpLst = _dc.GetCountryList().ToList();
                        var _compLst = (from q in _locGrpLst
                                        where (q.wLocationGrp != "philip01" && (q.wLocationGrp == pRt.pLocationGrp || pRt.pLocationGrp == ""))
                                        select new {
                                            q.wLocationGrp
                                        }).ToList();

                        foreach (var _company in _compLst) {
                            string _LocationGrp = _company.wLocationGrp;
                            List<GetSettlementCurrListResult> _lst = _dc.GetSettlementCurrList(_LocationGrp, pRt.pSettlePeriod, pRt.pAgentCodeIn).ToList();
                            foreach (GetSettlementCurrListResult _data in _lst) {
                                _check = _rtn.Where(q => (q.wTableType == _data.wTableType && q.wCurr == _data.wCurr && q.wToCurr == _data.wToCurr)).ToList();
                                if (_check.Count() == 0) {
                                    _rtn.Add(new GetSettlementCurrListResult() {
                                        wTableType = _data.wTableType,
                                        wCurr = _data.wCurr,
                                        wFxRate = _data.wFxRate,
                                        wFxRateDivide = _data.wFxRateDivide,
                                        wFxRateDaily = _data.wFxRateDaily,
                                        wFxRateDivideDaily = _data.wFxRateDivideDaily,
                                        wToCurr = _data.wToCurr
                                    });
                                }
                            }
                        }
                        List<GetSettlementCurrListCrossResult> _lstCross = _dc.GetSettlementCurrListCross(pRt.pSettlePeriod).ToList();

                        foreach (GetSettlementCurrListCrossResult _data in _lstCross) {
                            _check = _rtn.Where(q => (q.wTableType == _data.wTableType && q.wCurr == _data.wCurr && q.wToCurr == _data.wToCurr)).ToList();
                            if (_check.Count() == 0) {
                                _rtn.Add(new GetSettlementCurrListResult() {
                                    wTableType = _data.wTableType,
                                    wCurr = _data.wCurr,
                                    wFxRate = _data.wFxRate,
                                    wFxRateDivide = _data.wFxRateDivide,
                                    wFxRateDaily = _data.wFxRateDaily,
                                    wFxRateDivideDaily = _data.wFxRateDivideDaily,
                                    wToCurr = _data.wToCurr
                                });
                            }
                        }
                    } else {
                        _rtn = _dc.GetSettlementCurrList(pRt.pLocationGrp, pRt.pSettlePeriod, pRt.pAgentCodeIn).ToList();
                    }
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetSettlementCurrList", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public bool CheckSettleItemFinish(CheckSettleItemFinishRt pRt, ref string pMsg) {
            bool? _rtn = false;
            try {
                using (SettlementDataContext _dc = new SettlementDataContext(connectionString)) {
                    _dc.spqCheckSettleItemFinish(pRt.pYearMth, pRt.pLineGrp, ref _rtn);
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("CheckSettleItemFinish", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn ?? false;
        }

        public List<GetMthEndServiceLogResult> GetMthEndServiceLog(GetMthEndServiceLogRt pRt, ref string pMsg) {
            List<GetMthEndServiceLogResult> _rtn = new List<GetMthEndServiceLogResult>();
            try {
                using (SettlementDataContext _dc = new SettlementDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetMthEndServiceLog(pRt.pLocationGrp, pRt.pYearMth, pRt.pLineGrp, pRt.pAgentCodeIn).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetMthEndServiceLog", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public List<SetMthEndInfoResult> SetMthEndInfo(GetMthEndInfoRt pRt, ref int? ErrCode, ref string pMsg) {
            List<SetMthEndInfoResult> _rtn = new List<SetMthEndInfoResult>();
            try {
                using (SettlementDataContext _dc = new SettlementDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    List<eCurrFxRate> _tempLst = new List<eCurrFxRate>();
                    _tempLst.AddRange(pRt.pCurrFxRateLst.ToList());
                    XElement _XML = null;
                    string _XMLStr = AcsUtils.ToXML<eCurrFxRate>(_tempLst, "ArrayOfSettlementCurrList", "SettlementCurrList").InnerXml;
                    _XML = XElement.Parse(_XMLStr);

                    if (pRt.pCreateRec == "Y") {
                        RollsMary.Data.Extension.Settlement.GetMthEndInfoSubmitJobModel _model = new Extension.Settlement.GetMthEndInfoSubmitJobModel() {
                            pCompNo = pRt.pCompNo,
                            pYearMth = pRt.pYearMth,
                            pAgentCodeIn = pRt.pAgentCodeIn,
                            pLineGrp = pRt.pLineGrp,
                            pTranType = pRt.pTranType,
                            pIsSummary = pRt.pIsSummary,
                            pCreateRec = pRt.pCreateRec,
                            pTryRunMode = pRt.pTryRunMode,
                            pLocationGrp = pRt.pLocationGrp,
                            pGlobalPointFxRate = pRt.pGlobalPointFxRate,
                            pFxRate_ForeignToHKD = pRt.pFxRate_ForeignToHKD,
                            pCurrFxRateLst = _XMLStr,
                            pUpdBy = pRt.pUpdBy
                        };
                        XElement Xml = null;
                        string _pXMLStr = Transform.ToXML<RollsMary.Data.Extension.Settlement.GetMthEndInfoSubmitJobModel>(new List<RollsMary.Data.Extension.Settlement.GetMthEndInfoSubmitJobModel>() { _model }).InnerXml;
                        Xml = XElement.Parse(_pXMLStr);
                        //_dc.SubmitJob(Xml, "SetMthEndInfo", ref ErrCode, ref pMsg);
                        _dc.SetQueProcs("SETMTHENDINFO", Xml, ref ErrCode, ref pMsg);
                    } else {
                        _rtn = _dc.SetMthEndInfo(pRt.pCompNo, pRt.pYearMth, pRt.pAgentCodeIn, pRt.pLineGrp, pRt.pTranType,
                                pRt.pIsSummary, pRt.pCreateRec, pRt.pTryRunMode, pRt.pLocationGrp, pRt.pGlobalPointFxRate,
                                pRt.pFxRate_ForeignToHKD, _XML, pRt.pUpdBy, ref ErrCode, ref pMsg).ToList();
                    }
                    if (ErrCode == 0) {
                        pMsg = "OK";
                    }
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetMthEndInfo", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public string[] GetMthEndRecCount(GetMthEndRecCountRt pRt, ref string pMsg) {
            string[] _rtn = { "0", "", "1" };
            string _locationCurr = "";
            string _decimalToStr = "";
            List<GetCurrListResult> _currLst = new List<GetCurrListResult>();
            List<GetMthEndRecCountResult> _temp = new List<GetMthEndRecCountResult>();
            try {
                using (SettlementDataContext _dc = new SettlementDataContext(connectionString)) {
                    _temp = _dc.GetMthEndRecCount(pRt.pLocationGrp, pRt.pYearMth, pRt.pLineGrp).ToList();
                    _rtn[0] = _temp.FirstOrDefault().RowNum.ToString();
                    if (!string.IsNullOrEmpty(_temp.FirstOrDefault().wCurrCode)) {
                        _locationCurr = _temp.FirstOrDefault().wCurrCode;
                        if (_locationCurr != "HKD") {
                            _currLst = _dc.GetCurrList(_locationCurr, "", pRt.pYearMth, pRt.pLineGrp).ToList();
                            if (_currLst.Count > 0) {
                                if (_currLst.Where(e => e.wToCurrCode == "HKD").Any()) {
                                    _decimalToStr = (_currLst.Where(q => q.wToCurrCode == "HKD").FirstOrDefault().wFxRate ?? 0).ToString(ConstantString.STR_AMT_FORMAT);
                                    _rtn[1] = Lang.txtSettleByCode + ": " + _locationCurr + " -> HKD " + _decimalToStr + "\n";
                                }
                                _rtn[2] = _currLst.Where(q => q.wToCurrCode == "HKD").FirstOrDefault().wFxRate.ToString();
                                // Foreign to RMD
                                if (_currLst.Where(q => q.wToCurrCode == "CNY").Any()) {
                                    _decimalToStr = (_currLst.Where(q => q.wToCurrCode == "CNY").FirstOrDefault().wFxRate ?? 0).ToString(ConstantString.STR_AMT_FORMAT);
                                    _rtn[1] = _rtn[1] + Lang.txtSettleByRMB + ": " + _locationCurr + " -> CNY " + _decimalToStr;
                                    // RMB to HKD
                                    _currLst = _dc.GetCurrList("CNY", "HKD", pRt.pYearMth, pRt.pLineGrp).ToList();
                                    if (_currLst != null) {
                                        _decimalToStr = (_currLst.Where(q => q.wToCurrCode == "HKD").FirstOrDefault().wFxRateDivide ?? 0).ToString(ConstantString.STR_AMT_FORMAT);
                                        _rtn[1] = _rtn[1] + " -> HKD " + _decimalToStr;
                                    }
                                }
                            }
                        }
                    }
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetMthEndRecCount", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }


        public string spzDelMthEndInfo(spzDelMthEndInfoRt pRt, ref int? pErrCode, ref string pMsg) {
            try {
                using (SettlementDataContext _dc = new SettlementDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _dc.spzDelMthEndInfo(ref pErrCode, ref pMsg, pRt.pCompNo, pRt.pYearMth, pRt.pAgentCodeIn, pRt.pLineGrp, pRt.pLocationGrp, pRt.pProcessDel);
                    if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                        pMsg = "OK";
                    }

                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetMthEndServiceLog", _ex);
                throw new Exception(_ex.Message);
            }
            return pMsg;
        }

        //Add_ErrorLog還沒實現
        public List<GetSettleInstantInfoResult> GetSettleInstantInfo(GetSettleInstantInfoRt pRt, ref string pMsg) {
            List<GetSettleInstantInfoResult> _rtn = new List<GetSettleInstantInfoResult>();
            try {
                using (SettlementDataContext _dc = new SettlementDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    List<eCurrLst> _tempLst = new List<eCurrLst>();
                    _tempLst.AddRange(pRt.pCurrLst.ToList());
                    XElement _XML = null;
                    string _XMLStr = AcsUtils.ToXML<eCurrLst>(_tempLst, "ArrayOfSettlementCurrList", "SettlementCurrList").InnerXml;
                    _XML = XElement.Parse(_XMLStr);
                    _rtn = _dc.GetSettleInstantInfo(pRt.pCompNo, pRt.pDate, pRt.pShift, pRt.pYearMth, pRt.pAgentCodeIn, pRt.pLineGrp, pRt.pCompLst, pRt.pCommRateLst, pRt.pShowType,
                            pRt.pCreateRec, pRt.pMode, pRt.pSettleTranNo, pRt.pUpdBy, pRt.pDeductExpOpt, pRt.pInstantCardCodeIn, pRt.pPaidAtMacau, pRt.pCommToHKDFxRate, pRt.pLocationGrp,
                            pRt.pGlobalPointFxRate, _XML, pRt.pCustomerRid, pRt.pRemark, pRt.pSettleType, pRt.pDrinkRateLst).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetSettleInstantInfo", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        /***
         * 参照20150625版本的数据库写的，和GetSettleInstantInfo并不一样
         * 2015-06-26 by zhouzizheng
         */
        public List<spqGetSettleInstantInfoResult> spqGetSettleInstantInfo(spqGetSettleInstantInfoRt pRt, ref string pMsg) {
            List<spqGetSettleInstantInfoResult> _rtn = new List<spqGetSettleInstantInfoResult>();
            try {
                using (SettlementDataContext _dc = new SettlementDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    // XML1
                    List<eCurrLst> _tempLst = new List<eCurrLst>();
                    _tempLst.AddRange(pRt.pCurrLst.ToList());
                    XElement _XML = null;
                    string _XMLStr = AcsUtils.ToXML<eCurrLst>(_tempLst, "ArrayOfSettlementCurrList", "SettlementCurrList").InnerXml;
                    _XML = XElement.Parse(_XMLStr);
                    // XML2
                    List<eCommRateLst> _tempRateLst = new List<eCommRateLst>();
                    _tempRateLst.AddRange(pRt.pPlayTypeCardLst);
                    XElement _XMLRate = null;
                    string _XMLRateStr = AcsUtils.ToXML<eCommRateLst>(_tempRateLst, "ArrayOfSettlementCurrList", "SettlementCurrList").InnerXml;
                    _XMLRate = XElement.Parse(_XMLRateStr);

                    _rtn = _dc.spqGetSettleInstantInfo(pRt.pCompNo, pRt.pDate, pRt.pShift, pRt.pYearMth, pRt.pAgentCodeIn, pRt.pLineGrp, pRt.pCompLst, pRt.pCommRateLst, pRt.pShowType,
                            pRt.pCreateRec, pRt.pMode, pRt.pSettleTranNo, pRt.pUpdBy, pRt.pDeductExpOpt, pRt.pInstantCardCodeIn, pRt.pPaidAtMacau, pRt.pCommToHKDFxRate, pRt.pLocationGrp,
                            pRt.pGlobalPointFxRate, _XML, pRt.pCustomerRid, pRt.pRemark, pRt.pSettleType, pRt.pDrinkRateLst, pRt.pInstantCardCodeInBPlay, _XMLRate).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("spqGetSettleInstantInfo", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }
        public List<SetSettleInstantResult> SetSettleInstant(SetSettleInstantRt pRt, ref string pMsg) {
            List<SetSettleInstantResult> _rtn = new List<SetSettleInstantResult>();
            try {
                using (SettlementDataContext _dc = new SettlementDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    // XML1
                    List<eCurrLst> _tempLst = new List<eCurrLst>();
                    XElement _XML = null;
                    string _XMLStr;
                    if (pRt.pCurrLst != null) {
                        _tempLst.AddRange(pRt.pCurrLst.ToList());
                        _XML = null;
                        _XMLStr = AcsUtils.ToXML<eCurrLst>(_tempLst, "ArrayOfSettlementCurrList", "SettlementCurrList").InnerXml;
                    } else {
                        _XMLStr = "<ArrayOfSettlementCurrList><SettlementCurrList/></ArrayOfSettlementCurrList>";
                    }
                    _XML = XElement.Parse(_XMLStr);
                    // XML2
                    string _XMLRateStr;
                    XElement _XMLRate = null;
                    List<eCommRateLst> _tempRateLst = new List<eCommRateLst>();
                    if (pRt.pPlayTypeCardLst != null) {
                        _tempRateLst.AddRange(pRt.pPlayTypeCardLst.ToList());
                        _XMLRateStr = AcsUtils.ToXML<eCommRateLst>(_tempRateLst, "ArrayOfSettleCommRateLst", "SettleCommRateLst").InnerXml;
                    } else {
                        _XMLRateStr = "<ArrayOfSettleCommRateLst><SettleCommRateLst/></ArrayOfSettleCommRateLst>";
                    }
                    _XMLRate = XElement.Parse(_XMLRateStr);

                    // XML Selected Company with Currency
                    string _XMLCompCurrencyStr;
                    XElement _XMLCompCurr = null;
                    List<CompCurrencyLst> _tempCompCurrencyLst = new List<CompCurrencyLst>();
                    if (pRt.pCompCurrencyLst != null) {
                        _tempCompCurrencyLst.AddRange(pRt.pCompCurrencyLst.ToList());
                        _XMLCompCurrencyStr = AcsUtils.ToXML<CompCurrencyLst>(_tempCompCurrencyLst, "ArrayOfCompCurrencyLst", "CompCurrencyLst").InnerXml;
                    } else {
                        _XMLCompCurrencyStr = "<ArrayOfCompCurrencyLst><CompCurrencyLst/></ArrayOfCompCurrencyLst>";
                    }
                    _XMLCompCurr = XElement.Parse(_XMLCompCurrencyStr);


                    _rtn = _dc.SetSettleInstant(pRt.pCompNo, pRt.pDate, pRt.pShift, pRt.pYearMth, pRt.pAgentCodeIn, pRt.pLineGrp, pRt.pCompLst, pRt.pCommRateLst, pRt.pShowType,
                            pRt.pCreateRec, pRt.pMode, pRt.pSettleTranNo, pRt.pUpdBy, pRt.pDeductExpOpt, pRt.pInstantCardCodeIn, pRt.pPaidAtMacau, pRt.pCommToHKDFxRate, pRt.pLocationGrp,
                            pRt.pGlobalPointFxRate, _XML, pRt.pCustomerRid, pRt.pRemark, pRt.pSettleType, pRt.pDrinkRateLst, pRt.pInstantCardCodeInBPlay, _XMLRate, _XMLCompCurr, pRt.pCommRateMILst).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetSettleInstant", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }
        public List<SetSettleInstantV2Result> SetSettleInstantV2(SetSettleInstantV2Rt pRt, ref string pMsg) {
            List<SetSettleInstantV2Result> _rtn = new List<SetSettleInstantV2Result>();
            try {
                using (SettlementDataContext _dc = new SettlementDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    // XML1
                    List<eCurrLst> _tempLst = new List<eCurrLst>();
                    XElement _XML = null;
                    string _XMLStr;
                    if (pRt.pCurrLst != null) {
                        _tempLst.AddRange(pRt.pCurrLst.ToList());
                        _XML = null;
                        _XMLStr = AcsUtils.ToXML<eCurrLst>(_tempLst, "ArrayOfSettlementCurrList", "SettlementCurrList").InnerXml;
                    } else {
                        _XMLStr = "<ArrayOfSettlementCurrList><SettlementCurrList/></ArrayOfSettlementCurrList>";
                    }
                    _XML = XElement.Parse(_XMLStr);
                    // XML2
                    //string _XMLRateStr;
                    //XElement _XMLRate = null;
                    //List<eCommRateLstV2> _tempRateLst = new List<eCommRateLstV2>();
                    //if (pRt.pPlayTypeCardLst != null) {
                    //    _tempRateLst.AddRange(pRt.pPlayTypeCardLst.ToList());
                    //    _XMLRateStr = AcsUtils.ToXML<eCommRateLstV2>(_tempRateLst, "ArrayOfSettleCommRateLst", "SettleCommRateLst").InnerXml;
                    //} else {
                    //    _XMLRateStr = "<ArrayOfSettleCommRateLst><SettleCommRateLst/></ArrayOfSettleCommRateLst>";
                    //}
                    //_XMLRate = XElement.Parse(_XMLRateStr);

                    // XML Selected Company with Currency
                    string _XMLCompCurrencyStr;
                    XElement _XMLCompCurr = null;
                    List<CompCurrencyLstV2> _tempCompCurrencyLst = new List<CompCurrencyLstV2>();
                    if (pRt.pCompCurrencyLst != null) {
                        _tempCompCurrencyLst.AddRange(pRt.pCompCurrencyLst.ToList());
                        _XMLCompCurrencyStr = AcsUtils.ToXML<CompCurrencyLstV2>(_tempCompCurrencyLst, "ArrayOfCompCurrencyLstV2", "CompCurrencyLstV2").InnerXml;
                    } else {
                        _XMLCompCurrencyStr = "<ArrayOfCompCurrencyLstV2><CompCurrencyLstV2/></ArrayOfCompCurrencyLstV2>";
                    }
                    _XMLCompCurr = XElement.Parse(_XMLCompCurrencyStr);


                    _rtn = _dc.SetSettleInstantV2(pRt.pCompNo, pRt.pDate, pRt.pShift, pRt.pYearMth, pRt.pAgentCodeIn, pRt.pLineGrp, pRt.pShowType,
                            pRt.pCreateRec, pRt.pMode, pRt.pSettleTranNo, pRt.pUpdBy, pRt.pDeductExpOpt, pRt.pInstantCardCodeIn, pRt.pPaidAtMacau, pRt.pCommToHKDFxRate, pRt.pLocationGrp,
                            pRt.pGlobalPointFxRate, _XML, pRt.pCustomerRid, pRt.pRemark, pRt.pSettleType, pRt.pInstantCardCodeInBPlay, _XMLCompCurr, pRt.pAuthBy,
                            pRt.pCageCodeIn, pRt.pCounter).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetSettleInstantV2", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }
        public List<GetCustomerForSTResult> GetCustomerForST(GetCustomerForSTRt pRt, ref string pMsg) {
            List<GetCustomerForSTResult> _rtn = new List<GetCustomerForSTResult>();
            try {
                using (SettlementDataContext _dc = new SettlementDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetCustomerForST(pRt.pCustomerRid).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetCustomerForST", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public List<GetSettleTranInstantBySettleTranNoResult> GetSettleTranInstantBySettleTranNo(GetSettleTranInstantBySettleTranNoRt pRt, ref string pMsg) {
            List<GetSettleTranInstantBySettleTranNoResult> _rtn = new List<GetSettleTranInstantBySettleTranNoResult>();
            try {
                using (SettlementDataContext _dc = new SettlementDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetSettleTranInstantBySettleTranNo(pRt.pSettleTranNo).ToList();

                    pMsg = "OK";

                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetSettleTranInstantBySettleTranNo", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public List<GetSettleTranInstantResult> GetSettleTranInstant(GetSettleTranInstantRt pRt, ref string pMsg) {
            List<GetSettleTranInstantResult> _rtn = new List<GetSettleTranInstantResult>();
            try {
                using (SettlementDataContext _dc = new SettlementDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetSettleTranInstant(pRt.pYearMth, pRt.pUserLineGrp, pRt.pAgentCodeIn, pRt.pPaidCompNo, pRt.bCageCodeIn, pRt.pAgentCName, pRt.pFromDt,
                            pRt.pToDt, pRt.pType, pRt.pSettleType, pRt.pEliteMember).ToList();

                    pMsg = "OK";

                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetSettleTranInstant", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }
        public List<SetUpdateInstantConfirmPrintOutResult> SetUpdateInstantConfirmPrintOut(SetUpdateInstantConfirmPrintOutRt pRt, ref string pMsg) {
            List<SetUpdateInstantConfirmPrintOutResult> _rtn = new List<SetUpdateInstantConfirmPrintOutResult>();
            try {
                using (SettlementDataContext _dc = new SettlementDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.SetUpdateInstantConfirmPrintOut(pRt.pCompNo, pRt.pDate, pRt.pShift, pRt.pSettleTranNo, pRt.pUpdBy).ToList();
                    pMsg = "OK";

                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetUpdateInstantConfirmPrintOut", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }
        public List<GetSettleInstantPrintOutResult> GetSettleInstantPrintOut(GetSettleInstantPrintOutRt pRt, ref string pMsg) {
            List<GetSettleInstantPrintOutResult> _rtn = new List<GetSettleInstantPrintOutResult>();
            try {
                using (SettlementDataContext _dc = new SettlementDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetSettleInstantPrintOut(pRt.pYearMth, pRt.pLineGrp, pRt.pShowType, pRt.pSettleTranNo, pRt.pLocationGrp).ToList();
                    pMsg = "OK";

                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetSettleInstantPrintOut", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }
        public List<GetSettleInstantPrintOutV2Result> GetSettleInstantPrintOutV2(GetSettleInstantPrintOutV2Rt pRt, ref string pMsg) {
            List<GetSettleInstantPrintOutV2Result> _rtn = new List<GetSettleInstantPrintOutV2Result>();
            try {
                using (SettlementDataContext _dc = new SettlementDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetSettleInstantPrintOutV2(pRt.pYearMth, pRt.pLineGrp, pRt.pShowType, pRt.pSettleTranNo, pRt.pLocationGrp).ToList();
                    pMsg = "OK";

                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetSettleInstantPrintOutV2", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }
        public List<GetSettleInstantRollingResult> GetSettleInstantRolling(GetSettleInstantRollingRt pRt, ref string pMsg) {
            List<GetSettleInstantRollingResult> _rtn = new List<GetSettleInstantRollingResult>();
            try {
                using (SettlementDataContext _dc = new SettlementDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetSettleInstantRolling(pRt.pCompNo, pRt.pDate, pRt.pShift, pRt.pYearMth, pRt.pAgentCodeIn, pRt.pLineGrp, pRt.pUpdBy, pRt.pLocationGrp, pRt.pSettleType).ToList();
                    pMsg = "OK";

                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetSettleInstantRolling", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }
        public List<GetSettleInstantRollingV2Result> GetSettleInstantRollingV2(GetSettleInstantRollingV2Rt pRt, ref string pMsg) {
            List<GetSettleInstantRollingV2Result> _rtn = new List<GetSettleInstantRollingV2Result>();
            try {
                using (SettlementDataContext _dc = new SettlementDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetSettleInstantRollingV2(pRt.pCompNo, pRt.pDate, pRt.pShift, pRt.pYearMth, pRt.pAgentCodeIn, pRt.pLineGrp, pRt.pUpdBy, pRt.pLocationGrp, pRt.pSettleType).ToList();
                    pMsg = "OK";

                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetSettleInstantRollingV2", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public List<GetGroupMarkerSettleResult> GetGroupMarkerSettle(GetGroupMarkerSettleRt pRt, ref string pMsg) {
            List<GetGroupMarkerSettleResult> _rtn = new List<GetGroupMarkerSettleResult>();
            try {
                using (SettlementDataContext _dc = new SettlementDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetGroupMarkerSettle(pRt.pAgentCodeIn, pRt.pCurrCode, pRt.pYearMth, pRt.pStatus, pRt.pLocationGrp, pRt.bPageNum, pRt.bPageSize).ToList();
                    pMsg = "OK";

                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetGroupMarkerSettle", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public List<GetGroupMarkerSettleDtlResult> GetGroupMarkerSettleDtl(GetGroupMarkerSettleRt pRt, ref string pMsg) {
            List<GetGroupMarkerSettleDtlResult> _rtn = new List<GetGroupMarkerSettleDtlResult>();
            try {
                using (SettlementDataContext _dc = new SettlementDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetGroupMarkerSettleDtl(pRt.pAgentCodeIn, pRt.pCurrCode, pRt.pYearMth, pRt.pStatus).ToList();
                    pMsg = "OK";

                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetGroupMarkerSettleDtl", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }


        public List<GetSettleInstantRollingDtlResult> GetSettleInstantRollingDtl(GetSettleInstantRollingDtlRt pRt, ref string pMsg) {
            List<GetSettleInstantRollingDtlResult> _rtn = new List<GetSettleInstantRollingDtlResult>();
            try {
                using (SettlementDataContext _dc = new SettlementDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetSettleInstantRollingDtl(pRt.pLineGrp, pRt.pSettleTranNo).ToList();
                    pMsg = "OK";

                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetSettleInstantRollingDtl", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }
        public long SetUpdateCustomerForSettleTranInstant(SetUpdateCustomerForSettleTranInstantRt pRt, ref string pMsg) {
            try {
                long? _newRowID = 0;
                using (SettlementDataContext _dc = new SettlementDataContext(connectionString)) {
                    _dc.SetUpdateCustomerForSettleTranInstant(pRt.wCustomerCName, pRt.wAgentCodeIn, pRt.wCompNo, pRt.wIDNo, pRt.wUpdBy, pRt.wUpdDt, ref _newRowID);
                    pMsg = "OK";
                    return _newRowID ?? -1;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetUpdateCustomerForSettleTranInstant", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetShiftAuthHasRightResult> GetShiftAuthHasRight(GetShiftAuthHasRighRt pRt, ref string pMsg) {
            List<GetShiftAuthHasRightResult> _result = new List<GetShiftAuthHasRightResult>();
            try {
                using (SettlementDataContext _dc = new SettlementDataContext(connectionString)) {
                    _result = _dc.GetShiftAuthHasRight(pRt.wAuthCompNo, pRt.wDate, pRt.wShift, pRt.wCiphers, pRt.wAuthEntry, pRt.wLineGrp).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetShiftAuthHasRight", _ex);
                throw new Exception(_ex.Message);
            }
            return _result;
        }

        public List<GetAgentCommByDrinkGrpResult> GetAgentCommByDrinkGrp(GetAgentCommByDrinkGrpRt pRt, ref string pMsg) {
            List<GetAgentCommByDrinkGrpResult> _result = new List<GetAgentCommByDrinkGrpResult>();
            try {
                using (SettlementDataContext _dc = new SettlementDataContext(connectionString)) {
                    _result = _dc.GetAgentCommByDrinkGrp(pRt.wYearMth, pRt.wAgentCodeIn, pRt.wLocationGrp).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetAgentCommByDrinkGrp", _ex);
                throw new Exception(_ex.Message);
            }
            return _result;
        }
        public List<GetSettleInstantPointExpenseResult> GetSettleInstantPointExpense(GetSettleInstantPointExpenseRt pRt, ref string pMsg) {
            List<GetSettleInstantPointExpenseResult> _result = new List<GetSettleInstantPointExpenseResult>();
            try {
                using (SettlementDataContext _dc = new SettlementDataContext(connectionString)) {
                    _result = _dc.GetSettleInstantPointExpense(pRt.pYearMth, pRt.pAgentCodeIn, pRt.pLocationGrp, pRt.pLineGrp).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetSettleInstantPointExpense", _ex);
                throw new Exception(_ex.Message);
            }
            return _result;
        }

        public List<GetSettleInstantPointExpense_ByTranNoResult> GetSettleInstantPointExpense_ByTranNo(GetSettleInstantPointExpense_ByTranNoRt pRt, ref string pMsg) {
            List<GetSettleInstantPointExpense_ByTranNoResult> _result = new List<GetSettleInstantPointExpense_ByTranNoResult>();
            try {
                using (SettlementDataContext _dc = new SettlementDataContext(connectionString)) {
                    _result = _dc.GetSettleInstantPointExpense_ByTranNo(pRt.pYearMth, pRt.pAgentCodeIn, pRt.pRollTranNo, pRt.pLineGrp).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetSettleInstantPointExpense_ByTranNo", _ex);
                throw new Exception(_ex.Message);
            }
            return _result;
        }

        public List<GetCustomerByAgentCodeInResult> GetCustomerByAgentCodeIn(GetCustomerByAgentCodeInRt pRt, ref string pMsg) {
            List<GetCustomerByAgentCodeInResult> _result = new List<GetCustomerByAgentCodeInResult>();
            try {
                using (SettlementDataContext _dc = new SettlementDataContext(connectionString)) {
                    _result = _dc.GetCustomerByAgentCodeIn(pRt.pAgentCodeIn, pRt.pRollTranNo, pRt.pGroup, pRt.bPageSize, pRt.bPageNum).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetCustomerByAgentCodeIn", _ex);
                throw new Exception(_ex.Message);
            }
            return _result;
        }

        public List<GetSMSSentSuccessfulResult> GetSMSSentSuccessful(GetSMSSentSuccessfulRt pRt, ref string pMsg) {
            List<GetSMSSentSuccessfulResult> _result = new List<GetSMSSentSuccessfulResult>();
            try {
                using (SettlementDataContext _dc = new SettlementDataContext(connectionString)) {
                    _result = _dc.GetSMSSentSuccessful(pRt.pType, pRt.pReferRid).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetSMSSentSuccessful", _ex);
                throw new Exception(_ex.Message);
            }
            return _result;
        }

        public List<GetSettleInstantSetManilaResult> GetSettleInstantSetManila(GetSettleInstantSetManilaRt pRt, ref string pMsg) {
            List<GetSettleInstantSetManilaResult> _result = new List<GetSettleInstantSetManilaResult>();
            try {
                using (SettlementDataContext _dc = new SettlementDataContext(connectionString)) {
                    _result = _dc.GetSettleInstantSetManila(pRt.pPlayType, pRt.pAgentCodeIn, pRt.pYearMth, pRt.pLocationGrpLst).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetSettleInstantSetManila", _ex);
                throw new Exception(_ex.Message);
            }
            return _result;
        }

        public List<GetSettlePeriodListResult> GetSettlePeriodList(GetSettlePeriodListRt pRt, ref string pMsg) {
            List<GetSettlePeriodListResult> _result = new List<GetSettlePeriodListResult>();
            try {
                using (SettlementDataContext _dc = new SettlementDataContext(connectionString)) {
                    _result = _dc.GetSettlePeriodList(pRt.pCompNo, pRt.pShowType).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetSettlePeriodList", _ex);
                throw new Exception(_ex.Message);
            }
            return _result;
        }

        #region 回贈
        //dbo  schemas name，並且以spa作為前綴的全部不改
        // e.g.  [dbo].[spaDeleteAdjustRollingByTranNo]
        public List<CalcChipTranInterestResult> GetCalcChipTranInterest(GetCalcChipTranInterestRt pRt, ref string reBatchNo, ref int? retCode, ref string pMsg) {
            List<CalcChipTranInterestResult> _rtnList = new List<CalcChipTranInterestResult>();
            try {

                DateTime? pUpdDt = DateTime.UtcNow.AddHours(8);
                Extension.Settlement.CalcChipTranInterestSubmitJobModel _model = new RollsMary.Data.Extension.Settlement.CalcChipTranInterestSubmitJobModel {
                    pYear = pRt.pYear,
                    pMonth = pRt.pMonth,
                    pConfirmUpdate = pRt.pConfirmUpdate,
                    pGenerateData = pRt.pGenerateData,
                    pRowCompNo = pRt.pRowCompNo,
                    pUpdBy = pRt.pUpdBy,
                    pUpdDt = pUpdDt,
                    pAgentCodeIn = pRt.pAgentCodeIn,
                    pUserLineGrp = pRt.pUserLineGrp,
                    pBatchNo = pRt.pBatchNo
                };

                using (SettlementDataContext _dc = new SettlementDataContext(connectionString)) {
                    if (pRt.pConfirmUpdate == "Y") {
                        string _debitCard = string.Empty;
                        if (pRt.pUserLineGrp == "") {
                            //_debitCard = ObjectContext.mSysTable.Where(q => q.wItemCode == "IR_SYSDEBUCTACC").FirstOrDefault().wValue;
                            GetSysTable_ByItemCodeResult sysTable = _dc.GetSysTable_ByItemCode("IR_SYSDEBUCTACC").FirstOrDefault();
                            if (sysTable != null) {
                                _debitCard = sysTable.wValue;
                            }
                        } else {
                            //_debitCard = ObjectContext.mSysTable.Where(q => q.wItemCode == "IR_SYSDEBUCTACC_" + pUserLineGrp).FirstOrDefault().wValue;
                            GetSysTable_ByItemCodeResult sysTable = _dc.GetSysTable_ByItemCode("IR_SYSDEBUCTACC_" + pRt.pUserLineGrp).FirstOrDefault();
                            if (sysTable != null) {
                                _debitCard = sysTable.wValue;
                            }
                        }

                        if (string.IsNullOrEmpty(_debitCard)) {
                            throw new Exception(RollsMary.Share.Resources.Lang.txtMsgCannotFindDebitCard);
                        }
                    }

                    if (pRt.pConfirmUpdate == "Y" || pRt.pGenerateData == "Y") {

                        XElement Xml = null;
                        string _pXMLStr = Transform.ToXML<RollsMary.Data.Extension.Settlement.CalcChipTranInterestSubmitJobModel>(new List<RollsMary.Data.Extension.Settlement.CalcChipTranInterestSubmitJobModel>() { _model }).InnerXml;
                        Xml = XElement.Parse(_pXMLStr);
                        //_dc.SubmitJob(Xml, "spaCalcChipTranInterest", ref retCode, ref pMsg);
                        _dc.SetQueProcsChipIntTmp("CHIPINTGRP", Xml, ref retCode, ref pMsg);
                    } else {
                        //var _q = _dc.CalcChipTranInterest(ref retCode, ref pMsg, pRt.pYear, pRt.pMonth, pRt.pConfirmUpdate, pRt.pGenerateData, pRt.pRowCompNo, pRt.pUpdBy, pUpdDt, 'N', pRt.pAgentCodeIn,
                        //                                           pRt.pUserLineGrp, "", pRt.pBatchNo).ToList();
                        List<CalcChipTranInterestResult> _q = _dc.CalcChipTranInterest(pRt.pYear, pRt.pMonth, pRt.pConfirmUpdate, pRt.pGenerateData, pRt.pRowCompNo, pRt.pRowCageCodeIn, pRt.pUpdBy, pUpdDt, 'N', pRt.pAgentCodeIn,
                                    pRt.pUserLineGrp, "", pRt.pBatchNo, ref reBatchNo, ref retCode, ref pMsg).ToList();
                        if (_q.Any()) {
                            _rtnList = _q.ToList();
                            if (retCode != null) {
                                if (retCode != 0) {
                                    throw new Exception(pMsg);
                                }
                            }
                        } else {
                            _rtnList = new List<CalcChipTranInterestResult>();
                            if (retCode != null) {
                                if (retCode != 0) {
                                    throw new Exception(pMsg);
                                }
                            }
                        }
                    }
                }

                if (pMsg == "") {
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("CalcChipTranInterest", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetChipIntTmpBatchNoResult> GetChipIntTmpBatchNo(GetChipIntTmpBatchNoRt pRt, ref string pMsg) {
            List<GetChipIntTmpBatchNoResult> _rtnList = new List<GetChipIntTmpBatchNoResult>();
            int? retCode = 0;
            try {
                DateTime? pUpdDt = DateTime.UtcNow.AddHours(8);
                Extension.Settlement.GetChipIntTmpBatchNoSubmitJobModel _model = new RollsMary.Data.Extension.Settlement.GetChipIntTmpBatchNoSubmitJobModel {
                    pYear = pRt.pYear,
                    pMonth = pRt.pMonth
                };

                using (SettlementDataContext _dc = new SettlementDataContext(connectionString)) {
                    XElement Xml = null;
                    string _pXMLStr = Transform.ToXML<RollsMary.Data.Extension.Settlement.GetChipIntTmpBatchNoSubmitJobModel>(new List<RollsMary.Data.Extension.Settlement.GetChipIntTmpBatchNoSubmitJobModel>() { _model }).InnerXml;
                    Xml = XElement.Parse(_pXMLStr);
                    //_dc.SubmitJob(Xml, "spaCalcChipTranInterest", ref retCode, ref pMsg);
                    _dc.SetQueProcsChipIntTmpBatchNo("CHIPINTGRP", Xml, ref retCode, ref pMsg);
                }

                if (pMsg == "") {
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("ChipIntTmpBatchNo", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public int? GetChipIntTmpCount(GetChipIntTmpCountRt pRt, ref string pMsg) {
            int? _result = 0;
            try {
                using (SettlementDataContext _dc = new SettlementDataContext(connectionString)) {
                    _dc.GetChipIntTmpCount(pRt.pYear, pRt.pMonth, pRt.pLineGrp, pRt.pLocationGrp, ref _result);
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetChipIntTmpCount", _ex);
                throw new Exception(_ex.Message);
            }
            return _result;
        }

        //public int? GetChipTranForInterestCount(GetChipTranForInterestRt pRt, ref string pMsg) {
        //    int? _result = 0;
        //    try {
        //        using (SettlementDataContext _dc = new SettlementDataContext(connectionString)) {
        //            _result = _dc.GetChipTranForInterest(pRt.pYearMth, pRt.pLineGrp, pRt.pLocationGrp).Count();
        //        }
        //    }
        //    catch (Exception _ex) {
        //        pMsg = _ex.Message;
        //        AcsUtils.WriteEvtLog("GetChipTranForInterestCount", _ex);
        //        throw new Exception(_ex.Message);
        //    }
        //    return _result;
        //}

        public List<GetChipTranForInterestResult> GetChipTranForInterest(GetChipTranForInterestRt pRt, ref string pMsg) {
            List<GetChipTranForInterestResult> _result = new List<GetChipTranForInterestResult>();
            try {
                using (SettlementDataContext _dc = new SettlementDataContext(connectionString)) {
                    _result = _dc.GetChipTranForInterest(pRt.pYearMth, pRt.pLineGrp, pRt.pLocationGrp).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetChipTranForInterest", _ex);
                throw new Exception(_ex.Message);
            }
            return _result;
        }

        public List<GetChipTranForChkDuplicateRunInterestResult> GetChipTranForChkDuplicateRunInterest(GetChipTranForChkDuplicateRunInterestRt pRt, ref string pMsg) {
            List<GetChipTranForChkDuplicateRunInterestResult> _result = new List<GetChipTranForChkDuplicateRunInterestResult>();
            try {
                using (SettlementDataContext _dc = new SettlementDataContext(connectionString)) {
                    _result = _dc.GetChipTranForChkDuplicateRunInterest(pRt.pYearMth, pRt.pLineGrp, pRt.pLocationGrp, pRt.pBatchNo).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetChipTranForChkDuplicateRunInterest", _ex);
                throw new Exception(_ex.Message);
            }
            return _result;
        }

        public List<GetInterestRateResult> GetInterestRate(GetInterestRateRt pRt, ref string pMsg) {
            List<GetInterestRateResult> _result = new List<GetInterestRateResult>();
            try {
                using (SettlementDataContext _dc = new SettlementDataContext(connectionString)) {
                    _result = _dc.GetInterestRate(pRt.pUserLineGrp).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetInterestRate", _ex);
                throw new Exception(_ex.Message);
            }
            return _result;
        }

        public List<GetChipTranInterestResult> GetChipTranInterest(GetChipTranInterestRt pRt, ref string pMsg) {
            List<GetChipTranInterestResult> _result = new List<GetChipTranInterestResult>();
            try {
                using (SettlementDataContext _dc = new SettlementDataContext(connectionString)) {
                    _result = _dc.GetChipTranInterest(pRt.pYearMth, pRt.pUserLineGrp).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetChipTranInterest", _ex);
                throw new Exception(_ex.Message);
            }
            return _result;
        }
        #endregion

        public List<GetAgentByCodeInResult> GetAgentByCodeIn(GetAgentByCodeInRt pRt, ref string pMsg) {
            List<GetAgentByCodeInResult> _result = new List<GetAgentByCodeInResult>();
            try {
                using (SettlementDataContext _dc = new SettlementDataContext(connectionString)) {
                    _result = _dc.GetAgentByCodeIn(pRt.pAgentCodeIn).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetSettlePeriodList", _ex);
                throw new Exception(_ex.Message);
            }
            return _result;
        }

        #region 月結-->贈送積分管理
        public List<GetBonusPointsResult> GetBonusPoints(GetBonusPointsRt pRt, ref string pMsg) {
            List<GetBonusPointsResult> _result = new List<GetBonusPointsResult>();
            try {
                using (SettlementDataContext _dc = new SettlementDataContext(connectionString)) {
                    _result = _dc.GetBonusPoints(pRt.pYearMth, pRt.pAgentCodeIn, pRt.pLineGrp).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetBonusPoints", _ex);
                throw new Exception(_ex.Message);
            }
            return _result;
        }

        public GetBonusPoints_ByRowIDResult GetBonusPoints_ByRowID(RollsMary.Data.RequestModels.GetByRowIdRt pRt, ref string pMsg) {
            GetBonusPoints_ByRowIDResult _rtn = null;
            try {
                using (SettlementDataContext _dc = new SettlementDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetBonusPoints_ByRowID(pRt.RowID).FirstOrDefault();

                    pMsg = "OK";
                    return _rtn;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public long SetBonusPoints(SetBonusPointsRt pRt, ref int? pErrCode, ref string pMsg) {
            long? _rtnRowId = -1;
            try {
                using (SettlementDataContext _dc = new SettlementDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetBonusPoints_ByRowIDResult>(pRt.pData).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _dc.SetBonusPoints(pXML, pRt.bActionType, pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg);
                }
                //pMsg = string.IsNullOrEmpty(pMsg) ? "OK" : pMsg;
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnRowId ?? -1;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }
        #endregion

        public List<GetBonusPointsLogResult> GetBonusPointsLog(GetBonusPointsLogRt pRt, ref string pMsg) {
            List<GetBonusPointsLogResult> _result = new List<GetBonusPointsLogResult>();
            try {
                using (SettlementDataContext _dc = new SettlementDataContext(connectionString)) {
                    _result = _dc.GetBonusPointsLog(pRt.pYearMth, pRt.pStatusA, pRt.pIsApprove, pRt.pLineGrp, pRt.bPageNum, pRt.bPageSize).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetBonusPointsLog", _ex);
                throw new Exception(_ex.Message);
            }
            return _result;
        }

        public int SetBonusPointsLog(SetBonusPointsLogRt pRt, ref int? pErrCode, ref string pMsg) {
            int? _rtnRowId = 0;
            try {
                using (SettlementDataContext _dc = new SettlementDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetBonusPointsLogResult>(pRt.wLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _rtnRowId = _dc.SetBonusPointsLog(pXML, pRt.bActionType, pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg);
                }
                //pMsg = string.IsNullOrEmpty(pMsg) ? "OK" : pMsg;
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnRowId ?? -1;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public int GenBonusPoints(GenBonusPointsRt pRt, ref string pMsg) {
            int? _rtnRowId = 1;
            try {
                pMsg = "OK";
                using (SettlementDataContext _dc = new SettlementDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    GenBonusPointsResult result = _dc.GenBonusPoints(pRt.pYearMth, pRt.pCompNo, pRt.pCageCodeIn).FirstOrDefault();
                    if (result != null && result.wResult != "Successful") {
                        pMsg = result.wResult;
                    }
                }

                return _rtnRowId ?? -1;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetComplexCommSummaryResult> GetComplexCommSummary(GetComplexCommSummaryRt pRt, ref string pMsg) {
            List<GetComplexCommSummaryResult> _result = new List<GetComplexCommSummaryResult>();
            try {
                using (SettlementDataContext _dc = new SettlementDataContext(connectionString_rpt)) {
                    _result = _dc.GetComplexCommSummary(pRt.pYearMth, pRt.pUserLineGrp, pRt.pAgentCodeIn, pRt.pAgentCName, pRt.pPaidCompNo, pRt.pPaidDtFrom, pRt.pPaidDtTo, pRt.pStatus, pRt.pShowType, pRt.pIsTryRun).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetComplexCommSummary", _ex);
                throw new Exception(_ex.Message);
            }
            return _result;
        }

        public List<GeteSettleTranAdditionalFeeResult> GeteSettleTranAdditionalFee(GeteSettleTranAdditionalFeeRt pRt, ref string pMsg) {
            List<GeteSettleTranAdditionalFeeResult> _result = new List<GeteSettleTranAdditionalFeeResult>();
            try {
                using (SettlementDataContext _dc = new SettlementDataContext(connectionString)) {
                    _result = _dc.GeteSettleTranAdditionalFee(pRt.pRowID, pRt.pYearMth, pRt.pCurrCode, pRt.pAgentCodeIn, pRt.pTop, pRt.bPageNum, pRt.bPageSize).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GeteSettleTranAdditionalFee", _ex);
                throw new Exception(_ex.Message);
            }
            return _result;
        }

        public List<SetProcesseSettleTranAdditionalFeeResult> SetProcesseSettleTranAdditionalFee(SetProcesseSettleTranAdditionalFeeRt pRt, ref int? pErrCode, ref string pMsg, ref long? pReturnRID) {
            List<SetProcesseSettleTranAdditionalFeeResult> _result = new List<SetProcesseSettleTranAdditionalFeeResult>();
            try {
                using (SettlementDataContext _dc = new SettlementDataContext(connectionString)) {
                    _result = _dc.SetProcesseSettleTranAdditionalFee(pRt.pActionType, pRt.pJsonData, ref pErrCode, ref pMsg, ref pReturnRID).ToList();
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetProcesseSettleTranAdditionalFee", _ex);
                throw new Exception(_ex.Message);
            }
            return _result;
        }


        public List<GetSettleTranComplexLstResult> GetSettleTranComplexLst(GetSettleTranComplexRt pRt, ref string pMsg) {
            List<GetSettleTranComplexLstResult> _result = new List<GetSettleTranComplexLstResult>();
            try {
                using (SettlementDataContext _dc = new SettlementDataContext(connectionString_rpt)) {
                    _result = _dc.GetSettleTranComplexLst(pRt.pYearMth, pRt.pUserLineGrp, pRt.pAgentCodeIn, pRt.pAgentCName, pRt.pPaidCompNo, pRt.pPaidCageCodeIn, pRt.pPaidDtFrom, pRt.pPaidDtTo, pRt.pStatus, pRt.pShowType, pRt.pIsTryRun, pRt.bSort, pRt.bPageSize, pRt.bPageNum, ref pMsg).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetSettleTranComplexLst", _ex);
                throw new Exception(_ex.Message);
            }
            return _result;
        }

        public List<GetSettleTranMgmDtlResult> GetSettleTranMgmDtl(GetSettleTranMgmDtlRt pRt, ref string pMsg) {
            List<GetSettleTranMgmDtlResult> _rtnList = new List<GetSettleTranMgmDtlResult>();
            try {
                using (SettlementDataContext _dc = new SettlementDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetSettleTranMgmDtl(pRt.pAgentCodeIn, pRt.pYearMth, pRt.pGuid).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetSettleTranMgmDtl", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public string GetDefaultInstantCardByAgentCodeIn(GetInstantCardRt pRt, ref string pMsg) {
            string _rtn = string.Empty;
            try {
                using (SettlementDataContext _dc = new SettlementDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetDefaultInstantCardByAgentCodeIn(pRt.pAgentCodeIn).FirstOrDefault().wValue;
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetDefaultInstantCardByAgentCodeIn", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }


        public List<SetSettleTranPaidResult> SetSettleTranPaid(SetSettleTranPaidRt pRt, ref int? pErrCode, ref string pMsg) {
            List<SetSettleTranPaidResult> _rtnList = new List<SetSettleTranPaidResult>();
            try {
                using (SettlementDataContext _dc = new SettlementDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML_Settle = null;
                    XElement pXML_IOUTran = null;

                    string _pXMLStr_Settle = Transform.ToXML<GetSettleTranMgmDtlResult>(pRt.pSettleTranMgmDtlLst).InnerXml;
                    _pXMLStr_Settle = _pXMLStr_Settle.Replace("Record", "SettleTran");
                    pXML_Settle = XElement.Parse(_pXMLStr_Settle);

                    pXML_IOUTran = XElement.Parse("<DataSet />");

                    _rtnList = _dc.SetSettleTranPaid(pXML_Settle, pXML_IOUTran, pRt.pTryRun, pRt.pIsTransfer, pRt.bMainCompNo, pRt.bMainCageCodeIn, pRt.pSettleTranGuid, pRt.pStoreCard, pRt.pSettleMth, pRt.pDepositor, pRt.pCustomerRid, pRt.pRemark, pRt.pUpdBy, pRt.pAuthBy, pRt.pCentralUpdBy, pRt.pIVRAuthBy, pRt.pIVRAuthDt, pRt.pIsSettleCurExp, pRt.pGUID, pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();
                    //pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetSettleTranPaid", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetSettleTranByGuid_ForUpdateResult> GetSettleTranByGuid(GetSettleTranByGuidRt pRt, ref string pMsg) {
            List<GetSettleTranByGuid_ForUpdateResult> _rtnList = new List<GetSettleTranByGuid_ForUpdateResult>();
            try {
                using (SettlementDataContext _dc = new SettlementDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    _rtnList = _dc.GetSettleTranByGuid_ForUpdate(pRt.pGuid, pRt.pIsTryRun).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetSettleTranByGuid", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public SetPenaltyCentreResult SetPenaltyCentre(SetPenaltyCentreRt pRt, ref int? pErrCode, ref string pMsg) {
            SetPenaltyCentreResult _rtnList;
            try {
                using (SettlementDataContext _dc = new SettlementDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetIOUPenalty_ByRowIDResult>(pRt.pData).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);

                    XElement pXMLDtl = null;
                    string _pXMLDtlStr = Transform.ToXML<GetIOUPenaltyDailyDtlResult>(pRt.pDataDtl).InnerXml;
                    pXMLDtl = XElement.Parse(_pXMLDtlStr);
                    //throw new Exception("test");

                    string _pRtnRemark = "";
                    _rtnList = _dc.SetPenaltyCentre(pXML, pXMLDtl, pRt.bActionType, pRt.bMainCompNo, pRt.bMainCageCodeIn, pRt.bMainCounter, 'Y', pRt.pUpdBy, pRt.pAuthBy, null, null, "N", ref pErrCode, ref pMsg, ref _pRtnRemark).FirstOrDefault();
                    if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                        pMsg = "OK";
                    }
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetProcessIOUPenalty", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetMthEndFxRateResult> GetMthEndFxRate(GetMthEndFxRateRt pRt, ref string pMsg) {
            List<GetMthEndFxRateResult> _rtnList = new List<GetMthEndFxRateResult>();
            try {
                using (SettlementDataContext _dc = new SettlementDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetMthEndFxRate(pRt.pLocationGrp, pRt.pSettlePeriod, pRt.pAgentCodeIn, pRt.pGenRec, pRt.pType, pRt.pCurrCode).ToList();

                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetMthEndFxRate", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }


        public List<GetOutstandingBFPointListByAgent_SettlementResult> GetOutstandingBFPointListByAgent_Settlement(GetOutstandingBFPointListByAgent_SettlementRt pRt, ref string pMsg) {
            List<GetOutstandingBFPointListByAgent_SettlementResult> _rtnList = new List<GetOutstandingBFPointListByAgent_SettlementResult>();
            try {
                using (SettlementDataContext _dc = new SettlementDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetOutstandingBFPointListByAgent_Settlement(pRt.pAgentCodeIn, pRt.pYearMth).ToList();

                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetOutstandingBFPointListByAgent_Settlement", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<SetMthEndFxRateResult> SetMthEndFxRate(SetMthEndFxRateRt pRt, ref int? pErrCode, ref string pMsg) {
            List<SetMthEndFxRateResult> _rtnLst = null;
            try {
                using (SettlementDataContext _dc = new SettlementDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement XML = null;
                    string _pStrXML = Transform.ToXML<GetMthEndFxRateResult>(pRt.pData).InnerXml;
                    XML = XElement.Parse(_pStrXML);
                    _rtnLst = _dc.SetMthEndFxRate(XML, pRt.pSettlePeriod, pRt.pLocationGrp, pRt.bActionType, pRt.bMainCompNo, pRt.pType, pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();
                    if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                        pMsg = "OK";
                    }
                    return _rtnLst;
                }
            } catch (Exception _ex) {
                pMsg = (_ex.Message ?? "") + (pMsg ?? "");
                AcsUtils.WriteEvtLog("SetMthEndFxRate", _ex);
                throw new Exception(_ex.Message);
            }
        }


        public List<SetSettleTranAdminModeResult> SetSettleTranAdminMode(SetSettleTranAdminModeRt pRt, ref int? pErrCode, ref string pMsg) {
            List<SetSettleTranAdminModeResult> _rtnLst = null;
            try {
                using (SettlementDataContext _dc = new SettlementDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement XML = null;
                    string _pStrXML = Transform.ToXML<SetSettleTranAdminModeResult>(pRt.pData).InnerXml;
                    XML = XElement.Parse(_pStrXML);
                    _rtnLst = _dc.SetSettleTranAdminMode(XML, pRt.bActionType, pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();
                    if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                        pMsg = "OK";
                    }
                    return _rtnLst;
                }
            } catch (Exception _ex) {
                pMsg = (_ex.Message ?? "") + (pMsg ?? "");
                AcsUtils.WriteEvtLog("SetSettleTranAdminMode", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetIOUTran_RemainResult> GetIOUTran_Remain(GetIOUTran_RemainRt pRt, ref string pMsg) {
            List<GetIOUTran_RemainResult> _rtnList = new List<GetIOUTran_RemainResult>();
            try {
                using (SettlementDataContext _dc = new SettlementDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetIOUTran_Remain(pRt.pRefNo, pRt.pType, pRt.pLineGrp).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetIOUTran_Remain", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }


        #region 月結-->積分調整管理
        public List<GetBFTranLstResult> GetBFTranLst(GetBFTranLstRt pRt, ref string pMsg) {
            List<GetBFTranLstResult> _result = new List<GetBFTranLstResult>();
            try {
                using (SettlementDataContext _dc = new SettlementDataContext(connectionString)) {
                    _result = _dc.GetBFTranLst(pRt.pCompLocation, pRt.pCompLocationGrp, pRt.pCurrCode, pRt.pIsShare, pRt.pPointType, pRt.pAgentCodeIn, pRt.pYearMth).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetBFTranLst", _ex);
                throw new Exception(_ex.Message);
            }
            return _result;
        }

        public GetBFTranTransfer_ByRowIDResult GetBFTranTransfer_ByRowID(RollsMary.Data.RequestModels.GetByRowIdRt pRt, ref string pMsg) {
            GetBFTranTransfer_ByRowIDResult _rtn = null;
            try {
                using (SettlementDataContext _dc = new SettlementDataContext(connectionString)) {
                    _rtn = _dc.GetBFTranTransfer_ByRowID(pRt.RowID).ToList().FirstOrDefault();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetBFTranTransfer_ByRowID", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public List<GetBFTranTransferLstResult> GetBFTranTransferLst(GetBFTranTransferLstRt pRt, ref string pMsg) {
            List<GetBFTranTransferLstResult> _result = new List<GetBFTranTransferLstResult>();
            try {
                using (SettlementDataContext _dc = new SettlementDataContext(connectionString)) {
                    _result = _dc.GetBFTranTransferLst(pRt.pCompLocation, pRt.pCompLocationGrp, pRt.pFrAgentCodeIn, pRt.pToAgentCodeIn, pRt.pYearMth, pRt.pCurrCode, pRt.pIsShare, pRt.pPointType, pRt.pLineGrp, pRt.bSort, pRt.bPageNum, pRt.bPageSize).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetBFTranTransferLst", _ex);
                throw new Exception(_ex.Message);
            }
            return _result;
        }

        public int SetProcessBFTranTransfer(SetProcessBFTranTransferRt pRt, ref int? pErrCode, ref string pMsg) {
            int? _rtnRowId = 0;
            try {
                using (SettlementDataContext _dc = new SettlementDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    if (pRt.wLst != null) {
                        foreach (GetBFTranTransfer_ByRowIDResult _result in pRt.wLst) {
                            if (pRt.bActionType == 'I') {
                                _result.wCurDateTime = DateTime.UtcNow.AddHours(8);
                            }
                            _result.wUpdDt = DateTime.UtcNow.AddHours(8);
                        }
                    }
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetBFTranTransfer_ByRowIDResult>(pRt.wLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _rtnRowId = _dc.SetProcessBFTranTransfer(pXML, pRt.bActionType, pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg);
                }
                //pMsg = string.IsNullOrEmpty(pMsg) ? "OK" : pMsg;
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnRowId ?? -1;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetProcessBFTranTransfer", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetBFTran_ByGuidResult> GetBFTran_ByGuid(GetBFTran_ByGuidRt pRt, ref string pMsg) {
            List<GetBFTran_ByGuidResult> _result = new List<GetBFTran_ByGuidResult>();
            try {
                using (SettlementDataContext _dc = new SettlementDataContext(connectionString)) {
                    _result = _dc.GetBFTran_ByGuid(pRt.pGuid).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetBFTran_ByGuid", _ex);
                throw new Exception(_ex.Message);
            }
            return _result;
        }
        #endregion
        #region 綜合出糧-->找本月消費
        public List<GetSettleTranExpenseResult> GetSettleTranExpense(GetSettleTranExpenseRt pRt, ref string pMsg) {
            List<GetSettleTranExpenseResult> _result = new List<GetSettleTranExpenseResult>();
            try {
                using (SettlementDataContext _dc = new SettlementDataContext(connectionString)) {
                    _result = _dc.GetSettleTranExpense(pRt.pYearMth, pRt.pAgentCodeIn, pRt.pLineGrp).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetSettleTranExpense", _ex);
                throw new Exception(_ex.Message);
            }
            return _result;
        }
        #endregion

        public List<SetGroupMarkerTradeResult> SetGroupMarkerTrade(SetGroupMarkerTradeRt pRt, ref int? pErrCode, ref string pMsg) {
            List<SetGroupMarkerTradeResult> _resultList = null;
            try {
                using (SettlementDataContext _dc = new SettlementDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _resultList = _dc.SetGroupMarkerTrade(pRt.bMainCompNo, pRt.pCompNo, pRt.bMainCageCodeIn, pRt.bMainCounter, pRt.bCageCodeIn, pRt.pRowID, pRt.pUpdBy, pRt.pAuthBy, pRt.pTryRun, ref pErrCode, ref pMsg).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _resultList;

            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetGroupMarkerTrade", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public void SetSettleItemSet_Special(SetSettleItemSet_SpecialRt pRt, ref int? pErrCode, ref string pMsg) {
            try {
                using (SettlementDataContext _dc = new SettlementDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _dc.SetSettleItemSet_Special(pRt.pLocationGrp, pRt.pAgentCodeIn, pRt.pCurrCode, pRt.pChipCode, pRt.pPlayType, pRt.pUpdBy, pRt.pUpdDt, pRt.pSpecificCommissionApplicationRID, ref pErrCode, ref pMsg);
                    if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                        pMsg = "OK";
                    }
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetSettleItemSet_Special", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public string GetEasyBetMthEndInfo(GetEasyBetMthEndInfoRt pRt, ref string pMsg) {
            Dictionary<string, string> _dict = new Dictionary<string, string>();
            string _res = string.Empty;
            string _syncURL = string.Empty;
            string _errMsg = string.Empty;

            using (SettlementDataContext _dc = new SettlementDataContext(connectionString)) {
                _dc.CommandTimeout = 180;

                _syncURL = _dc.GetSysTable_ByItemCode("Telebet_API_URL").Select(s => s.wValue).FirstOrDefault();
                try {
                    _syncURL += "/api/V2/Rollex/GetMemberSessionListForSettleByMonth";

                    _dict.Add("SettleMonth", pRt.pYearMth);

                    _res = Utils.PostDataToREST_SCMV2(_syncURL, Utils.CreateFormattedPostRequest(_dict), 30000);
                    if (!_res.StartsWith("[Err]")) {
                        return _res;
                    } else {
                        return "";
                    }
                } catch (Exception ex) {
                    AcsUtils.WriteEvtLog("GetEasyBetMthEndInfo", ex);
                    return "";
                }
                //_dc.WriteApiLog(99, "PreFundInComplete", _syncURL, Utils.CreateFormattedPostRequest(_dict), "O", "RollsMary", _res, 0, pTelebetTranDtlRid, "C", DateTime.UtcNow.AddHours(8), "", ref __errorCode, ref __errMsg);

            }
        }

        public void SetEasyBetMthEndInfo(List<SCM_GetTelebetTranInfo_EasyBetResult> pDataList, string pYearMth, ref string pMsg) {
            int? _errCode = 0;

            using (SettlementDataContext _dc = new SettlementDataContext(connectionString)) {
                _dc.CommandTimeout = 180;

                try {
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<SCM_GetTelebetTranInfo_EasyBetResult>(pDataList).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);

                    _dc.SetTelebetTranInfo_EasyBet(pXML, null, pYearMth, 'I', 10, "", ref _errCode, ref pMsg);

                } catch (Exception ex) {
                    AcsUtils.WriteEvtLog("SetEasyBetMthEndInfo", ex);
                }
            }
        }

        public List<GetServiceLogResult> GetServiceLog(GetServiceLogRt pRt, ref string pMsg) {
            List<GetServiceLogResult> _rtn = new List<GetServiceLogResult>();
            try {
                using (SettlementDataContext _dc = new SettlementDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetServiceLog(pRt.pLocationGrp, pRt.pYearMth, pRt.pLineGrp, pRt.pAgentCodeIn, pRt.pProcessName).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetServiceLog", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public List<SetServiceLogResult> SetServiceLog(SetServiceLogRt pRt, ref int? pErrCode, ref string pMsg) {
            List<SetServiceLogResult> _rtnLst = null;
            try {
                using (SettlementDataContext _dc = new SettlementDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement XML = null;
                    string _pStrXML = Transform.ToXML<GetServiceLogResult>(pRt.pData).InnerXml;
                    XML = XElement.Parse(_pStrXML);
                    _rtnLst = _dc.SetServiceLog(XML, pRt.bActionType, pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();
                    if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                        pMsg = "OK";
                    }
                    return _rtnLst;
                }
            } catch (Exception _ex) {
                pMsg = (_ex.Message ?? "") + (pMsg ?? "");
                AcsUtils.WriteEvtLog("SetServiceLog", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public void SetEasyBetMthEndSettle(SetEasyBetMthEndSettleRt pRt, ref string reBatchNo, ref int? retCode, ref string pMsg) {
            try {

                DateTime? pUpdDt = DateTime.UtcNow.AddHours(8);
                Extension.Settlement.SetEasyBetMthEndSettleModel _model = new RollsMary.Data.Extension.Settlement.SetEasyBetMthEndSettleModel {
                    pYearMth = pRt.pYearMth,
                    pUpdBy = pRt.pUpdBy,
                    pUpdDt = pUpdDt
                };

                using (SettlementDataContext _dc = new SettlementDataContext(connectionString)) {

                    _dc.SetQueProcsEasyBetSettle(pRt.bMainCompNo, pRt.bMainCageCodeIn, pRt.bMainCounter, "", pRt.pYearMth, pRt.pUpdBy, ref retCode, ref pMsg);
                }

                if (pMsg == "") {
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("EasyBetMthEndSettle", _ex);
                throw new Exception(_ex.Message);
            }
        }

        #region 即出V3
        public List<GetSettleInstantCommSetLstResult> GetSettleInstantCommSetLst(GetSettleInstantCommSetLstRt pRt, ref string pMsg) {
            List<GetSettleInstantCommSetLstResult> _rtnList = new List<GetSettleInstantCommSetLstResult>();
            try {
                using (SettlementDataContext _dc = new SettlementDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetSettleInstantCommSetLst(pRt.pLocation, pRt.pCompNo, pRt.pCageCodeIn, pRt.pAgentCodeIn, pRt.pIncludeDownLine, pRt.pType, pRt.pSettleType, pRt.pCurrCode, pRt.pChipCode, pRt.pPlayType).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetSettleInstantCommSetLst", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public void SetSettleInstantCommSet(SetSettleInstantCommSetRt pRt, ref int? pErrCode, ref string pMsg) {
            using (SettlementDataContext _dc = new SettlementDataContext(connectionString)) {
                _dc.CommandTimeout = 15;

                try {
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetSettleInstantCommSetLstResult>(pRt.pData).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);

                    _dc.SetSettleInstantCommSet(pXML, pRt.bMainCompNo, string.Empty, ref pErrCode, ref pMsg);

                } catch (Exception ex) {
                    AcsUtils.WriteEvtLog("SetSettleInstantCommSet", ex);
                }
            }
        }

        public void SetSettleInstantCommSetProcess(SetSettleInstantCommSetProcessRt pRt, ref int? pErrCode, ref string pMsg) {
            using (SettlementDataContext _dc = new SettlementDataContext(connectionString)) {
                _dc.CommandTimeout = 15;

                try {
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetSettleInstantCommSetLstResult>(pRt.pData).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);

                    _dc.SetSettleInstantCommSetProcess(pXML, pRt.bMainCompNo, ref pErrCode, ref pMsg);

                } catch (Exception ex) {
                    AcsUtils.WriteEvtLog("SetSettleInstantCommSetProcess", ex);
                }
            }
        }

        public List<GetSettleInstantCardSetLstResult> GetSettleInstantCardSetLst(GetSettleInstantCardSetLstRt pRt, ref string pMsg) {
            List<GetSettleInstantCardSetLstResult> _rtnList = new List<GetSettleInstantCardSetLstResult>();
            try {
                using (SettlementDataContext _dc = new SettlementDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetSettleInstantCardSetLst(string.Empty, pRt.pType).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetIOUTran_Remain", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public void SetSettleInstantCardSet(SetSettleInstantCardSetRt pRt, ref int? pErrCode, ref string pMsg) {
            using (SettlementDataContext _dc = new SettlementDataContext(connectionString)) {
                _dc.CommandTimeout = 15;

                try {
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetSettleInstantCardSetLstResult>(pRt.pData).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);

                    _dc.SetSettleInstantCardSet(pXML, pRt.bMainCompNo, string.Empty, ref pErrCode, ref pMsg);

                } catch (Exception ex) {
                    AcsUtils.WriteEvtLog("SetSettleInstantCardSet", ex);
                }
            }
        }

        public void SetSettleInstantCardSetProcess(SetSettleInstantCardSetProcessRt pRt, ref int? pErrCode, ref string pMsg) {
            using (SettlementDataContext _dc = new SettlementDataContext(connectionString)) {
                _dc.CommandTimeout = 15;

                try {
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetSettleInstantCardSetLstResult>(pRt.pData).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);

                    _dc.SetSettleInstantCardSetProcess(pXML, pRt.bMainCompNo, ref pErrCode, ref pMsg);

                } catch (Exception ex) {
                    AcsUtils.WriteEvtLog("SetSettleInstantCardSetProcess", ex);
                }
            }
        }

        public List<GetSettleInstantRollingV3Result> GetSettleInstantRollingV3(GetSettleInstantRollingV3Rt pRt, ref string pMsg) {
            List<GetSettleInstantRollingV3Result> _rtn = new List<GetSettleInstantRollingV3Result>();
            try {
                using (SettlementDataContext _dc = new SettlementDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetSettleInstantRollingV3(pRt.pCompNo, pRt.pCageCodeIn, pRt.pDate, pRt.pShift, pRt.pYearMth, pRt.pAgentCodeIn, pRt.pLineGrp, pRt.pUpdBy, pRt.pLocationGrp, pRt.pSettleType).ToList();
                    pMsg = "OK";

                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetSettleInstantRollingV3", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public List<GetSettleInstantRollingV3_ByTranNoResult> GetSettleInstantRollingV3_ByTranNo(GetSettleInstantRollingV3_ByTranNoRt pRt, ref string pMsg) {
            List<GetSettleInstantRollingV3_ByTranNoResult> _rtn = new List<GetSettleInstantRollingV3_ByTranNoResult>();
            try {
                using (SettlementDataContext _dc = new SettlementDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetSettleInstantRollingV3_ByTranNo(pRt.pCompNo, pRt.pCageCodeIn, pRt.pDate, pRt.pYearMth, pRt.pAgentCodeIn, pRt.pRollTranNo, pRt.pLineGrp, pRt.pUpdBy, pRt.pLocationGrp, pRt.pSettleType).ToList();
                    pMsg = "OK";

                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetSettleInstantRollingV3_ByTranNo", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public List<GetSettleInstantCardSetLst_ByAgentResult> GetSettleInstantCardSetLst_ByAgent(GetSettleInstantCardSetLst_ByAgentRt pRt, ref string pMsg) {
            List<GetSettleInstantCardSetLst_ByAgentResult> _rtn = new List<GetSettleInstantCardSetLst_ByAgentResult>();
            try {
                using (SettlementDataContext _dc = new SettlementDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetSettleInstantCardSetLst_ByAgent(pRt.pAgentCodeIn, pRt.pLocationGrp, pRt.pSettleType).ToList();
                    pMsg = "OK";

                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetSettleInstantCardSetLst_ByAgent", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public List<SetSettleInstantV3Result> SetSettleInstantV3(SetSettleInstantV3Rt pRt, ref string pMsg) {
            List<SetSettleInstantV3Result> _rtn = new List<SetSettleInstantV3Result>();
            try {
                using (SettlementDataContext _dc = new SettlementDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    XElement _pCurrXML = XElement.Parse(string.IsNullOrEmpty(pRt.pCurrLst) ? "<CurrList><Curr/></CurrList>" : pRt.pCurrLst);
                    XElement _pCommXML = XElement.Parse(string.IsNullOrEmpty(pRt.pCommLst) ? "<CommSetLst><CommSet/></CommSetLst>" : pRt.pCommLst);

                    _rtn = _dc.SetSettleInstantV3(pRt.pCompNo, pRt.pCageCodeIn, pRt.pDate, pRt.pShift, pRt.pYearMth, pRt.pAgentCodeIn, pRt.pLineGrp, pRt.pShowType,
                        pRt.pCreateRec, pRt.pMode, pRt.pSettleTranNo, pRt.pUpdBy, pRt.pDeductExpOpt, pRt.pInstantCardCodeIn, pRt.pLocationGrp, pRt.pGlobalPointFxRate,
                        pRt.pCustomerRid, pRt.pAuthBy, pRt.pCounter, pRt.pRemark, pRt.pSettleType, pRt.pHavePoint, _pCurrXML, _pCommXML, pRt.pGuid).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetSettleInstantV3", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public List<SetSettleInstantV3_ByTranNoResult> SetSettleInstantV3_ByTranNo(SetSettleInstantV3_ByTranNoRt pRt, ref string pMsg) {
            List<SetSettleInstantV3_ByTranNoResult> _rtn = new List<SetSettleInstantV3_ByTranNoResult>();
            try {
                using (SettlementDataContext _dc = new SettlementDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    XElement _pCurrXML = XElement.Parse(string.IsNullOrEmpty(pRt.pCurrLst) ? "<CurrList><Curr/></CurrList>" : pRt.pCurrLst);
                    XElement _pCommXML = XElement.Parse(string.IsNullOrEmpty(pRt.pCommLst) ? "<CommSetLst><CommSet/></CommSetLst>" : pRt.pCommLst);

                    _rtn = _dc.SetSettleInstantV3_ByTranNo(pRt.pCompNo, pRt.pCageCodeIn, pRt.pDate, pRt.pShift, pRt.pYearMth, pRt.pAgentCodeIn, pRt.pLineGrp, pRt.pShowType,
                        pRt.pCreateRec, pRt.pMode, pRt.pSettleTranNo, pRt.pUpdBy, pRt.pDeductExpOpt, pRt.pInstantCardCodeIn, pRt.pLocationGrp, pRt.pGlobalPointFxRate,
                        pRt.pCustomerRid, pRt.pAuthBy, pRt.pCounter, pRt.pRemark, pRt.pSettleType, pRt.pHavePoint, _pCurrXML, _pCommXML, pRt.pGuid).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetSettleInstantV3_ByTranNo", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public List<GetChip_ByCompNoResult> GetChip_ByCompNo(GetChip_ByCompNoRt pRt, ref string pMsg) {
            List<GetChip_ByCompNoResult> _rtnList = new List<GetChip_ByCompNoResult>();
            try {
                using (SettlementDataContext _dc = new SettlementDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetChip_ByCompNo(pRt.pCompNo).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetChip_ByCompNo", _ex);
                throw new Exception(_ex.Message);
            }

            return _rtnList;
        }

        public List<GetOutLineSettleItemSetResult> GetOutLineSettleItemSet(GetOutLineSettleItemSetRt pRt, ref string pMsg) {
            List<GetOutLineSettleItemSetResult> _rtnList = new List<GetOutLineSettleItemSetResult>();
            try {
                using (SettlementDataContext _dc = new SettlementDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetOutLineSettleItemSet(pRt.pCompNo, pRt.pCageCodeIn, pRt.pYearMth, pRt.pRollTypeCode, pRt.pPlayTypeCode, pRt.pChipCode,
                        pRt.pCurrCode, pRt.pType, pRt.pStatus, pRt.pAgentCodeIn, pRt.pAgentSrcMode, pRt.pAgentCName, pRt.pAgentEName, pRt.pTel,
                        pRt.pLang, pRt.pOpenFrDate, pRt.pOpenToDate, pRt.pCommRate, pRt.pDrinkRate, pRt.pRollingOnly, pRt.pLineGrp).ToList();

                    pMsg = "OK";

                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetOutLineSettleItemSet", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }
        #endregion

        public List<GetSettleTranMthForOpenTranRequestResult> GetSettleTranMthForOpenTranRequest(GetSettleTranMthForOpenTranRequestRt pRt, ref string pMsg) {
            List<GetSettleTranMthForOpenTranRequestResult> _result = new List<GetSettleTranMthForOpenTranRequestResult>();
            try {
                using (SettlementDataContext _dc = new SettlementDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _result = _dc.GetSettleTranMthForOpenTranRequest(pRt.pAgentCodeIn, pRt.pYearMthFrom, pRt.pYearMthTo, pRt.pPaidCompNo, pRt.pPaidCageCodeIn, pRt.bPageSize, pRt.bPageNum).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetSettleTranMthForOpenTranRequest", _ex);
                throw new Exception(_ex.Message);
            }
            return _result;
        }

        public List<GetSettleTranComplexLst_HKDResult> GetSettleTranComplexLst_HKD(GetSettleTranComplexRt pRt, ref string pMsg) {
            List<GetSettleTranComplexLst_HKDResult> _result = new List<GetSettleTranComplexLst_HKDResult>();
            try {
                using (SettlementDataContext _dc = new SettlementDataContext(connectionString_rpt)) {
                    _result = _dc.GetSettleTranComplexLst_HKD(pRt.pYearMth, pRt.pUserLineGrp, pRt.pAgentCodeIn, pRt.pAgentCName, pRt.pPaidCompNo, pRt.pPaidCageCodeIn, pRt.pPaidDtFrom, pRt.pPaidDtTo, pRt.pStatus, pRt.pShowType, pRt.pIsTryRun, pRt.bSort, pRt.bPageSize, pRt.bPageNum, ref pMsg).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetSettleTranComplexLst_HKD", _ex);
                throw new Exception(_ex.Message);
            }
            return _result;
        }
        public List<GetSettleInstant_ChipTranGuidResult> GetSettleInstant_ChipTranGuid(GetSettleInstant_ChipTranGuidRt pRt, ref string pMsg) {
            List<GetSettleInstant_ChipTranGuidResult> _rtn = new List<GetSettleInstant_ChipTranGuidResult>();
            try {
                using (SettlementDataContext _dc = new SettlementDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetSettleInstant_ChipTranGuid(pRt.pSettleTranNo).ToList();
                    pMsg = "OK";

                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetSettleInstant_ChipTranGuid", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }
        public List<RollsMary.Data.DataContext.SUNERP.SettlementDataContext.GetAgentWynnPointSpecialSetLstResult> GetAgentWynnPointSpecialSetLst(GetAgentWynnPointSpecialSetLstRt pRt) {
            {
                List<RollsMary.Data.DataContext.SUNERP.SettlementDataContext.GetAgentWynnPointSpecialSetLstResult> _result = new List<RollsMary.Data.DataContext.SUNERP.SettlementDataContext.GetAgentWynnPointSpecialSetLstResult>();
                try {
                    using (RollsMary.Data.DataContext.SUNERP.SettlementDataContext.SettlementDataContext _dc = new RollsMary.Data.DataContext.SUNERP.SettlementDataContext.SettlementDataContext(connectionString_sunerp)) {
                        _result = _dc.GetAgentWynnPointSpecialSetLst(pRt.pAgentCodeIn, pRt.pCompNo, pRt.pRecStatus, pRt.pFDate, pRt.pTDate, pRt.bPageSize, pRt.bPageNum, pRt.bSort).ToList();
                    }
                } catch (Exception _ex) {
                    AcsUtils.WriteEvtLog("GetAgentWynnPointSpecialSetLst", _ex);
                    throw new Exception(_ex.Message);
                }
                return _result;
            }
        }

        public RollsMary.Data.DataContext.SUNERP.SettlementDataContext.SetProcessAgentWynnPointSpecialSetResult SetProcessAgentWynnPointSpecialSet(SetProcessAgentWynnPointSpecialSetRt pRt, ref int? pErrCode, ref string pErrMsg) {
            RollsMary.Data.DataContext.SUNERP.SettlementDataContext.SetProcessAgentWynnPointSpecialSetResult _result = new RollsMary.Data.DataContext.SUNERP.SettlementDataContext.SetProcessAgentWynnPointSpecialSetResult();
            try {
                using (RollsMary.Data.DataContext.SUNERP.SettlementDataContext.SettlementDataContext _dc = new RollsMary.Data.DataContext.SUNERP.SettlementDataContext.SettlementDataContext(connectionString_sunerp)) {
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<RollsMary.Data.DataContext.SUNERP.SettlementDataContext.GetAgentWynnPointSpecialSetByRowIDResult>(pRt.pData).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _result = _dc.SetProcessAgentWynnPointSpecialSet(pXML, pRt.bMainCompNo, 0, pRt.bNonceToken, pRt.pReturnResultSet, ref pErrCode, ref pErrMsg).FirstOrDefault();

                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("SetProcessAgentWynnPointSpecialSet", _ex);
                throw new Exception(_ex.Message);
            }
            return _result;
        }

        public RollsMary.Data.DataContext.SUNERP.SettlementDataContext.GetAgentWynnPointSpecialSetByRowIDResult GetAgentWynnPointSpecialSetByRowIDRp(GetAgentWynnPointSpecialSetByRowIDRt pRt) {
            RollsMary.Data.DataContext.SUNERP.SettlementDataContext.GetAgentWynnPointSpecialSetByRowIDResult _result = new RollsMary.Data.DataContext.SUNERP.SettlementDataContext.GetAgentWynnPointSpecialSetByRowIDResult();
            try {
                using (RollsMary.Data.DataContext.SUNERP.SettlementDataContext.SettlementDataContext _dc = new RollsMary.Data.DataContext.SUNERP.SettlementDataContext.SettlementDataContext(connectionString_sunerp)) {
                    _result = _dc.GetAgentWynnPointSpecialSetByRowID(pRt.pRowID).FirstOrDefault();
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetAgentWynnPointSpecialSetByRowIDRp", _ex);
                throw new Exception(_ex.Message);

            }
            return _result;

        }

        public List<GetWynnPointByAgentResult> GetWynnPointByAgent(GetWynnPointByAgentRt pRt, ref string pMsg) {
            List<GetWynnPointByAgentResult> _rtnList = new List<GetWynnPointByAgentResult>();
            try {
                using (SettlementDataContext _dc = new SettlementDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetWynnPointByAgent(pRt.pAgentCodeIn, pRt.pYearMth).ToList();

                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetOutstandingBFPointListByAgent_Settlement", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }


    }
}




