using AcsFabric.Data.Helper;
using RollsMary.Data.DataContext.ForeignDataContext;
using RollsMary.Data.RequestModels;
using RollsMary.Data.RequestModels.Foreign;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Xml.Linq;

namespace RollsMary.Data.Infos.Foreign {
    public class ForeignInfo {

        private string connectionString = RollsMary.Data.Properties.Settings.Default.RollsMaryConnectionString;
        private string connectionString_rpt = RollsMary.Data.Properties.Settings.Default.RollsMaryRptConnectionString;

        #region 海外團管理
        public List<GetForeignTourLstResult> GetForeignTourLst(GetForeignTourLstRt pRt, ref string pMsg) {
            List<GetForeignTourLstResult> _rtn = new List<GetForeignTourLstResult>();
            try {
                using (ForeignDataContext _dc = new ForeignDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetForeignTourLst(pRt.pGameSite, pRt.pTourType, pRt.pForeignTourNo, pRt.pAgentCodeIn, pRt.pBeginForeignStartDate, pRt.pEndForeignStartDate, pRt.pLineGrp, pRt.bPageNum, pRt.bPageSize).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetForeignTourLst", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public List<GetForeignTourByRowIdResult> GetForeignTourByRowId(GetByRowIdRt pRt, ref string pMsg) {
            List<GetForeignTourByRowIdResult> _rtn = new List<GetForeignTourByRowIdResult>();
            try {
                using (ForeignDataContext _dc = new ForeignDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetForeignTourByRowId(pRt.RowID).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetForeignTourByRowId", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public List<GetForeignTourDtlByRIDResult> GetForeignTourDtlByRID(GetByRowIdRt pRt, ref string pMsg) {
            List<GetForeignTourDtlByRIDResult> _rtn = new List<GetForeignTourDtlByRIDResult>();
            try {
                using (ForeignDataContext _dc = new ForeignDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetForeignTourDtlByRID(pRt.RowID).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetForeignTourDtlByRID", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public List<GetForeignTourDtlByTourRIDResult> GetForeignTourDtlByTourRID(GetByRowIdRt pRt, ref string pMsg) {
            List<GetForeignTourDtlByTourRIDResult> _rtn = new List<GetForeignTourDtlByTourRIDResult>();
            try {
                using (ForeignDataContext _dc = new ForeignDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetForeignTourDtlByTourRID(pRt.RowID, pRt.bPageNum, pRt.bPageSize).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetForeignTourDtlByTourRID", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public List<GetForeignGameSiteListResult> GetForeignGameSiteList(ref string pMsg) {
            List<GetForeignGameSiteListResult> _rtn = new List<GetForeignGameSiteListResult>();
            try {
                using (ForeignDataContext _dc = new ForeignDataContext(connectionString)) {
                    _rtn = _dc.GetForeignGameSiteList().ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetForeignTourDtlByRID", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public List<GetForeignTourByRowIdResult> SetForeignTour(SetForeignTourRt pRt, ref int? pErrCode, ref string pMsg) {
            long? _rowId = 0;
            List<GetForeignTourByRowIdResult> _rtn = new List<GetForeignTourByRowIdResult>();
            try {
                using (ForeignDataContext _dc = new ForeignDataContext(connectionString)) {
                    XElement _pXML;
                    string _pXMLStr = AcsUtils.ToXML<GetForeignTourByRowIdResult>(pRt.pData).InnerXml;
                    _pXML = XElement.Parse(_pXMLStr);
                    _rowId = _dc.SetForeignTour_V2(_pXML, pRt.bActionType, pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg).FirstOrDefault().RowID;
                    _rtn = _dc.GetForeignTourByRowId(_rowId).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetForeignTour", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public long SetForeignTourDtl(SetForeignTourDtlRt pRt, ref long? pCustomerRid, ref int? pErrCode, ref string pMsg) {
            try {
                using (ForeignDataContext _dc = new ForeignDataContext(connectionString)) {
                    XElement _pXML;
                    string _pXMLStr = AcsUtils.ToXML<GetForeignTourDtlByRIDResult>(pRt.pData).InnerXml;
                    _pXML = XElement.Parse(_pXMLStr);
                    _dc.SetForeignTourDtl(_pXML, pRt.bActionType, pRt.bMainCompNo, pRt.bNonceToken, ref pCustomerRid, ref pErrCode, ref pMsg);
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return pCustomerRid ?? 0;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetForeignTourDtl", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetIOU_ForeignResult> GetIOU_Foreign(GetIOU_ForeignRt pRt, ref string pMsg) {
            List<GetIOU_ForeignResult> _rtnList = null;

            try {
                using (ForeignDataContext _dc = new ForeignDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    _rtnList = _dc.GetIOU_Foreign(pRt.pCompNo, pRt.pAgentCodeIn, pRt.pRollTranNo, pRt.pStartDateTime, pRt.pCurrCode, pRt.pCurrCodeAvailable).ToList();
                }
                pMsg = "";
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public void SetRollTranSMSStatusForeign(SetRollTranSMSStatusForeignRt pRt, ref int? pErrCode, ref string pMsg) {
            try {
                using (ForeignDataContext _dc = new ForeignDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    _dc.SetRollTranSMSStatus(pRt.pRollTranRid, ref pErrCode, ref pMsg);
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                //pMsg = string.IsNullOrEmpty(pMsg) ? "" : pMsg;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }
        #endregion

        #region 海外賭場管理
        public List<GetForeignGameSiteLstResult> GetForeignGameSiteLst(GetForeignGameSiteLstRt pRt, ref string pMsg) {
            List<GetForeignGameSiteLstResult> _rtn = new List<GetForeignGameSiteLstResult>();
            try {
                using (ForeignDataContext _dc = new ForeignDataContext(connectionString)) {
                    _rtn = _dc.GetForeignGameSiteLst(pRt.pCurrCode, pRt.pGameSiteCode, pRt.bPageNum, pRt.bPageSize).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetForeignGameSiteLst", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public List<GetForeignGameSiteResult> GetForeignGameSite_ByRowID(GetByRowIdRt pRt, ref string pMsg) {
            List<GetForeignGameSiteResult> _rtn = new List<GetForeignGameSiteResult>();
            try {
                using (ForeignDataContext _dc = new ForeignDataContext(connectionString)) {
                    _rtn = _dc.GetForeignGameSite(pRt.RowID).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetForeignGameSite", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public List<GetForeignGameSiteDtl_ByGameSiteRowIDResult> GetForeignGameSiteDtl_ByGameSiteRowID(GetByRowIdRt pRt, ref string pMsg) {
            List<GetForeignGameSiteDtl_ByGameSiteRowIDResult> _rtn = new List<GetForeignGameSiteDtl_ByGameSiteRowIDResult>();
            try {
                using (ForeignDataContext _dc = new ForeignDataContext(connectionString)) {
                    _rtn = _dc.GetForeignGameSiteDtl_ByGameSiteRowID(pRt.RowID).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetForeignGameSiteDtl_ByGameSiteRowID", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public List<GetForeignGameSiteDtl_ByRowIDResult> GetForeignGameSiteDtl_ByRowID(GetByRowIdRt pRt, ref string pMsg) {
            List<GetForeignGameSiteDtl_ByRowIDResult> _rtn = new List<GetForeignGameSiteDtl_ByRowIDResult>();
            try {
                using (ForeignDataContext _dc = new ForeignDataContext(connectionString)) {
                    _rtn = _dc.GetForeignGameSiteDtl_ByRowID(pRt.RowID).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetForeignGameSiteDtl_ByRowID", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public List<long> SetForeignGameSite(SetForeignGameSiteRt pRt, ref int? pErrCode, ref string pMsg) {
            var list = new List<long>();
            try {
                using (ForeignDataContext _dc = new ForeignDataContext(connectionString)) {
                    XElement _pXML;
                    string _pXMLStr = AcsUtils.ToXML<GetForeignGameSiteResult>(pRt.pData).InnerXml;
                    _pXML = XElement.Parse(_pXMLStr);
                    list = _dc.SetForeignGameSite(_pXML, pRt.bActionType, pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg).Select(x => x.RowID ?? 0).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return list;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetForeignGameSite", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<long> SetForeignGameSiteDtl(SetForeignGameSiteDtlRt pRt, ref int? pErrCode, ref string pMsg) {
            var list = new List<long>();
            try {
                using (ForeignDataContext _dc = new ForeignDataContext(connectionString)) {
                    XElement _pXML;
                    string _pXMLStr = AcsUtils.ToXML<GetForeignGameSiteDtl_ByRowIDResult>(pRt.pData).InnerXml;
                    _pXML = XElement.Parse(_pXMLStr);
                    list = _dc.SetForeignGameSiteDtl(_pXML, pRt.bActionType, pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg).Select(x => x.RowID ?? 0).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return list;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetForeignGameSiteDtl", _ex);
                throw new Exception(_ex.Message);
            }
        }
        #endregion

        #region 海外管理
        public List<GetForeignTranDtlResult> GetForeignTranDtl(GetForeignTranDtlRt pRt, ref string pMsg) {
            List<GetForeignTranDtlResult> _rtn = new List<GetForeignTranDtlResult>();
            try {
                using (ForeignDataContext _dc = new ForeignDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetForeignTranDtl(pRt.pRowID, pRt.pAgentCodeIn, pRt.pRefNo, pRt.pStartDate, pRt.pEndDate, pRt.pSettleDate, pRt.pStatus, pRt.pForeignTourNo, pRt.bPageSize, pRt.bPageNum).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetForeignTranDtlLst", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public List<GetForeignTranAgentResult> GetForeignTranAgent(GetForeignRt pRt, ref string pMsg) {
            List<GetForeignTranAgentResult> _rtnList = null;
            try {
                using (ForeignDataContext _dc = new ForeignDataContext(connectionString)) {
                    _rtnList = _dc.GetForeignTranAgent(pRt.pForeignTranRID).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetForeignTranDtlInOutResult> GetBPlayTranDtlInOut(GetForeignRt pRt, ref string pMsg) {
            List<GetForeignTranDtlInOutResult> _rtnList = null;
            try {
                using (ForeignDataContext _dc = new ForeignDataContext()) {
                    _rtnList = _dc.GetForeignTranDtlInOut(pRt.pRefNo, pRt.pForeignTourNo).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetForeignSiteCommDrinkResult> GetForeignSiteCommDrink(GetForeignSiteCommDrinkRt pRt, ref string pMsg) {
            List<GetForeignSiteCommDrinkResult> _rtnList = null;
            try {
                using (ForeignDataContext _dc = new ForeignDataContext()) {
                    _rtnList = _dc.GetForeignSiteCommDrink(pRt.pGameSiteCode, pRt.pCapitalAmt, pRt.pRolling, pRt.pWinLoss, pRt.pCreditDay, pRt.pType, pRt.pForeignTranRefNo).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetForeignTranSettleResult> GetForeignTranSettle(GetForeignRt pRt, ref string pMsg) {
            List<GetForeignTranSettleResult> _rtnList = null;
            try {
                using (ForeignDataContext _dc = new ForeignDataContext()) {
                    _rtnList = _dc.GetForeignTranSettle(pRt.pForeignTourNo).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetForeignTourByTourNoResult> GetForeignTourByTourNo(GetForeignRt pRt, ref string pMsg) {
            List<GetForeignTourByTourNoResult> _rtnList = null;
            try {
                using (ForeignDataContext _dc = new ForeignDataContext(connectionString)) {
                    _rtnList = _dc.GetForeignTourByTourNo(pRt.pForeignTourNo).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<SetForeignSettleResult> SetForeignSettle(SetForeignSettleRt pRt, ref int? pErrCode, ref string pMsg) {
            List<SetForeignSettleResult> _rtnLst = null;
            try {
                using (ForeignDataContext _dc = new ForeignDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnLst = _dc.SetForeignSettle(pRt.bMainCompNo, pRt.pRefNo, pRt.pSettleDate, pRt.pIsSettle, pRt.pIsReGen, pRt.pIsDelete, pRt.pUpdBy, ref pErrCode, ref pMsg).ToList();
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

        public List<SetForeignResult> SetForeign(SetForeignRt pRt, ref int? pErrCode, ref string pMsg) {
            List<SetForeignResult> _rtnLst = null;
            try {
                using (ForeignDataContext _dc = new ForeignDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML_ForeignTranDtl = null;
                    XElement pXML_ForeignTranAgent = null;
                    XElement pXML_ForeignTranDtlInOut = null;

                    string _pXMLStr_BPlayTranDtl = Transform.ToXML<GetForeignTranDtlResult>(pRt.pForeignTranDtl_Lst).InnerXml;
                    string _pXMLStr_BPlayTranAgent = Transform.ToXML<GetForeignTranAgentResult>(pRt.pForeignTranAgent_Lst).InnerXml;
                    string _pXMLStr_BPlayTranDtlInOut = Transform.ToXML<GetForeignTranDtlInOutResult>(pRt.pForeignTranDtlInOut_Lst).InnerXml;

                    pXML_ForeignTranDtl = XElement.Parse(_pXMLStr_BPlayTranDtl);
                    pXML_ForeignTranAgent = XElement.Parse(_pXMLStr_BPlayTranAgent);
                    pXML_ForeignTranDtlInOut = XElement.Parse(_pXMLStr_BPlayTranDtlInOut);

                    _rtnLst = _dc.SetForeign(pXML_ForeignTranDtl, pXML_ForeignTranAgent, pXML_ForeignTranDtlInOut, pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();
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
        #endregion

        #region 海外管理V2
        public List<GetForeignTranDtlRollResult> GetForeignTranDtlRoll(GetForeignTranDtlRollRt pRt, ref string pMsg) {
            List<GetForeignTranDtlRollResult> _rtnList = null;
            try {
                using (ForeignDataContext _dc = new ForeignDataContext()) {
                    _rtnList = _dc.GetForeignTranDtlRoll(pRt.pForeignTranDtlRID).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<SetForeignV2Result> SetForeignV2(SetForeignV2Rt pRt, ref int? pErrCode, ref string pMsg) {
            List<SetForeignV2Result> _rtnLst = null;
            try {
                using (ForeignDataContext _dc = new ForeignDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML_ForeignTranDtl = null;
                    XElement pXML_ForeignTranAgent = null;
                    XElement pXML_ForeignTranDtlRoll = null;
                    XElement pXML_ForeignTranDtlInOut = null;

                    string _pXMLStr_BPlayTranDtl = Transform.ToXML<GetForeignTranDtl_ByRowIDResult>(pRt.pForeignTranDtl_Lst).InnerXml;
                    string _pXMLStr_BPlayTranDtlRoll = Transform.ToXML<GetForeignTranDtlRollResult>(pRt.pForeignTranDtlRoll_Lst).InnerXml;
                    string _pXMLStr_BPlayTranAgent = Transform.ToXML<GetForeignTranAgentResult>(pRt.pForeignTranAgent_Lst).InnerXml;
                    string _pXMLStr_BPlayTranDtlInOut = Transform.ToXML<GetForeignTranDtlInOutResult>(pRt.pForeignTranDtlInOut_Lst).InnerXml;

                    pXML_ForeignTranDtl = XElement.Parse(_pXMLStr_BPlayTranDtl);
                    pXML_ForeignTranDtlRoll = XElement.Parse(_pXMLStr_BPlayTranDtlRoll);
                    pXML_ForeignTranAgent = XElement.Parse(_pXMLStr_BPlayTranAgent);
                    pXML_ForeignTranDtlInOut = XElement.Parse(_pXMLStr_BPlayTranDtlInOut);

                    _rtnLst = _dc.SetForeignV2(pXML_ForeignTranDtl, pXML_ForeignTranDtlRoll, pXML_ForeignTranAgent, pXML_ForeignTranDtlInOut, pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();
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

        public List<GetForeignTranDtl_ByRowIDResult> GetForeignTranDtl_ByRowID(GetByRowIdRt pRt, ref string pMsg) {
            List<GetForeignTranDtl_ByRowIDResult> _rtn = new List<GetForeignTranDtl_ByRowIDResult>();
            try {
                using (ForeignDataContext _dc = new ForeignDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetForeignTranDtl_ByRowID(pRt.RowID).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetForeignTranDtl_ByRowID", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public List<SetForeignSettleV2Result> SetForeignSettleV2(SetForeignSettleV2Rt pRt, ref int? pErrCode, ref string pMsg) {
            List<SetForeignSettleV2Result> _rtnLst = null;
            try {
                using (ForeignDataContext _dc = new ForeignDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnLst = _dc.SetForeignSettleV2(pRt.bMainCompNo, pRt.pRefNo, pRt.pSettleDate, pRt.pIsPreview, pRt.pIsDelete, pRt.pUpdBy, ref pErrCode, ref pMsg).ToList();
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

        public List<GetForeignTranDtlV2Result> GetForeignTranDtlV2(GetForeignTranDtlRt pRt, ref string pMsg) {
            List<GetForeignTranDtlV2Result> _rtn = new List<GetForeignTranDtlV2Result>();
            try {
                using (ForeignDataContext _dc = new ForeignDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetForeignTranDtlV2(pRt.pAgentCodeIn, pRt.pRefNo, pRt.pStartDate, pRt.pEndDate, pRt.pSettleDate, pRt.pStatus, pRt.pForeignTourNo, pRt.pIsShowAll, pRt.pIsTourFinish, pRt.pGameSite, pRt.pLineGrp, pRt.bPageSize, pRt.bPageNum).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetForeignTranDtlV2Lst", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public List<GetForeignTranDtl_ByRefNoResult> GetForeignTranDtl_ByRefNo(GetForeignTranDtlRt pRt, ref string pMsg) {
            List<GetForeignTranDtl_ByRefNoResult> _rtn = new List<GetForeignTranDtl_ByRefNoResult>();
            try {
                using (ForeignDataContext _dc = new ForeignDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetForeignTranDtl_ByRefNo(pRt.pRefNo, pRt.bPageSize, pRt.bPageNum).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetForeignTranDtl_ByRefNo", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public List<GetForeignTranSettleV2Result> GetForeignTranSettleV2(GetForeignRt pRt, ref string pMsg) {
            List<GetForeignTranSettleV2Result> _rtnList = null;
            try {
                using (ForeignDataContext _dc = new ForeignDataContext()) {
                    _rtnList = _dc.GetForeignTranSettleV2(pRt.pForeignTourNo).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }
        #endregion
    }
}
