using RollsMary.Data.RequestModels.Store;
using RollsMary.Wcf.Behaviors;
using RollsMary.Wcf.ResponseModels.Store;
using System.ServiceModel;
using System.ServiceModel.Web;

namespace RollsMary.Wcf.Interfaces {

    [ServiceContract]
    public interface IStoreService {

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetChipTran")]
        GetChipTranRp GetChipTran(GetChipTranRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentChipsByCage")]
        GetAgentChipsByCageRp GetAgentChipsByCage(GetAgentChipsByCageRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetIOUOutstandingByAgent")]
        GetIOUOutstandingByAgentRp GetIOUOutstandingByAgent(GetIOUOutstandingByAgentRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetIOUOutstandingByAgent_IOUStore")]
        GetIOUOutstandingByAgent_IOUStoreRp GetIOUOutstandingByAgent_IOUStore(GetIOUOutstandingByAgentRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetChipIIOURefNo_ByAgent")]
        GetChipIIOURefNo_ByAgentRp GetChipIIOURefNo_ByAgent(GetChipIIOURefNo_ByAgentRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetChipIIOURefNo_ByAgentAll")]
        GetChipIIOURefNo_ByAgentAllRp GetChipIIOURefNo_ByAgentAll(GetChipIIOURefNo_ByAgentRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCapitalTran_Store")]
        GetCapitalTran_StoreRp GetCapitalTran_Store(GetCapitalTran_StoreRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCapitalTran_Store_RowID")]
        GetCapitalTran_Store_RowIDRp GetCapitalTran_Store_RowID(RollsMary.Data.RequestModels.GetByRowIdRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCapitalTran_Store_RefNo")]
        GetCapitalTran_Store_RefNoRp GetCapitalTran_Store_RefNo(GetCapitalTran_Store_RefNoRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetMonthlyInterestWorkList")]
        GetMonthlyInterestWorkListRp GetMonthlyInterestWorkList(GetMonthlyInterestWorkListRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetMonthlyInterestWorkPartialPointList")]
        GetMonthlyInterestWorkPartialPointListRp GetMonthlyInterestWorkPartialPointList(GetMonthlyInterestWorkPartialPointListRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetProcessMonthlyInterest")]
        SetProcessMonthlyInterestRp SetProcessMonthlyInterest(SetProcessMonthlyInterestRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "Post", UriTemplate = "/GetIOU_OSList")]
        GetIOU_OSListRp GetIOU_OSList(GetIOU_OSListRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "Post", UriTemplate = "/GetAgentByCodeIn")]
        ResponseModels.Marker.GetAgentByCodeInRp GetAgentByCodeIn(RollsMary.Data.RequestModels.GetAgentByCodeInRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetChipTran_RowID")]
        GetChipTran_RowIDRp GetChipTran_RowID(RollsMary.Data.RequestModels.GetByRowIdRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetChipTran_RefNo")]
        GetChipTran_RefNoRp GetChipTran_RefNo(GetChipTran_RefNoRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetChipTranWithSameRefNo")]
        GetChipTranWithSameRefNoRp GetChipTranWithSameRefNo(GetChipTranWithSameRefNoRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentAuthByCodeIn")]
        GetAgentAuthByCodeInRp GetAgentAuthByCodeIn(GetAgentAuthByCodeInRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetIOUTran_ByRowID_Store")]
        GetIOUTran_ByRowID_StoreRp GetIOUTran_ByRowID_Store(GetIOUTran_ByRowID_StoreRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetChipTran_BySearch")]
        GetChipTran_BySearchRp GetChipTran_BySearch(GetChipTran_BySearchRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCapitalTranWithSameRefNo")]
        GetCapitalTranWithSameRefNoRp GetCapitalTranWithSameRefNo(GetCapitalTranWithSameRefNoRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCapitalTran_ByAgent_Hold")]
        GetCapitalTran_ByAgent_HoldRp GetCapitalTran_ByAgent_Hold(GetCapitalTranRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCapitalTran_ByAgent_Mth")]
        GetCapitalTran_ByAgent_MthRp GetCapitalTran_ByAgent_Mth(GetCapitalTranRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCapitalTran_ByAgent_Store")]
        GetCapitalTran_ByAgent_StoreRp GetCapitalTran_ByAgent_Store(GetCapitalTranRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetIOUAllowFreeze_ByAgent")]
        GetIOUAllowFreeze_ByAgentRp GetIOUAllowFreeze_ByAgent(GetCapitalTranRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCapitalTran_ByAgent_Freeze")]
        GetCapitalTran_ByAgent_FreezeRp GetCapitalTran_ByAgent_Freeze(GetCapitalTranRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCapitalTran_ByAgent_GroupM")]
        GetCapitalTran_ByAgent_GroupMRp GetCapitalTran_ByAgent_GroupM(GetCapitalTranRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GenAccessToken")]
        ResponseModels.GenAccessTokenRp GenAccessToken(RollsMary.Data.RequestModels.GenAccessTokenRt rt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/ExcelExport")]
        ResponseModels.Report.GetExcelExportRp ExcelExport(RollsMary.Data.RequestModels.GetExcelExportRt rt);


        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetIOUTran_RptAust")]
        GetIOUTran_RptAustRp GetIOUTran_RptAust(GetIOUTran_RptAustRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetPrintData_IOUTran")]
        GetPrintData_IOUTranRp GetPrintData_IOUTran(GetPrintData_IOUTranRt pRt);


        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentHoldAmount_ByCurrCode")]
        GetAgentHoldAmount_ByCurrCodeRp GetAgentHoldAmount_ByCurrCode(GetAgentChipsByCageRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCreditTranCapitalAmt")]
        GetCreditTranCapitalAmtRp GetCreditTranCapitalAmt(GetCreditTranCapitalAmtRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetChipTranDtlTelebet")]
        SetChipTranDtlTelebetRp SetChipTranDtlTelebet(SetChipTranDtlTelebetRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetChipTranMapping_ByAgent")]
        GetChipTranMapping_ByAgentRp GetChipTranMapping_ByAgent(GetChipTranMapping_ByAgentRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetChipTranMapping_ByChipTranRID")]
        GetChipTranMapping_ByChipTranRIDRp GetChipTranMapping_ByChipTranRID(GetChipTranMapping_ByChipTranRIDRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetGroupMarkerInfo_ByAgent")]
        GetGroupMarkerInfo_ByAgentRp GetGroupMarkerInfo_ByAgent(GetGroupMarkerInfo_ByAgentRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetRollTranForGroupMarkerInfo")]
        GetRollTranForGroupMarkerInfoRp GetRollTranForGroupMarkerInfo(GetRollTranForGroupMarkerInfoRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetWinLossDtlForGroupMarkerInfo")]
        GetWinLossDtlForGroupMarkerInfoRp GetWinLossDtlForGroupMarkerInfo(GetWinLossDtlForGroupMarkerInfoRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetPropsChipTran")]
        SetPropsChipTranRp SetPropsChipTran(SetPropsChipTranRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetTelebetTranDtl")]
        GetTelebetTranDtlRp GetTelebetTranDtl(GetTelebetTranDtlRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetTelebetTranDtl")]
        SetTelebetTranDtlRp SetTelebetTranDtl(SetTelebetTranDtlRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetBatchMonthlyInterest")]
        string SetBatchMonthlyInterest(SetProcessMonthlyInterestRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetChipTranMapping")]
        SetChipTranMappingRp SetChipTranMapping(SetChipTranMappingRt pRt);
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetTelebetAgentWalletTranByRowID")]
        GetTelebetAgentWalletTranByRowIDRp GetTelebetAgentWalletTranByRowID(GetTelebetAgentWalletTranByRowIDRt pRt);
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetProcessTelebetAgentWalletTran")]
        SetProcessTelebetAgentWalletTranRp SetProcessTelebetAgentWalletTran(SetProcessTelebetAgentWalletTranRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetIVRActionVerifyRequestDtlByRid_Store")]
        GetIVRActionVerifyRequestDtlByRid_StoreRp GetIVRActionVerifyRequestDtlByRid_Store(GetIVRActionVerifyRequestDtlByRid_StoreRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetIVRActionVerifyRequestDtl")]
        SetIVRActionVerifyRequestDtlRp SetIVRActionVerifyRequestDtl(SetIVRActionVerifyRequestDtlRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentIsCreateQualified")]
        GetAgentIsCreateQualifiedRp GetAgentIsCreateQualified(GetAgentIsCreateQualifiedRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/CheckAgentIsCreateQualified")]
        ResponseModels.SetBaseRp CheckAgentIsCreateQualified(CheckAgentIsCreateQualifiedRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetBPlayTranDtl_Store")]
        GetBPlayTranDtl_StoreRp GetBPlayTranDtl_Store(GetBPlayTranDtl_StoreRt pRt);

        // 2019-08-19 客人名稱名稱中客人黑名單時需要彈出提示並顯示
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetBlackListInfoByMatchKeyV2")]
        GetBlackListInfoByMatchKeyV2Rp GetBlackListInfoByMatchKeyV2(GetBlackListInfoByMatchKeyV2Rt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentDailyCashOut")]
        GetAgentDailyCashOutRp GetAgentDailyCashOut(GetAgentDailyCashOutRt pRt);

        //[OperationInspectorBehavior]
        //[OperationContract]
        //[WebInvoke(Method = "POST", UriTemplate = "/GetUsrSMSTel_CountTel")]
        //GetUsrSMSTel_CountTelRp GetUsrSMSTel_CountTel(GetUsrSMSTel_CountTelRt pRt);

        #region "SUNERP"

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SendOpTeleBetMonitoringSMS")]
        SendOpTeleBetMonitoringSMSRp SendOpTeleBetMonitoringSMS(SendOpTeleBetMonitoringSMSRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentOverdueMarkerSummaryByAgentCodeIn")]
        GetAgentOverdueMarkerSummaryByAgentCodeInRp GetAgentOverdueMarkerSummaryByAgentCodeIn(GetAgentOverdueMarkerSummaryByAgentCodeInRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentProfileHoldChipTranList")]
        GetAgentProfileHoldChipTranListRp GetAgentProfileHoldChipTranList(GetAgentProfileHoldChipTranListRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetTelebetPropsChipTranByRowId")]
        SetTelebetPropsChipTranByRowIdRp SetTelebetPropsChipTranByRowId(SetTelebetPropsChipTranByRowIdRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetTelebetPropsChipTranListByRowID")]
        GetTelebetPropsChipTranListByRowIDRp GetTelebetPropsChipTranListByRowID(GetTelebetPropsChipTranListByRowIDRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetProgramCentreAgent")]
        GetProgramCentreAgentRp GetProgramCentreAgent(GetProgramCentreAgentRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SendSunERPSMSResult")]
        SendSunERPSMSResultRp SendSunERPSMSResult(SendSunERPSMSResultRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetRollingApplication_ByAgentCodeIn")]
        GetRollingApplication_ByAgentCodeInRp GetRollingApplication_ByAgentCodeIn(GetRollingApplication_ByAgentCodeInRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetRollingApplicationAgent_ByAPPRID")]
        GetRollingApplicationAgent_ByAPPRIDRp GetRollingApplicationAgent_ByAPPRID(GetRollingApplicationAgent_ByAPPRIDRt pRt);
        #endregion "SUNERP"


    }
}