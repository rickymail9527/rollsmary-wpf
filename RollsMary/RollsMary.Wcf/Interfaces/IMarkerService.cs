using System.ServiceModel;
using System.ServiceModel.Web;
using RollsMary.Data.DataContext.MarkerContext;
using RollsMary.Data.RequestModels;
using RollsMary.Data.RequestModels.Marker;
using RollsMary.Wcf.Behaviors;
using RollsMary.Wcf.ResponseModels.Marker;

namespace RollsMary.Wcf.Interfaces {

    [ServiceContract]
    public interface IMarkerService {

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentCredit")]
        GetAgentCreditRp GetAgentCredit(GetAgentCreditRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentCredit_ByFilter")]
        GetAgentCredit_ByFilterRp GetAgentCredit_ByFilter(GetAgentCredit_ByFilterRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCapitalTran")]
        GetCapitalTranRp GetCapitalTran(GetCapitalTranRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetGetCapitalTran_ByRowID")]
        GetCapitalTran_ByRowIDRp GetGetCapitalTran_ByRowID(RollsMary.Data.RequestModels.GetByRowIdRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCapitalTranWithSameRefNo")]
        GetCapitalTranWithSameRefNoRp GetCapitalTranWithSameRefNo(GetCapitalTranWithSameRefNoRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCreditTran_ByKey")]
        GetCreditTran_ByKeyRp GetCreditTran_ByKey(RollsMary.Data.RequestModels.GetByKeyRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetCreditTran")]
        string SetCreditTran(SetCreditTranRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetCapitalTran")]
        string SetCapitalTran(SetCapitalTranRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/CheckBindingBPlayRefNo")]
        ResponseModels.CollectionRp<CheckBindingBPlayRefNoResult> CheckBindingBPlayRefNo(CheckBindingRefNoRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/CheckBindingFBPlayRefNo")]
        ResponseModels.CollectionRp<CheckBindingFBPlayRefNoResult> CheckBindingFBPlayRefNo(CheckBindingRefNoRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/CheckBindingForeignTourNo")]
        ResponseModels.CollectionRp<CheckBindingForeignTourNoResult> CheckBindingForeignTourNo(CheckBindingRefNoRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/CheckBindingOperateRefNo")]
        ResponseModels.CollectionRp<CheckBindingOperateRefNoResult> CheckBindingOperateRefNo(CheckBindingRefNoRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetSpecialIOUTranByCage")]
        GetSpecialIOUTranByCageRp GetSpecialIOUTranByCage(GetSpecialIOUTranByCageRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetSpecialIOUTranReturn")]
        GetSpecialIOUTranReturnRp GetSpecialIOUTranReturn(GetSpecialIOUTranReturnRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/CreditCheckExists")]
        ResponseModels.BoolRp CreditCheckExists(CreditCheckExistsRt pRt);

        //Marker 貸款管理"

        #region "Marker 貸款管理"

        //GetIOUTran_ByCage
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetIOUTran_ByCage")]
        GetIOUTran_ByCageRp GetIOUTran_ByCage(GetIOUTran_ByCageRt pRt);

        //GetIOUTran_Return
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetIOUTran_Return")]
        GetIOUTran_ReturnRp GetIOUTran_Return(GetIOUTran_ReturnRt pRt);

        //GetIOUTran_Return_MarkerDtl
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetIOUTran_Return_MarkerDtl")]
        GetIOUTran_Return_MarkerDtlRp GetIOUTran_Return_MarkerDtl(GetIOUTran_ReturnRt pRt);

        //GetIOUTran_ByRowID
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetIOUTran_ByRowID")]
        GetIOUTran_ByRowIDRp GetIOUTran_ByRowID(GetIOUTran_ByRowIDRt pRt);

        //Comment原因：沒有用到，改為Set_TransferCentre
        //SetIOUTran
        //[OperationInspectorBehavior]
        //[OperationContract]
        //[WebInvoke(Method = "POST", UriTemplate = "/SetIOUTran")]
        //SetIOUTranRp SetIOUTran(SetIOUTranRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetIOUPenalty_Grp_FirstRow")]
        GetIOUPenalty_Grp_FirstRow_MarkerRp GetIOUPenalty_Grp_FirstRow(GetIOUPenalty_Grp_FirstRow_MarkerRt pRt);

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
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentAuthByCodeIn")]
        GetAgentAuthByCodeInRp GetAgentAuthByCodeIn(GetAgentAuthByCodeInRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetIOUBonusStatus")]
        GetIOUBonusStatusRp GetIOUBonusStatus(GetIOUBonusStatusRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetIOUCreditSummary")]
        GetIOUCreditSummaryRp GetIOUCreditSummary(GetIOUCreditSummaryRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetIOUCreditSummaryV2")]
        GetIOUCreditSummaryV2Rp GetIOUCreditSummaryV2(GetIOUCreditSummaryV2Rt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCapitalTranFreezeDtl_Amount_ByRefNoIOUType")]
        GetCapitalTranFreezeDtl_Amount_ByRefNoIOUTypeRp GetCapitalTranFreezeDtl_Amount_ByRefNoIOUType(GetCapitalTranFreezeDtl_Amount_ByRefNoIOUTypeRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentIOUContractNoList")]
        GetAgentIOUContractNoListRp GetAgentIOUContractNoList(GetAgentIOUContractNoListRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentSummary_UpLvInfo")]
        GetAgentSummary_UpLvInfoRp GetAgentSummary_UpLvInfo(GetAgentSummary_UpLvInfoRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetIOUTran_Count_WithSameRefNo")]
        GetIOUTran_Count_WithSameRefNoRp GetIOUTran_Count_WithSameRefNo(GetIOUTran_Count_WithSameRefNoRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCustWinLossTranOnBoard")]
        GetCustWinLossTranOnBoardRp GetCustWinLossTranOnBoard(GetCustWinLossTranOnBoardRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentChipSummary_AmountByCurrCode")]
        GetAgentChipSummary_AmountByCurrCodeRp GetAgentChipSummary_AmountByCurrCode(GetAgentChipSummary_AmountByCurrCodeRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentSummary_BAmountByCurrCode")]
        GetAgentSummary_BAmountByCurrCodeRp GetAgentSummary_BAmountByCurrCode(GetAgentSummary_BAmountByCurrCodeRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentSummary_HoldChipAmtByCurrCode")]
        GetAgentSummary_HoldChipAmtByCurrCodeRp GetAgentSummary_HoldChipAmtByCurrCode(GetAgentSummary_HoldChipAmtByCurrCodeRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetChipTran")]
        GetChipTranRp GetChipTran(GetChipTranRt pRt);


        #endregion "Marker 貸款管理"

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetSpecialIOUTranByCage_Return")]
        GetSpecialIOUTranByCage_ReturnRp GetSpecialIOUTranByCage_Return(GetSpecialIOUTranByCage_ReturnRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetSpecialIOUTran_SameRefNo")]
        GetSpecialIOUTran_SameRefNoRp GetSpecialIOUTran_SameRefNo(GetSpecialIOUTran_SameRefNoRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetIOUTran_BySIOURefNo")]
        GetIOUTran_BySIOURefNoRp GetIOUTran_BySIOURefNo(GetIOUTran_BySIOURefNoRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetSpecialIOUTran_ByRowId")]
        GetSpecialIOUTran_ByRowIdRp GetSpecialIOUTran_ByRowId(GetSpecialIOUTran_ByRowIdRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetSPOrIOUTranForRelation")]
        GetSPOrIOUTranForRelationRp GetSPOrIOUTranForRelation(GetSPOrIOUTranForRelationRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/CheckForeignTourNo")]
        CheckForeignTourNoRp CheckForeignTourNo(CheckForeignTourNoRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetVwIOUTran_ByRowIDOutStanding")]
        GetVwIOUTran_ByRowIDOutStandingRp GetVwIOUTran_ByRowIDOutStanding(GetVwIOUTran_ByRowIDOutStandingRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetIOUTran_RptAust")]
        GetIOUTran_RptAustRp GetIOUTran_RptAust(GetIOUTran_RptAustRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentByCodeIn")]
        GetAgentByCodeInRp GetAgentByCodeIn(RollsMary.Data.RequestModels.GetAgentByCodeInRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentSelfTotalAmtByAgentCodeIn")]
        GetAgentSelfTotalAmtByAgentCodeInRp GetAgentSelfTotalAmtByAgentCodeIn(GetAgentSelfTotalAmtByAgentCodeInRt pRt);

        //#region "sms"
        //[OperationInspectorBehavior][OperationContract]
        //[WebInvoke(Method = "POST", UriTemplate = "/GetSMSLvl1Template")]
        //GetSMSLvl1TemplateRp GetSMSLvl1Template(GetSMSTemplateRt pRt);

        //[OperationInspectorBehavior][OperationContract]
        //[WebInvoke(Method = "POST", UriTemplate = "/GetSMSLvl2Template")]
        //GetSMSLvl2TemplateRp GetSMSLvl2Template(GetSMSTemplateRt pRt);

        //[OperationInspectorBehavior][OperationContract]
        //[WebInvoke(Method = "POST", UriTemplate = "/GetSMSLvl3Template")]
        //GetSMSLvl3TemplateRp GetSMSLvl3Template(GetSMSTemplateRt pRt);

        //[OperationInspectorBehavior][OperationContract]
        //[WebInvoke(Method = "POST", UriTemplate = "/GetLastRowDataWithName")]
        //GetDataTableRp GetLastRowDataWithName(GetLastRowDataWithNameRt pRt);

        //[OperationInspectorBehavior][OperationContract]
        //[WebInvoke(Method = "POST", UriTemplate = "/GetDataWithStoredProcedure")]
        //GetDataTableRp GetDataWithStoredProcedure(GetDataWithStoredProcedureRt pRt);
        //#endregion "sms"

        #region Marker 月結貸款配置管理

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetIOUBonusWorkList")]
        GetIOUBonusWorkListRp GetIOUBonusWorkList(GetIOUBonusWorkListRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetIOUBonusWorkList")]
        SetIOUBonusWorkListRp SetIOUBonusWorkList(SetIOUBonusWorkListRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetIOUBonusWorkListDtl")]
        GetIOUBonusWorkListDtlRp GetIOUBonusWorkListDtl(GetIOUBonusWorkListDtlRt pRt);

        #endregion Marker 月結貸款配置管理

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetIOUPenaltyGenInfo")]
        GetIOUPenaltyGenInfoRp GetIOUPenaltyGenInfo(GetIOUPenaltyGenInfoRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetRptIOUPenalty_Dtl")]
        GetRptIOUPenalty_DtlRp GetRptIOUPenalty_Dtl(GetRptIOUPenalty_DtlRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetSpecialIOUPenalty_Dtl")]
        GetSpecialIOUPenalty_DtlRp GetSpecialIOUPenalty_Dtl(GetSpecialIOUPenalty_DtlRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentCapital")]
        GetAgentCapitalRp GetAgentCapital(GetAgentCapitalRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentCredit_AgentSummary")]
        GetAgentCredit_AgentSummaryRp GetAgentCredit_AgentSummary(GetAgentCapitalRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetPrintData_IOUTran")]
        GetPrintData_IOUTranRp GetPrintData_IOUTran(GetPrintData_IOUTranRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetIOUTran_BySearch")]
        GetIOUTran_BySearchRp GetIOUTran_BySearch(GetIOUTran_BySearchRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetSpIOUTran_BySearch")]
        GetSpIOUTran_BySearchRp GetSpIOUTran_BySearch(GetIOUTran_BySearchRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCheckAgentCreditExpireDay")]
        GetCheckAgentCreditExpiryDateRp GetCheckAgentCreditExpiryDate(GetCheckAgentCreditExpiryDateRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetIOUContractNo")]
        GetIOUContractNoRp GetIOUContractNo(GetIOUContractNoRt pRt);


        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetIOUTran_ByGuid")]
        GetIOUTran_ByGuidRp GetIOUTran_ByGuid(GetIOUTran_ByGuidRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetIOUTranSource_ByGuid")]
        GetIOUTranSource_ByGuidRp GetIOUTranSource_ByGuid(GetIOUTran_ByGuidRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCreditTranPresetByAgentCodeIn")]
        GetCreditTranPresetByAgentCodeInRp GetCreditTranPresetByAgentCodeIn(GetCreditTranPresetByAgentCodeInRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCreditApplicationList")]
        GetCreditApplicationListRp GetCreditApplicationList(GetCreditApplicationListRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCreditTranPresetByRowID")]
        GetCreditTranPresetByRowIDRp GetCreditTranPresetByRowID(GetByRowIdRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetCreditTranPreset")]
        SetCreditTranPresetRp SetCreditTranPreset(SetCreditTranPresetRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetCreditTranPresetAmtDateExtend")]
        SetCreditTranPresetAmtDateExtendRp SetCreditTranPresetAmtDateExtend(SetCreditTranPresetAmtDateExtendRt pRt);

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
        [WebInvoke(Method = "POST", UriTemplate = "/SetIOUTranRoveRefNo")]
        SetIOUTranRoveRefNoRp SetIOUTranRoveRefNo(SetIOUTranRoveRefNoRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetIOUTranForRoveRefNo")]
        GetIOUTranForRoveRefNoRp GetIOUTranForRoveRefNo(GetIOUTranForRoveRefNoRt pRt);
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetProcessTelebetAgentWalletTran")]
        SetProcessTelebetAgentWalletTranRp SetProcessTelebetAgentWalletTran(SetProcessTelebetAgentWalletTranRt pRt);
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetTelebetAgentWalletTranByRowID")]
        GetTelebetAgentWalletTranByRowIDRp GetTelebetAgentWalletTranByRowID(GetTelebetAgentWalletTranByRowIDRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/CheckAgentIsCanCancelCredit")]
        CheckAgentIsCanCancelCreditRp CheckAgentIsCanCancelCredit(CheckAgentIsCanCancelCreditRt pRt);

        //OP#19745 加GUID 到LOG (eIVRActionVerifyRequestDtl.wTranGuid)
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetIVRActionVerifyRequestDtlByRid")]
        GetIVRActionVerifyRequestDtlByRidRp GetIVRActionVerifyRequestDtlByRid(GetIVRActionVerifyRequestDtlByRidRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetIVRActionVerifyRequestDtl")]
        SetIVRActionVerifyRequestDtlRp SetIVRActionVerifyRequestDtl(SetIVRActionVerifyRequestDtlRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetBPlayTranDtl_Marker")]
        GetBPlayTranDtl_MarkerRp GetBPlayTranDtl_Marker(GetBPlayTranDtl_MarkerRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetBlackListInfoByMatchKeyV2")]
        GetBlackListInfoByMatchKeyV2Rp GetBlackListInfoByMatchKeyV2(GetBlackListInfoByMatchKeyV2Rt pRt);

        #region "SUNERP"
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetTelebetWalletTranByRowID")]
        GetTelebetWalletTranByRowIDRp GetTelebetWalletTranByRowID(GetTelebetWalletTranByRowIDRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetProcessTelebetWalletTran")]
        SetProcessTelebetWalletTranRp SetProcessTelebetWalletTran(SetProcessTelebetWalletTranRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentOverdueMarkerSummaryByAgentCodeIn")]
        GetAgentOverdueMarkerSummaryByAgentCodeInRp GetAgentOverdueMarkerSummaryByAgentCodeIn(GetAgentOverdueMarkerSummaryByAgentCodeInRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetInstantRebateApplication_ByAgentCodeIn")]
        GetInstantRebateApplication_ByAgentCodeInRp GetInstantRebateApplication_ByAgentCodeIn(GetInstantRebateApplication_ByAgentCodeInRt pRt);
        #endregion "SUNERP"

    }
}