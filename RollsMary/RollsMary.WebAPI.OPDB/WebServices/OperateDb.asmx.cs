using RollsMary.Data.DataContext.WebApiOperateDbContext;
using RollsMary.Data.Infos.WebApiOperateDb;
using RollsMary.Data.RequestModels.WebApiOperateDb;
using System;
using System.Collections.Generic;
using System.Web.Script.Services;
using System.Web.Services;

namespace RollsMary.WebAPI.OPDB.WebServices {
    /// <summary>
    /// 用於RollsMary訪問營運db(RollsMary_Operate)
    /// 因為 RollsMary_Operate db放到跟RollsMary db不同的Db 服務器，
    /// 兩者之間不能直接訪問, RollsMary可以通過Service(IIS)的方式訪問 Operate db.
    /// </summary>
    [WebService(Namespace = "http://tempuri.org/")]
    [WebServiceBinding(ConformsTo = WsiProfiles.BasicProfile1_1)]
    [System.ComponentModel.ToolboxItem(false)]
    // To allow this Web Service to be called from script, using ASP.NET AJAX, uncomment the following line. 
    // [System.Web.Script.Services.ScriptService]
    public class OperateDb : System.Web.Services.WebService {
        [WebMethod]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public List<OPDB_GetValue_CheckBindingOperateRefNoResult> OPDB_GetValue_CheckBindingOperateRefNo(OPDB_GetValue_CheckBindingOperateRefNoRt pRt, ref string pMsg) {
            WebApiOperateDbInfo _webApiInfo = new WebApiOperateDbInfo();
            List<OPDB_GetValue_CheckBindingOperateRefNoResult> _rtnList = _webApiInfo.OPDB_GetValue_CheckBindingOperateRefNo(pRt, ref pMsg);
            return _rtnList;
        }

        [WebMethod]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public List<OPDB_GetOperateTranStatus_ByRefNoResult> OPDB_GetOperateTranStatus_ByRefNo(OPDB_GetValue_ByCodeKeyListRt pRt, ref string pMsg) {
            WebApiOperateDbInfo _webApiInfo = new WebApiOperateDbInfo();
            List<OPDB_GetOperateTranStatus_ByRefNoResult> _rtnList = _webApiInfo.OPDB_GetOperateTranStatus_ByRefNo(pRt, ref pMsg);
            return _rtnList;
        }

        [WebMethod]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public int OPDB_GetValue_GetAgentAnyTran(OPDB_GetValue_GetAgentAnyTranRt pRt, ref string pMsg) {
            WebApiOperateDbInfo _webApiInfo = new WebApiOperateDbInfo();
            int _rtn = _webApiInfo.OPDB_GetValue_GetAgentAnyTran(pRt, ref pMsg);
            return _rtn;
        }

        [WebMethod]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public List<OPDB_GetValue_UpdateRollTranDtlOperateResult> OPDB_GetValue_UpdateRollTranDtlOperate(string pOperateRefNo, ref string pMsg) {
            WebApiOperateDbInfo _webApiInfo = new WebApiOperateDbInfo();
            List<OPDB_GetValue_UpdateRollTranDtlOperateResult> _rtnList = _webApiInfo.OPDB_GetValue_UpdateRollTranDtlOperate(pOperateRefNo, ref pMsg);
            return _rtnList;
        }

        [WebMethod]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public List<OPDB_GetOperateRollingForCounterResult> OPDB_GetOperateRollingForCounter(OPDB_GetOperateRollingForCounterRt pRt, ref string pMsg) {
            WebApiOperateDbInfo _webApiInfo = new WebApiOperateDbInfo();
            List<OPDB_GetOperateRollingForCounterResult> _rtnList = _webApiInfo.OPDB_GetOperateRollingForCounter(pRt, ref pMsg);
            return _rtnList;
        }

        [WebMethod]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public List<OPDB_GetValue_GetOperateRollingForCounterResult> OPDB_GetValue_GetOperateRollingForCounter(OPDB_GetValue_GetOperateRollingForCounterRt pRt, ref string pMsg) {
            WebApiOperateDbInfo _webApiInfo = new WebApiOperateDbInfo();
            List<OPDB_GetValue_GetOperateRollingForCounterResult> _rtnList = _webApiInfo.OPDB_GetValue_GetOperateRollingForCounter(pRt, ref pMsg);
            return _rtnList;
        }

        [WebMethod]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public decimal? OPDB_GetShiftRollingAmt_GetOperationCounterBalAudit(OPDB_GetShiftRollingAmt_GetOperationCounterBalAuditRt pRt, ref string pMsg) {
            WebApiOperateDbInfo _webApiInfo = new WebApiOperateDbInfo();
            decimal? _rtn = _webApiInfo.OPDB_GetShiftRollingAmt_GetOperationCounterBalAudit(pRt, ref pMsg);
            return _rtn;
        }

        [WebMethod]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public long? OPDB_GetOperateTranDtlRowID_GetCardCode(OPDB_GetOperateTranDtlRowID_GetCardCodeRt pRt, ref string pMsg) {
            WebApiOperateDbInfo _webApiInfo = new WebApiOperateDbInfo();
            long? _rtn = _webApiInfo.OPDB_GetOperateTranDtlRowID_GetCardCode(pRt, ref pMsg);
            return _rtn;
        }

        [WebMethod]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public List<OPDB_GetValue_GetOperateTranDtl_PLACEResult> OPDB_GetValue_GetOperateTranDtl_PLACE(OPDB_GetValue_GetOperateTranDtl_PLACERt pRt, ref string pMsg) {
            WebApiOperateDbInfo _webApiInfo = new WebApiOperateDbInfo();
            List<OPDB_GetValue_GetOperateTranDtl_PLACEResult> _rtnList = _webApiInfo.OPDB_GetValue_GetOperateTranDtl_PLACE(pRt, ref pMsg);
            return _rtnList;
        }

        [WebMethod]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public List<OPDB_GetValue_GetRollingLatest3MonthsResult> OPDB_GetValue_GetRollingLatest3Months(OPDB_GetValue_GetRollingLatest3MonthsRt pRt, ref string pMsg) {
            WebApiOperateDbInfo _webApiInfo = new WebApiOperateDbInfo();
            List<OPDB_GetValue_GetRollingLatest3MonthsResult> _rtnList = _webApiInfo.OPDB_GetValue_GetRollingLatest3Months(pRt, ref pMsg);
            return _rtnList;
        }

        [WebMethod]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public List<OPDB_GetReportOperateCompOptLst_REPORTResult> OPDB_GetReportOperateCompOptLst_REPORT(ref string pMsg) {
            WebApiOperateDbInfo _webApiInfo = new WebApiOperateDbInfo();
            List<OPDB_GetReportOperateCompOptLst_REPORTResult> _rtnList = _webApiInfo.OPDB_GetReportOperateCompOptLst_REPORT(ref pMsg);
            return _rtnList;
        }

        [WebMethod]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public int OPDB_GetValue_SetPlaceQuitRollTran(OPDB_GetValue_SetPlaceQuitRollTranRt pRt, ref int? pCntProblemOperateStatusFirst, ref int? pCntProblemOperateStatusSecond, ref string pMessage, ref string pMsg) {
            WebApiOperateDbInfo _webApiInfo = new WebApiOperateDbInfo();
            int _rtn = _webApiInfo.OPDB_GetValue_SetPlaceQuitRollTran(pRt, ref pCntProblemOperateStatusFirst, ref pCntProblemOperateStatusSecond, ref pMessage, ref pMsg);
            return _rtn;
        }

        [WebMethod]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public List<OPDB_GetValue_eRollTranRecordInsertXMLResult> OPDB_GetValue_eRollTranRecordInsertXML(OPDB_GetValue_eRollTranRecordInsertXMLRt pRt, ref string pMsg) {
            WebApiOperateDbInfo _webApiInfo = new WebApiOperateDbInfo();
            var _rtn = _webApiInfo.OPDB_GetValue_eRollTranRecordInsertXML(pRt, ref pMsg);
            return _rtn;
        }

        [WebMethod]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public List<OPDB_GetCRMOperateOrForeignPeriod_ByAgentCodeInResult> OPDB_GetCRMOperateOrForeignPeriod_ByAgentCodeIn(OPDB_GetCRMOperateOrForeignCountPeriod_ByAgentCodeInRt pRt, ref string pMsg) {
            WebApiOperateDbInfo _webApiInfo = new WebApiOperateDbInfo();
            List<OPDB_GetCRMOperateOrForeignPeriod_ByAgentCodeInResult> _rtnList = _webApiInfo.OPDB_GetCRMOperateOrForeignPeriod_ByAgentCodeIn(pRt, ref pMsg);
            return _rtnList;
        }

        [WebMethod]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public int OPDB_GetCntValidOpRefNo_SetTransferCentre(string pOperateRefNo) {
            WebApiOperateDbInfo _webApiInfo = new WebApiOperateDbInfo();
            return _webApiInfo.OPDB_GetCntValidOpRefNo_SetTransferCentre(pOperateRefNo);
        }

        [WebMethod]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public List<GetRptMOperateCompResult> GetMOperateCompList(long? pRowId, string pCompGroup, char? pStatus, char? pIsoutside) {
            WebApiOperateDbInfo _webApiInfo = new WebApiOperateDbInfo();
            List<GetRptMOperateCompResult> _rtnList = _webApiInfo.GetMOperateCompList(pRowId, pCompGroup, pStatus, pIsoutside);
            return _rtnList;
        }
        [WebMethod]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public List<GetRptOperateWinLossCompResult> GetRptOperateWinLossComp(string pType, long pOperateCompRID, string pAgentCodeIn, DateTime? pFDate, DateTime? pTDate, string pShowType, string pCurrCodeType) {
            WebApiOperateDbInfo _webApiInfo = new WebApiOperateDbInfo();
            List<GetRptOperateWinLossCompResult> _rtnList = _webApiInfo.GetRptOperateWinLossComp(pType, pOperateCompRID, pAgentCodeIn, pFDate, pTDate, pShowType, pCurrCodeType);
            return _rtnList;
        }

        [WebMethod]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public List<GetRptOperateWinLossCustResult> GetRptOperateWinLossCust(string pAgentCodeIn, DateTime? pFDate, DateTime? pTDate, string pShowCompWinLoss,
                                                       string pShowType, string pCurrCodeType, int? pIntroduceMode, long? pOperateCompRID) {
            WebApiOperateDbInfo _webApiInfo = new WebApiOperateDbInfo();
            List<GetRptOperateWinLossCustResult> _rtnList = _webApiInfo.GetRptOperateWinLossCust(pAgentCodeIn, pFDate, pTDate, pShowCompWinLoss, pShowType, pCurrCodeType, pIntroduceMode, pOperateCompRID);
            return _rtnList;
        }

        [WebMethod]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public List<GetRptOperateCapitalByMonthlyResult> GetRptOperateCapitalByMonthly(string pAgentCodeIn, string pYearMth, DateTime? pFromDate, DateTime? pToDate, string pIsSummary, int? pIntroduceMode, long? pOperateCompRID) {
            WebApiOperateDbInfo _webApiInfo = new WebApiOperateDbInfo();
            List<GetRptOperateCapitalByMonthlyResult> _rtnList = _webApiInfo.GetRptOperateCapitalByMonthly(pAgentCodeIn, pYearMth, pFromDate, pToDate, pIsSummary, pIntroduceMode, pOperateCompRID);
            return _rtnList;
        }

        [WebMethod]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public List<OPDB_GetValue_GetRptFollowerResult> OPDB_GetValue_GetRptFollower(OPDB_GetValue_ByTableCodeKeyListRt pRt) {
            WebApiOperateDbInfo _webApiInfo = new WebApiOperateDbInfo();
            List<OPDB_GetValue_GetRptFollowerResult> _rtnList = _webApiInfo.OPDB_GetValue_GetRptFollower(pRt);
            return _rtnList;
        }

        [WebMethod]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public List<OPDB_GetValue_GetRptSpecialMarkerResult> OPDB_GetValue_GetRptSpecialMarker(OPDB_GetValue_ByTableCodeKeyListRt pRt) {
            WebApiOperateDbInfo _webApiInfo = new WebApiOperateDbInfo();
            List<OPDB_GetValue_GetRptSpecialMarkerResult> _rtnList = _webApiInfo.OPDB_GetValue_GetRptSpecialMarker(pRt);
            return _rtnList;
        }

        [WebMethod]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public List<GetRptOperateCust_TopAnalysisResult> OPDB_GetRptOperateCust_TopAnalysis(OPDB_GetValue_GetRefNoRt pRt) {
            WebApiOperateDbInfo _webApiInfo = new WebApiOperateDbInfo();
            List<GetRptOperateCust_TopAnalysisResult> _rtnList = _webApiInfo.OPDB_GetRptOperateCust_TopAnalysis(pRt);
            return _rtnList;
        }
        [WebMethod]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public List<Share.Models.OpCustBlackListModel> GetCustBlackList(GetCustBlackListRt pRt, ref string pMsg) {
            WebApiOperateDbInfo _webApiInfo = new WebApiOperateDbInfo();
            List<Share.Models.OpCustBlackListModel> _rtnList = _webApiInfo.GetCustBlackList(pRt, ref pMsg);
            return _rtnList;
        }

        [WebMethod]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public List<OPAPI_GetOpsCustBlackList_BetTranResult> OPAPI_GetOpsCustBlackList_BetTran(OPAPI_GetOpsCustBlackList_BetTranRt pRt, ref string pMsg) {
            WebApiOperateDbInfo _webApiInfo = new WebApiOperateDbInfo();
            List<OPAPI_GetOpsCustBlackList_BetTranResult> _rtnList = _webApiInfo.OPAPI_GetOpsCustBlackList_BetTran(pRt, ref pMsg);
            return _rtnList;
        }

        [WebMethod]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public OPAPI_GetInvoiceInfoResult OPAPI_GetInvoiceInfo(OPAPI_GetInvoiceInfoRt pRt, ref string pMsg) {
            WebApiOperateDbInfo _webApiInfo = new WebApiOperateDbInfo();
            OPAPI_GetInvoiceInfoResult _return = _webApiInfo.OPDB_GetInvoiceInfoResult(pRt, ref pMsg);
            return _return;
        }

        [WebMethod]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public bool OPAPI_SetCustImage(OPAPI_SetCustImageRt pRt, ref string pMsg) {
            WebApiOperateDbInfo _webApiInfo = new WebApiOperateDbInfo();
            return _webApiInfo.OPAPI_SetCustImage(pRt, ref pMsg);
        }


        [WebMethod]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public void OPAPI_SetOperateTableHis(OPAPI_SetOperateTableHisRt pRt, ref string pMsg) {
            WebApiOperateDbInfo _webApiInfo = new WebApiOperateDbInfo();
            _webApiInfo.OPAPI_SetOperateTableHis(pRt, ref pMsg);
        }

        [WebMethod]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public List<OPAPI_GetOperateTableHisListResult> OPAPI_GetOperateTableHisList(OPAPI_GetOperateTableHisListRt pRt, ref string pMsg) {
            WebApiOperateDbInfo _webApiInfo = new WebApiOperateDbInfo();
            List<OPAPI_GetOperateTableHisListResult> _rtnList = _webApiInfo.OPAPI_GetOperateTableHisList(pRt, ref pMsg);
            return _rtnList;
        }

        [WebMethod]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public void OPAPI_SetOpFollowStaffStatus(OPAPI_SetOpFollowStaffStatusRt pRt, ref string pMsg) {
            WebApiOperateDbInfo _webApiInfo = new WebApiOperateDbInfo();
            _webApiInfo.OPAPI_SetOpFollowStaffStatus(pRt, ref pMsg);

        }

        [WebMethod]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public List<OPAPI_GetOpFollowStaffInfoResult> OPAPI_GetOpFollowStaffInfo(OPAPI_GetOpFollowStaffInfoRt pRt, ref string pMsg) {
            WebApiOperateDbInfo _webApiInfo = new WebApiOperateDbInfo();
            List<OPAPI_GetOpFollowStaffInfoResult> _rtnList = _webApiInfo.OPAPI_GetOpFollowStaffInfo(pRt, ref pMsg);
            return _rtnList;
        }

        [WebMethod]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public void OPAPI_SetOperateTranFollowMovementStatus(OPAPI_SetOperateTranFollowMovementStatusRt pRt, ref string pMsg) {
            WebApiOperateDbInfo _webApiInfo = new WebApiOperateDbInfo();
            _webApiInfo.OPAPI_SetOperateTranFollowMovementStatus(pRt, ref pMsg);

        }

        [WebMethod]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public void OPAPI_SetOperateTranFollowDtlStatus(OPAPI_SetOperateTranFollowDtlStatusRt pRt, ref string pMsg) {
            WebApiOperateDbInfo _webApiInfo = new WebApiOperateDbInfo();
            _webApiInfo.OPAPI_SetOperateTranFollowDtlStatus(pRt, ref pMsg);

        }

        [WebMethod]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public void OPAPI_SetOpStaffLocationMovementStatus(OPAPI_SetOpStaffLocationMovementStatusRt pRt, ref string pMsg) {
            WebApiOperateDbInfo _webApiInfo = new WebApiOperateDbInfo();
            _webApiInfo.OPAPI_SetOpStaffLocationMovementStatus(pRt, ref pMsg);

        }

        [WebMethod]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public List<OPAPI_GetOpStaffLocationMovementInfoResult> OPAPI_GetOpStaffLocationMovementInfo(OPAPI_GetOpStaffLocationMovementInfoRt pRt, ref string pMsg) {
            WebApiOperateDbInfo _webApiInfo = new WebApiOperateDbInfo();
            var _rtnList = _webApiInfo.OPAPI_GetOpStaffLocationMovementInfo(pRt, ref pMsg);
            return _rtnList;
        }

        [WebMethod]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public List<OPAPI_GetOperateTranFollowListResult> OPAPI_GetOperateTranFollowList(OPAPI_GetOperateTranFollowListRt pRt, ref string pMsg) {
            WebApiOperateDbInfo _webApiInfo = new WebApiOperateDbInfo();
            var _rtnList = _webApiInfo.OPAPI_GetOperateTranFollowList(pRt, ref pMsg);
            return _rtnList;
        }

        [WebMethod]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public void OPAPI_SetOperateTranFollowStatus(OPAPI_SetOperateTranFollowStatusRt pRt, ref string pMsg) {
            WebApiOperateDbInfo _webApiInfo = new WebApiOperateDbInfo();
            _webApiInfo.OPAPI_SetOperateTranFollowStatus(pRt, ref pMsg);

        }
    }
}
