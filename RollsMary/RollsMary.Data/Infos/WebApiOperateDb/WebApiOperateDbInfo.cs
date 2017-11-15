using AcsFabric.Data.Helper;
using RollsMary.Data.DataContext.WebApiOperateDbContext;
using RollsMary.Data.RequestModels.WebApiOperateDb;
using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Xml.Linq;

namespace RollsMary.Data.Infos.WebApiOperateDb {
    public class WebApiOperateDbInfo {
        private string connectionString = RollsMary.Data.Properties.Settings.Default.RollsMary_OperateConnectionString;
        public WebApiOperateDbInfo() {

        }

        public List<OPDB_GetValue_CheckBindingOperateRefNoResult> OPDB_GetValue_CheckBindingOperateRefNo(OPDB_GetValue_CheckBindingOperateRefNoRt pRt, ref string pMsg) {
            List<OPDB_GetValue_CheckBindingOperateRefNoResult> _rtnList = null;
            try {
                using (WebApiOperateDbDataContext _dc = new WebApiOperateDbDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.OPDB_GetValue_CheckBindingOperateRefNo(pRt.pOperateRefNo, pRt.pHoldAmt).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("OPDB_GetValue_CheckBindingOperateRefNo", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<OPDB_GetOperateTranStatus_ByRefNoResult> OPDB_GetOperateTranStatus_ByRefNo(OPDB_GetValue_ByCodeKeyListRt pRt, ref string pMsg) {
            List<OPDB_GetOperateTranStatus_ByRefNoResult> _rtnList = null;
            try {
                using (WebApiOperateDbDataContext _dc = new WebApiOperateDbDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                    XElement _pXml;
                    string _pXmlStr = Transform.ToXML<OpCodeKeyModel>(pRt.pOpKeyList).InnerXml;
                    _pXml = XElement.Parse(_pXmlStr);
                    _rtnList = _dc.OPDB_GetOperateTranStatus_ByRefNo(_pXml).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("OPDB_GetOperateTranStatus_ByRefNo", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public int OPDB_GetValue_GetAgentAnyTran(OPDB_GetValue_GetAgentAnyTranRt pRt, ref string pMsg) {
            int? _rtn = 0;
            try {
                using (WebApiOperateDbDataContext _dc = new WebApiOperateDbDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _dc.OPDB_GetValue_GetAgentAnyTran(pRt.pAgentCodeIn, ref _rtn);
                }
                pMsg = "OK";
                return _rtn ?? 0;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("OPDB_GetValue_GetAgentAnyTran", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<OPDB_GetValue_UpdateRollTranDtlOperateResult> OPDB_GetValue_UpdateRollTranDtlOperate(string pOperateRefNo, ref string pMsg) {
            try {
                List<OPDB_GetValue_UpdateRollTranDtlOperateResult> _return = null;
                using (WebApiOperateDbDataContext _db = new WebApiOperateDbDataContext(connectionString)) {
                    _return = _db.OPDB_GetValue_UpdateRollTranDtlOperate(pOperateRefNo).ToList();
                }
                pMsg = "OK";
                return _return;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("OPDB_GetValue_UpdateRollTranDtlOperate", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<OPDB_GetOperateRollingForCounterResult> OPDB_GetOperateRollingForCounter(OPDB_GetOperateRollingForCounterRt pRt, ref string pMsg) {
            List<OPDB_GetOperateRollingForCounterResult> _rtnList = null;
            try {
                using (WebApiOperateDbDataContext _dc = new WebApiOperateDbDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                    _rtnList = _dc.OPDB_GetOperateRollingForCounter(pRt.pCompNo, pRt.pCageCodeIn, pRt.pDate, pRt.pLineGrp, pRt.bPageNum, pRt.bPageSize, pRt.pXML, ref pMsg).ToList();
                    #region 與RollingInfo(GetOperateRollingForCounter)重複了
                    //if (_rtnList != null) {
                    //    List<WS_OP.OpTableCodeKeyModel> _keyList = new List<WS_OP.OpTableCodeKeyModel>();

                    //    //mAgent
                    //    _keyList.AddRange(
                    //               (from o in _rtnList
                    //                group o by o.wAgentCodeIn into g
                    //                select new WS_OP.OpTableCodeKeyModel() { wTableName = "mAgent", wKey = g.Key }).ToList()
                    //                );
                    //    //mAgent
                    //    _keyList.AddRange(
                    //               (from o in _rtnList
                    //                group o by o.wIntroducer into g
                    //                select new WS_OP.OpTableCodeKeyModel() { wTableName = "mAgent", wKey = g.Key }).ToList()
                    //               );
                    //    //mUsr
                    //    _keyList.AddRange(
                    //         (from o in _rtnList
                    //          group o by o.wUpdBy into g
                    //          select new WS_OP.OpTableCodeKeyModel() { wTableName = "mUsr", wKey = g.Key.ToString() }).ToList()
                    //        );



                    //    WS_OP.OP_GetValue_ByTableCodeKeyListRt _valueRt = new WS_OP.OP_GetValue_ByTableCodeKeyListRt();
                    //    _valueRt.pOpTableKeyList = _keyList.ToArray();

                    //    WS_OP.OperateSoapClient _os = new WS_OP.OperateSoapClient();
                    //    List<WS_OP.OP_GetValue_OperateTranDtlResult> _valueList = _os.OP_GetValue_OperateTranDtl(_valueRt, ref pMsg).ToList();

                    //    if (pMsg == "OK") {
                    //        //mAgent
                    //        _rtnList.ToList().ForEach(o => {
                    //            var v = _valueList.Where(s => s.wKey == o.wAgentCodeIn && s.wTableName == "mAgent").Select(c => c.wValueFirst).FirstOrDefault();
                    //            if (!String.IsNullOrWhiteSpace(v)) {
                    //                o.wAgentCName = v;
                    //            }
                    //        });
                    //        //mAgent
                    //        _rtnList.ToList().ForEach(o => {
                    //            var v = _valueList.Where(s => s.wKey == o.wAgentCodeIn && s.wTableName == "mAgent").Select(c => c.wValueSecond).FirstOrDefault();
                    //            if (!String.IsNullOrWhiteSpace(v)) {
                    //                o.wAgentCode_Display = v;
                    //            }
                    //        });

                    //        //mAgent
                    //        _rtnList.ToList().ForEach(o => o.wIntroducerAgentCName = _valueList.Where(s => s.wKey == o.wIntroducer && s.wTableName == "mAgent").Select(c => c.wValueFirst).FirstOrDefault());

                    //        //mUsr
                    //        _rtnList.ToList().ForEach(o => o.wUpdCName = _valueList.Where(s => s.wKey == o.wUpdBy.ToString() && s.wTableName == "mUsr").Select(c => c.wValueFirst).FirstOrDefault());
                    //    }

                    //} 
                    #endregion
                }
                pMsg = "OK";
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("OPDB_GetOperateRollingForCounter", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<OPDB_GetValue_GetOperateRollingForCounterResult> OPDB_GetValue_GetOperateRollingForCounter(OPDB_GetValue_GetOperateRollingForCounterRt pRt, ref string pMsg) {
            List<OPDB_GetValue_GetOperateRollingForCounterResult> _rtnList = null;
            try {
                using (WebApiOperateDbDataContext _dc = new WebApiOperateDbDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                    _rtnList = _dc.OPDB_GetValue_GetOperateRollingForCounter(pRt.pCompNo, pRt.pCageCodeIn, pRt.pDate).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("OPDB_GetValue_GetOperateRollingForCounter", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public decimal? OPDB_GetShiftRollingAmt_GetOperationCounterBalAudit(OPDB_GetShiftRollingAmt_GetOperationCounterBalAuditRt pRt, ref string pMsg) {
            decimal? _rtn = null;
            try {
                using (WebApiOperateDbDataContext _dc = new WebApiOperateDbDataContext(connectionString)) {
                    _dc.OPDB_GetShiftRollingAmt_GetOperationCounterBalAudit(pRt.pCompNo, pRt.pDate, pRt.pShift, pRt.pExcludeAgentCodeIn, ref _rtn);
                }
                pMsg = "OK";
                return _rtn;
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("OPDB_GetShiftRollingAmt_GetOperationCounterBalAudit", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public long? OPDB_GetOperateTranDtlRowID_GetCardCode(OPDB_GetOperateTranDtlRowID_GetCardCodeRt pRt, ref string pMsg) {
            long? _rtn = null;
            try {
                using (WebApiOperateDbDataContext _dc = new WebApiOperateDbDataContext(connectionString)) {
                    _dc.OPDB_GetOperateTranDtlRowID_GetCardCode(pRt.pRefNo, ref _rtn);
                }
                pMsg = "OK";
                return _rtn;
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("OPDB_GetOperateTranDtlRowID_GetCardCode", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<OPDB_GetValue_GetOperateTranDtl_PLACEResult> OPDB_GetValue_GetOperateTranDtl_PLACE(OPDB_GetValue_GetOperateTranDtl_PLACERt pRt, ref string pMsg) {
            List<OPDB_GetValue_GetOperateTranDtl_PLACEResult> _rtnList = null;
            try {
                using (WebApiOperateDbDataContext _dc = new WebApiOperateDbDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.OPDB_GetValue_GetOperateTranDtl_PLACE(pRt.pCompNo).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("OPDB_GetValue_GetOperateTranDtl_PLACE", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<OPDB_GetValue_GetRollingLatest3MonthsResult> OPDB_GetValue_GetRollingLatest3Months(OPDB_GetValue_GetRollingLatest3MonthsRt pRt, ref string pMsg) {
            List<OPDB_GetValue_GetRollingLatest3MonthsResult> _rtnList = null;
            try {
                using (WebApiOperateDbDataContext _dc = new WebApiOperateDbDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.OPDB_GetValue_GetRollingLatest3Months(pRt.pXML).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("OPDB_GetValue_GetRollingLatest3Months", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<OPDB_GetReportOperateCompOptLst_REPORTResult> OPDB_GetReportOperateCompOptLst_REPORT(ref string pMsg) {
            List<OPDB_GetReportOperateCompOptLst_REPORTResult> _rtnList = null;
            try {
                using (WebApiOperateDbDataContext _dc = new WebApiOperateDbDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                    _rtnList = _dc.OPDB_GetReportOperateCompOptLst_REPORT().ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("OPDB_GetReportOperateCompOptLst_REPORT", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public int OPDB_GetValue_SetPlaceQuitRollTran(OPDB_GetValue_SetPlaceQuitRollTranRt pRt, ref int? pCntProblemOperateStatusFirst, ref int? pCntProblemOperateStatusSecond, ref string pMessage, ref string pMsg) {
            int _rtn = 0;
            try {
                using (WebApiOperateDbDataContext _dc = new WebApiOperateDbDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                    _rtn = _dc.OPDB_GetValue_SetPlaceQuitRollTran(pRt.pXML, pRt.bMainCompNo, pRt.pCompNo, pRt.pCustWinLoss, pRt.pUpdBy, pRt.bActionType, ref pCntProblemOperateStatusFirst, ref pCntProblemOperateStatusSecond, ref pMessage, ref pMsg);
                }
                pMsg = "OK";
                return _rtn;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("OPDB_GetValue_SetPlaceQuitRollTran", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<OPDB_GetValue_eRollTranRecordInsertXMLResult> OPDB_GetValue_eRollTranRecordInsertXML(OPDB_GetValue_eRollTranRecordInsertXMLRt pRt, ref string pMsg) {
            List<OPDB_GetValue_eRollTranRecordInsertXMLResult> _rtn = null;
            try {
                using (WebApiOperateDbDataContext _dc = new WebApiOperateDbDataContext(connectionString)) {
                    _rtn = _dc.OPDB_GetValue_eRollTranRecordInsertXML(pRt.pRefNoOperate, pRt.pTranNo).ToList();
                }
                pMsg = "OK";
                return _rtn;
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("OPDB_GetValue_eRollTranRecordInsertXML", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<OPDB_GetCRMOperateOrForeignPeriod_ByAgentCodeInResult> OPDB_GetCRMOperateOrForeignPeriod_ByAgentCodeIn(OPDB_GetCRMOperateOrForeignCountPeriod_ByAgentCodeInRt pRt, ref string pMsg) {
            List<OPDB_GetCRMOperateOrForeignPeriod_ByAgentCodeInResult> _rtnList = null;
            try {
                using (WebApiOperateDbDataContext _dc = new WebApiOperateDbDataContext(connectionString)) {
                    _rtnList = _dc.OPDB_GetCRMOperateOrForeignPeriod_ByAgentCodeIn(pRt.pAgentCodeIn).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("OPDB_GetCRMOperateOrForeignPeriod_ByAgentCodeIn", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public int OPDB_GetCntValidOpRefNo_SetTransferCentre(string pOperateRefNo) {
            int? _cntValidOpRefNo = 0;
            try {
                using (WebApiOperateDbDataContext _dc = new WebApiOperateDbDataContext(connectionString)) {
                    _dc.OPDB_GetCntValidOpRefNo_SetTransferCentre(pOperateRefNo, ref _cntValidOpRefNo);
                }
                return _cntValidOpRefNo ?? 0;
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("OPDB_GetCntValidOpRefNo_SetTransferCentre", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetRptMOperateCompResult> GetMOperateCompList(long? pRowId, string pCompGroup, char? pStatus, char? pIsoutside) {
            try {
                List<GetRptMOperateCompResult> _rslt = null;
                using (WebApiOperateDbDataContext _spDbCtx = new WebApiOperateDbDataContext(connectionString)) {
                    _rslt = _spDbCtx.GetRptMOperateComp(pRowId, pCompGroup, pStatus, pIsoutside).ToList();
                }
                return _rslt;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public List<GetRptOperateWinLossCompResult> GetRptOperateWinLossComp(string pType, long pOperateCompRID, string pAgentCodeIn, DateTime? pFDate, DateTime? pTDate, string pShowType, string pCurrCodeType) {
            try {
                List<GetRptOperateWinLossCompResult> _return = null;
                using (WebApiOperateDbDataContext _db = new WebApiOperateDbDataContext(connectionString)) {
                    _return = _db.GetRptOperateWinLossComp(pType, pOperateCompRID, pAgentCodeIn, pFDate, pTDate, pShowType, pCurrCodeType).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public List<GetRptOperateWinLossCustResult> GetRptOperateWinLossCust(string pAgentCodeIn, DateTime? pFDate, DateTime? pTDate, string pShowCompWinLoss,
                                                       string pShowType, string pCurrCodeType, int? pIntroduceMode, long? pOperateCompRID) {
            try {
                List<GetRptOperateWinLossCustResult> _return = null;
                using (WebApiOperateDbDataContext _db = new WebApiOperateDbDataContext(connectionString)) {
                    _return = _db.GetRptOperateWinLossCust(pAgentCodeIn, pFDate, pTDate, pShowCompWinLoss, pShowType, pCurrCodeType, pIntroduceMode, pOperateCompRID).ToList();

                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public List<GetRptOperateCapitalByMonthlyResult> GetRptOperateCapitalByMonthly(string pAgentCodeIn, string pYearMth, DateTime? pFromDate, DateTime? pToDate, string pIsSummary, int? pIntroduceMode, long? pOperateCompRID) {
            try {
                List<GetRptOperateCapitalByMonthlyResult> _return = null;
                using (WebApiOperateDbDataContext _db = new WebApiOperateDbDataContext(connectionString)) {
                    _return = _db.GetRptOperateCapitalByMonthly(pAgentCodeIn, pYearMth, pFromDate, pToDate, pIsSummary, pIntroduceMode, pOperateCompRID).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public List<OPDB_GetValue_GetRptFollowerResult> OPDB_GetValue_GetRptFollower(OPDB_GetValue_ByTableCodeKeyListRt pRt) {
            try {
                List<OPDB_GetValue_GetRptFollowerResult> _return = null;
                using (WebApiOperateDbDataContext _db = new WebApiOperateDbDataContext(connectionString)) {
                    XElement _pXml;
                    string _pXmlStr = Transform.ToXML<OpTableCodeKeyModel>(pRt.pOpTableKeyList).InnerXml;
                    _pXml = XElement.Parse(_pXmlStr);
                    _return = _db.OPDB_GetValue_GetRptFollower(_pXml).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public List<OPDB_GetValue_GetRptSpecialMarkerResult> OPDB_GetValue_GetRptSpecialMarker(OPDB_GetValue_ByTableCodeKeyListRt pRt) {
            try {
                List<OPDB_GetValue_GetRptSpecialMarkerResult> _return = null;
                using (WebApiOperateDbDataContext _db = new WebApiOperateDbDataContext(connectionString)) {
                    XElement _pXml;
                    string _pXmlStr = Transform.ToXML<OpTableCodeKeyModel>(pRt.pOpTableKeyList).InnerXml;
                    _pXml = XElement.Parse(_pXmlStr);
                    _return = _db.OPDB_GetValue_GetRptSpecialMarker(_pXml).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public List<GetRptOperateCust_TopAnalysisResult> OPDB_GetRptOperateCust_TopAnalysis(OPDB_GetValue_GetRefNoRt pRt) {
            try {
                List<GetRptOperateCust_TopAnalysisResult> _return = null;
                using (WebApiOperateDbDataContext _db = new WebApiOperateDbDataContext(connectionString)) {
                    XElement _pXml;
                    string _pXmlStr = Transform.ToXML<OpRefNoModel>(pRt.pOpRefNoList).InnerXml;
                    _pXml = XElement.Parse(_pXmlStr);
                    _return = _db.GetRptOperateCust_TopAnalysis(_pXml).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }
    }
}
