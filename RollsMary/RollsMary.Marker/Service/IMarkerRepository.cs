using System.Threading.Tasks;
using RollsMary.Marker.MarkerService;
using RollsMary.Share.Global.Constants;

namespace RollsMary.Marker.Service {
    public interface IMarkerRepository {
        Task<GetAgentCreditRp> GetAgentCredit(GetAgentCreditRt pRt);


        Task<GetAgentCredit_ByFilterRp> GetAgentCredit_ByFilter(long? RowID, string agentCodein, string status);

        Task<GetCapitalTranRp> GetCapitalTran(GetCapitalTranRt pRt);

        Task<GetCapitalTran_ByRowIDRp> GetGetCapitalTran_ByRowID(long RowID);

        Task<GetCapitalTranWithSameRefNoRp> GetCapitalTranWithSameRefNo(string pRefNo, long pRowId);

        Task<GetCreditTran_ByKeyRp> GetCreditTran_ByKey(long? RowID, string agentCodein = null);

        Task<string> SetCreditTran(GetAgentCreditResult pData, ActionType pActionType);

        Task<string> SetCapitalTran(GetCapitalTranResult pData, ActionType pActionType);

        Task<CheckBindingBPlayRefNoResultCollectionRp> CheckBindingBPlayRefNo(string pRefNo, string pBindType);

        Task<CheckBindingForeignTourNoResultCollectionRp> CheckBindingForeignTourNo(string pRefNo, string pBindType);

        Task<CheckBindingOperateRefNoResultCollectionRp> CheckBindingOperateRefNo(string pRefNo, string pBindType);

        Task<BoolRp> CreditCheckExists(string pAgentCodeIn, string pCurrCode);

        Task<GetSpecialIOUTranByCageRp> GetSpecialIOUTranByCage(GetSpecialIOUTranByCageRt pRt);

        #region "Marker 貸款管理"
        Task<GetIOUTran_ByCageRp> GetIOUTran_ByCage(GetIOUTran_ByCageRt pRt);
        Task<GetIOUTran_ReturnRp> GetIOUTran_Return(GetIOUTran_ReturnRt pRt);
        Task<GetIOUTran_ByRowIDRp> GetIOUTran_ByRowID(GetIOUTran_ByRowIDRt pRt);
        //comment原因：沒有用到，改為Set_TransferCentre
        //Task<SetIOUTranRp> SetIOUTran(SetIOUTranRt pRt);
        /// <summary>
        ///取得M息,  MarkerDtlViewModel & 	SpecialMarkerDtlViewModel會用到.
        /// 舊代碼：Wcf.QuerySP.cs-> GetIOUPenalty_Grp  + lo.Entities.OrderBy(q => q.wCompNo).ThenBy(q => q.wRefNo).FirstOrDefault()
        /// </summary>
        Task<GetIOUPenalty_Grp_FirstRow_MarkerRp> GetIOUPenalty_Grp_FirstRow(GetIOUPenalty_Grp_FirstRow_MarkerRt pRt);
        Task<GenAccessTokenRp> GenAccessToken(string pRt);
        Task<GetExcelExportRp> GetExcelExport(string pToken);

        Task<GetAgentAuthByCodeInRp> GetAgentAuthByCodeIn(GetAgentAuthByCodeInRt pRt);
        Task<GetIOUBonusStatusRp> GetIOUBonusStatus(GetIOUBonusStatusRt pRt);
        Task<GetIOUCreditSummaryRp> GetIOUCreditSummary(GetIOUCreditSummaryRt pRt);
        Task<GetIOUCreditSummaryV2Rp> GetIOUCreditSummaryV2Async(GetIOUCreditSummaryV2Rt pRt);
        GetIOUCreditSummaryV2Rp GetIOUCreditSummaryV2(GetIOUCreditSummaryV2Rt pRt);
        Task<GetCapitalTranFreezeDtl_Amount_ByRefNoIOUTypeRp> GetCapitalTranFreezeDtl_Amount_ByRefNoIOUType(GetCapitalTranFreezeDtl_Amount_ByRefNoIOUTypeRt pRt);
        Task<GetAgentIOUContractNoListRp> GetAgentIOUContractNoList(GetAgentIOUContractNoListRt pRt);
        Task<GetAgentSummary_UpLvInfoRp> GetAgentSummary_UpLvInfo(GetAgentSummary_UpLvInfoRt pRt);
        Task<GetIOUTran_Count_WithSameRefNoRp> GetIOUTran_Count_WithSameRefNo(GetIOUTran_Count_WithSameRefNoRt pRt);
        Task<GetCustWinLossTranOnBoardRp> GetCustWinLossTranOnBoard(GetCustWinLossTranOnBoardRt pRt);
        Task<GetIOUTran_Return_MarkerDtlRp> GetIOUTran_Return_MarkerDtl(GetIOUTran_ReturnRt pRt);
        Task<GetAgentChipSummary_AmountByCurrCodeRp> GetAgentChipSummary_AmountByCurrCode(GetAgentChipSummary_AmountByCurrCodeRt pRt);
        GetAgentSummary_BAmountByCurrCodeRp GetAgentSummary_BAmountByCurrCode(GetAgentSummary_BAmountByCurrCodeRt pRt);
        GetAgentSummary_HoldChipAmtByCurrCodeRp GetAgentSummary_HoldChipAmtByCurrCode(GetAgentSummary_HoldChipAmtByCurrCodeRt pRt);
        GetChipTranRp GetChipTran(GetChipTranRt pRt);
        GetAgentSelfTotalAmtByAgentCodeInRp GetAgentSelfTotalAmtByAgentCodeIn(GetAgentSelfTotalAmtByAgentCodeInRt pRt);
        #endregion "Marker 貸款管理"

        Task<GetSpecialIOUTranReturnRp> GetSpecialIOUTranReturn(GetSpecialIOUTranReturnRt pRt);

        Task<GetSpecialIOUTranByCage_ReturnRp> GetSpecialIOUTranByCage_Return(GetSpecialIOUTranByCage_ReturnRt pRt);

        Task<GetSpecialIOUTran_SameRefNoRp> GetSpecialIOUTran_SameRefNo(GetSpecialIOUTran_SameRefNoRt pRt);

        Task<GetIOUTran_BySIOURefNoRp> GetIOUTran_BySIOURefNo(GetIOUTran_BySIOURefNoRt pRt);

        Task<GetSpecialIOUTran_ByRowIdRp> GetSpecialIOUTran_ByRowId(GetSpecialIOUTran_ByRowIdRt pRt);

        Task<GetSPOrIOUTranForRelationRp> GetSPOrIOUTranForRelation(GetSPOrIOUTranForRelationRt pRt);

        Task<CheckForeignTourNoRp> CheckForeignTourNo(CheckForeignTourNoRt pRt);

        Task<GetVwIOUTran_ByRowIDOutStandingRp> GetVwIOUTran_ByRowIDOutStanding(GetVwIOUTran_ByRowIDOutStandingRt pRt);

        Task<GetIOUTran_RptAustRp> GetIOUTran_RptAust(GetIOUTran_RptAustRt pRt);

        Task<GetAgentByCodeInRp> GetAgentByCodeIn(GetAgentByCodeInRt pRt);

        Task<GetCheckAgentCreditExpiryDateRp> GetCheckAgentCreditExpiryDateAsync(GetCheckAgentCreditExpiryDateRt pRt);

        #region "sms"
        //Task<GetSMSLvl1TemplateRp> GetSMSLvl1Template(string pTemplateType, int pRecipientType, string LangType, int pPageSize, int pPageNum);
        //Task<GetSMSLvl2TemplateRp> GetSMSLvl2Template(string pTemplateType, int pRecipientType, string LangType, int pPageSize, int pPageNum);
        //Task<GetSMSLvl3TemplateRp> GetSMSLvl3Template(string pTemplateType, int pRecipientType, string LangType, int pPageSize, int pPageNum);
        //Task<GetDataTableRp> GetLastRowDataWithName(string pName);
        //Task<GetDataTableRp> GetDataWithStoredProcedure(string pStoreProcedureName, long pRowID);
        #endregion "sms"

        #region //Marker月結貸款配置管理
        Task<GetIOUBonusWorkListRp> GetIOUBonusWorkList(GetIOUBonusWorkListRt pRt);
        Task<SetIOUBonusWorkListRp> SetIOUBonusWorkList(SetIOUBonusWorkListRt pRt);
        Task<GetIOUBonusWorkListDtlRp> GetIOUBonusWorkListDtl(GetIOUBonusWorkListDtlRt pRt);
        #endregion

        Task<GetIOUPenaltyGenInfoRp> GetIOUPenaltyGenInfo(GetIOUPenaltyGenInfoRt pRt);

        Task<GetRptIOUPenalty_DtlRp> GetRptIOUPenalty_Dtl(GetRptIOUPenalty_DtlRt pRt);

        Task<GetSpecialIOUPenalty_DtlRp> GetSpecialIOUPenalty_Dtl(GetSpecialIOUPenalty_DtlRt pRt);

        GetAgentCapitalRp GetAgentCapital(GetAgentCapitalRt pRt);

        GetAgentCredit_AgentSummaryRp GetAgentCredit_AgentSummary(GetAgentCapitalRt pRt);

        Task<GetPrintData_IOUTranRp> GetPrintData_IOUTran(GetPrintData_IOUTranRt pRt);

        Task<GetIOUTran_BySearchRp> GetIOUTran_BySearch(GetIOUTran_BySearchRt pRt);

        Task<GetSpIOUTran_BySearchRp> GetSpIOUTran_BySearch(GetIOUTran_BySearchRt pRt);

        GetIOUContractNoRp GetIOUContractNo(GetIOUContractNoRt pRt);

        Task<GetIOUTran_ByGuidRp> GetIOUTran_ByGuidAsync(GetIOUTran_ByGuidRt pRt);

        Task<GetIOUTranSource_ByGuidRp> GetIOUTranSource_ByGuidAsync(GetIOUTran_ByGuidRt pRt);

        Task<GetCreditTranPresetByAgentCodeInRp> GetCreditTranPresetByAgentCodeIn(GetCreditTranPresetByAgentCodeInRt pRt);

        Task<GetCreditApplicationListRp> GetCreditApplicationListAsync(GetCreditApplicationListRt pRt);

        Task<GetCreditTranPresetByRowIDRp> GetCreditTranPresetByRowID(GetByRowIdRt pRt);

        Task<SetCreditTranPresetRp> SetCreditTranPreset(SetCreditTranPresetRt pRt);

        Task<SetCreditTranPresetAmtDateExtendRp> SetCreditTranPresetAmtDateExtend(SetCreditTranPresetAmtDateExtendRt pRt);
        GetTelebetTranDtlRp GetTelebetTranDtl(GetTelebetTranDtlRt pRt);
        SetTelebetTranDtlRp SetTelebetTranDtl(GetTelebetTranDtlResult pData, char pActionType);

        Task<SetIOUTranRoveRefNoRp> SetIOUTranRoveRefNo(SetIOUTranRoveRefNoRt pRt);

        Task<GetIOUTranForRoveRefNoRp> GetIOUTranForRoveRefNo(GetIOUTranForRoveRefNoRt pRt);
        GetTelebetAgentWalletTranByRowIDRp GetTelebetAgentWalletTranByRowID(GetTelebetAgentWalletTranByRowIDRt pRt);
        SetProcessTelebetAgentWalletTranRp SetProcessTelebetAgentWalletTran(SetProcessTelebetAgentWalletTranRt pRt);

        Task<CheckAgentIsCanCancelCreditRp> CheckAgentIsCanCancelCredit(CheckAgentIsCanCancelCreditRt pRt);

        Task<GetIVRActionVerifyRequestDtlByRidRp> GetIVRActionVerifyRequestDtlByRid(GetIVRActionVerifyRequestDtlByRidRt pRt);

        Task<SetIVRActionVerifyRequestDtlRp> SetIVRActionVerifyRequestDtl(SetIVRActionVerifyRequestDtlRt pRt);
        Task<GetBPlayTranDtl_MarkerRp> GetBPlayTranDtl_MarkerAsync(GetBPlayTranDtl_MarkerRt pRt);
        Task<GetBlackListInfoByMatchKeyV2Rp> GetBlackListInfoByMatchKeyV2(GetBlackListInfoByMatchKeyV2Rt pRt);


        #region "SUNERP"
        GetTelebetWalletTranByRowIDRp GetTelebetWalletTranByRowID(GetTelebetWalletTranByRowIDRt pRt);

        SetProcessTelebetWalletTranRp SetProcessTelebetWalletTran(SetProcessTelebetWalletTranRt pRt);

        Task<GetAgentOverdueMarkerSummaryByAgentCodeInRp> GetAgentOverdueMarkerSummaryByAgentCodeIn(GetAgentOverdueMarkerSummaryByAgentCodeInRt pRt);

        Task<GetInstantRebateApplication_ByAgentCodeInRp> GetInstantRebateApplication_ByAgentCodeInAsync(GetInstantRebateApplication_ByAgentCodeInRt pRt);
        #endregion "SUNERP"
    }
}
