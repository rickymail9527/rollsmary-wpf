using RollsMary.Data.RequestModels.Agent;
using RollsMary.Wcf.Behaviors;
using RollsMary.Wcf.ResponseModels.Agent;
using SwaggerWcf.Attributes;
using System.ServiceModel;
using System.ServiceModel.Web;

namespace RollsMary.Wcf.Interfaces {

    [ServiceContract]
    public interface IAgentService {

        //Agent
        [SwaggerWcfPath("Get AgentSummary (戶口) Permit", "Get Agent Permit Data (版面: 查數易)")]
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentSummary_Permit")]
        GetAgentSummary_PermitRp GetAgentSummary_Permit(
                [SwaggerWcfParameter(Description = "AgentCodeIn must be input")]
                GetAgentSummary_PermitRt pRt);

        [SwaggerWcfPath("Check Agent (戶口) Exist", "Check Agent Exist (版面: 查數易, 戶口管理)")]
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentSummary_Exist")]
        GetAgentSummary_ExistRp GetAgentSummary_Exist(GetAgentSummaryRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentSummary")]
        GetAgentSummaryRp GetAgentSummary(GetAgentSummaryRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentSummary_RollingLv")]
        GetAgentSummary_RollingLvRp GetAgentSummary_RollingLv(GetAgentSummary_RollingLvRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentFollowGroupDetail")]
        GetAgentFollowGroupDetailRp GetAgentFollowGroupDetail(RollsMary.Data.RequestModels.GetByAgentCodeIn pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentByAgentCode")]
        GetAgentByAgentCodeRp GetAgentByAgentCode(GetAgentByAgentCodeRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentAuthByCodeIn")]
        GetAgentAuthByCodeInRp GetAgentAuthByCodeIn(GetAgentAuthByCodeInRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentRemarkHistoryList")]
        GetAgentRemarkHistoryRp GetAgentRemarkHistoryList(GetAgentRemarkHistoryRt rt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentRemarkHisForAgentSummay_MDD")]
        GetAgentRemarkHisForAgentSummay_MDDRp GetAgentRemarkHisForAgentSummay_MDD(GetAgentRemarkHisForAgentSummay_MDDRt rt);


        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCustWinLossTranList")]

        GetCustWinLossTranListRp GetCustWinLossTranList(GetCustWinLossTranListRt pRt);



        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetPokerCustWinLossTranList")]

        GetPokerCustWinLossTranListRp GetPokerCustWinLossTranList(GetPokerCustWinLossTranListRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCustWinLossTranList_MDD")]
        GetCustWinLossTranList_MDDRp GetCustWinLossTranList_MDD(GetCustWinLossTranList_MDDRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentCardInfoList")]
        GetAgentCardInfoListRp GetAgentCardInfoList(GetAgentCardInfoListRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentCardInfo_MDDList")]
        GetAgentCardInfo_MDDListRp GetAgentCardInfo_MDDList(GetAgentCardInfo_MDDRt pRt);



        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentSummary_AmountByCage")]
        GetAgentSummary_AmountByCageRp GetAgentSummary_AmountByCage(GetAgentSummary_AmountByCageRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentSummary_ALLIOUTrace")]
        GetAgentSummary_ALLIOUTraceRp GetAgentSummary_ALLIOUTrace(GetAgentSummary_ALLIOUTraceRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentSummary_AllIOUTrace_MDD")]
        GetAgentSummary_AllIOUTrace_MDDRp GetAgentSummary_AllIOUTrace_MDD(GetAgentSummary_AllIOUTrace_MDDRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentCreditTran_MDD")]
        GetAgentCreditTran_MDDRp GetAgentCreditTran_MDDList(GetAgentCreditTran_MDDRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentSummary_RollingAmt")]
        GetAgentSummary_RollingAmtRp GetAgentSummary_RollingAmt(GetAgentSummary_RollingAmtRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentSummary_RollingAmtDtl")]
        GetAgentSummary_RollingAmtDtlRp GetAgentSummary_RollingAmtDtl(GetAgentSummary_RollingAmtDtlRt pRt);

        #region "Customer"

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCustomerLst")]
        GetCustomerLstRp GetCustomerLst(GetCustomerLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCustomerFilter")]
        GetCustomerFilterRp GetCustomerFilter(GetCustomerLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCustomer_ByRowId")]
        GetCustomer_ByRowIDRp GetCustomer_ByRowId(RollsMary.Data.RequestModels.GetByRowIdRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetActionUpdateTelRequestAgent")]
        SetActionUpdateTelRequestAgentRp SetActionUpdateTelRequestAgent(SetActionUpdateTelRequestAgentRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetCustomer")]
        ResponseModels.SetBaseRp SetCustomer(SetCustomerRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCustomerAgentCodeIn")]
        GetCustomerAgentCodeInRp GetCustomerAgentCodeIn(GetCustomerAgentCodeInRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/ GetCustomerAgentCodeIn_MDD")]
        GetCustomerAgentCodeIn_MDDRp GetCustomerAgentCodeIn_MDD(GetCustomerAgentCodeIn_MDDRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetCustomerMerger")]
        SetCustomerMergerRp SetCustomerMerger(SetCustomerMergerRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetChkDuplicateCustomer")]
        GetChkDuplicateCustomerRp GetChkDuplicateCustomer(GetChkDuplicateCustomerRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCheckAllCustomer")]
        GetCheckAllCustomerRp GetCheckAllCustomer(GetCheckAllCustomerRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCustomerUCRt")]
        GetCustomerUC_AgentRp GetCustomerUC(GetCustomerUC_AgentRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentRoveCntByAgentCodeIn")]
        GetAgentRoveCntByAgentCodeInRp GetAgentRoveCntByAgentCodeIn(GetAgentRoveCntByAgentCodeInRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCustomerMemberClub")]
        GetCustomerMemberClubRp GetCustomerMemberClub(GetCustomerMemberClubRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetCustomerMemberClub")]
        string SetCustomerMemberClub(SetCustomerMemberClubRt pRt);

        #endregion "Customer"

        #region AgentRemark

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentRemarkHisLst")]
        GetAgentRemarkHisLstRp GetAgentRemarkHisLst(GetAgentRemarkHisLstRt rt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentRemark_ByRowId")]
        GetAgentRemark_ByRowIDRp GetAgentRemark_ByRowId(RollsMary.Data.RequestModels.GetByRowIdRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetAgentRemark")]
        ResponseModels.SetBaseRp SetAgentRemark(SetAgentRemarkRt pRt);

        #endregion AgentRemark

        #region AgentLst

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentLst_ByRowId")]
        GetAgentLst_ByRowIDRp GetAgentLst_ByRowId(RollsMary.Data.RequestModels.GetByRowIdRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetAgent")]
        SetAgentRp SetAgent(SetAgentRt pRt);

        #endregion AgentLst

        #region AgentRove

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentRoveList")]
        GetAgentRoveListRp GetAgentRoveList(GetAgentRoveListRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentRove_ByRowId")]
        GetAgentRove_ByRowIDRp GetAgentRove_ByRowId(RollsMary.Data.RequestModels.GetByRowIdRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetAgentRove")]
        ResponseModels.SetBaseRp SetAgentRove(SetAgentRoveRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentRoveSameCode")]
        GetAgentRoveSameCodeRp GetAgentRoveSameCode(GetAgentRoveSameCodeRt pRt);

        #endregion AgentRove

        #region RoveTran

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetRoveTranList")]
        GetRoveTranListRp GetRoveTranList(GetRoveTranListRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetRoveTran_ByRowId")]
        GetRoveTran_ByRowIDRp GetRoveTran_ByRowId(RollsMary.Data.RequestModels.GetByRowIdRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetRoveTran")]
        ResponseModels.SetBaseRp SetRoveTran(SetRoveTranRt pRt);

        #endregion RoveTran

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetNewAgentCodeList")]
        GetNewAgentCodeListRp GetNewAgentCodeList(GetNewAgentCodeListRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentList")]
        GetAgentListRp GetAgentList(GetAgentListRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentAnyTran")]
        GetAgentAnyTranRp GetAgentAnyTran(GetAgentAnyTranRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgent_ByKey")]
        GetAgent_ByKeyRp GetAgent_ByKey(GetAgentByKeyRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgent_ByFollow")]
        GetAgent_ByFollowRp GetAgent_ByFollow(GetAgent_ByFollowRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentLang")]
        GetAgentLangRp GetAgentLang(RollsMary.Data.RequestModels.OnlyBaseRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentExists")]
        GetAgentExistsRp GetAgentExists(GetAgentExistsRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentSameCode")]
        GetAgentSameCodeRp GetAgentSameCode(GetAgentSameCodeRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetEliteCustInfo")]
        GetEliteCustInfoRp GetEliteCustInfo(GetEliteCustInfoRt pRt);


        //[OperationInspectorBehavior][OperationContract]
        //[WebInvoke(Method = "POST", UriTemplate = "/CreateAgent")]
        //CreateAgentRp CreateAgent(CreateAgentRt rt);

        //[OperationInspectorBehavior][OperationContract]
        //[WebInvoke(Method = "POST", UriTemplate = "/UpdateAgent")]
        //OnlyMsgRp UpdateAgent(CreateAgentRt rt);

        //[OperationInspectorBehavior][OperationContract]
        //[WebInvoke(Method = "POST", UriTemplate = "/DeleteAgent")]
        //OnlyMsgRp DeleteAgent(CreateAgentRt rt);

        //[OperationInspectorBehavior][OperationContract]
        //[WebInvoke(Method = "POST", UriTemplate = "/GetAgentLst")]
        //GetAgentLstRp GetAgentLst(AgentRt rt);

        //[OperationInspectorBehavior][OperationContract]
        //[WebInvoke(Method = "POST", UriTemplate = "/GetLevelSet")]
        //GetLevelSetRp GetLevelSet(OnlyBaseRt rt);

        //[OperationInspectorBehavior][OperationContract]
        //[WebInvoke(Method = "POST", UriTemplate = "/GetAgentLangLst")]
        //GetAgentLangLstRp GetAgentLangLst(OnlyBaseRt rt);

        //[OperationInspectorBehavior][OperationContract]
        //[WebInvoke(Method = "POST", UriTemplate = "/GetAgentExists")]
        //GetAgentExistsRp GetAgentExists(GetAgentExistsRt rt);

        //[OperationInspectorBehavior][OperationContract]
        //[WebInvoke(Method = "POST", UriTemplate = "/GetMAgentSameCode")]
        //GetMAgentSameCodeRp GetMAgentSameCode(GetMAgentSameCodeRt rt);

        //[OperationInspectorBehavior][OperationContract]
        //[WebInvoke(Method = "POST", UriTemplate = "/GetAgentAnyTran")]
        //GetAgentAnyTranRp GetAgentAnyTran(GetAgentAnyTranRt rt);

        //[OperationInspectorBehavior][OperationContract]
        //[WebInvoke(Method = "POST", UriTemplate = "/GetAgentRemarkHis")]
        //GetAgentRemarkHisRp GetAgentRemarkHis(GetAgentRemarkHisRt rt);

        //[OperationInspectorBehavior][OperationContract]
        //[WebInvoke(Method = "POST", UriTemplate = "/GetMAgent")]
        //GetMAgentRp GetMAgent(GetMAgentRt rt);

        //[OperationInspectorBehavior][OperationContract]
        //[WebInvoke(Method = "POST", UriTemplate = "/CreateUpdAgentRemarkHis")]
        //OnlyMsgRp CreateUpdAgentRemarkHis(CreateUpdAgentRemarkHisRt rt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GenAccessToken")]
        RollsMary.Wcf.ResponseModels.GenAccessTokenRp GenAccessToken(RollsMary.Data.RequestModels.GenAccessTokenRt rt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/ActiveRpt")]
        RollsMary.Wcf.ResponseModels.Report.GetActiveRptRp ActiveRpt(RollsMary.Data.RequestModels.GetExcelExportRt rt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/ExcelExport")]
        RollsMary.Wcf.ResponseModels.Report.GetExcelExportRp ExcelExport(RollsMary.Data.RequestModels.GetExcelExportRt rt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentSummary_UpLvInfo")]
        GetAgentSummary_UpLvInfoRp GetAgentSummary_UpLvInfo(GetAgentSummary_UpLvInfoRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentSummaryCredit_UpLvl")]
        GetAgentSummaryCredit_UpLvlRp GetAgentSummaryCredit_UpLvl(GetAgentSummary_CreditRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentSummaryCredit_UpLvl_Dtl")]
        GetAgentSummaryCredit_UpLvl_DtlRp GetAgentSummaryCredit_UpLvl_Dtl(GetAgentSummary_CreditRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentSummaryCredit_UpLvl_AgentLevel")]
        GetAgentSummaryCredit_UpLvl_AgentLevelRp GetAgentSummaryCredit_UpLvl_AgentLevel(GetAgentSummary_CreditRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetMonthlyInterest")]
        GetMonthlyInterestRp GetMonthlyInterest(GetMonthlyInterestRt pRt);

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
        [WebInvoke(Method = "POST", UriTemplate = "/GetCapitalTranDtl")]
        GetCapitalTranDtlRp GetCapitalTranDtl(GetCapitalTranDtlRt pRt);

        #region "AgentSummary_CompAll 集團概況"

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentSummary_AmountByCurrCode")]
        GetAgentSummary_AmountByCurrCodeRp GetAgentSummary_AmountByCurrCode(GetAgentSummary_AmountByCurrCodeRt pRt);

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

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentSummary_ChipTran_Dtl")]
        GetAgentSummary_ChipTran_DtlRp GetAgentSummary_ChipTran_Dtl(GetAgentSummary_ChipTran_DtlRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetIOUPenalty_Grp_Agent")]
        GetIOUPenalty_Grp_AgentRp GetIOUPenalty_Grp_Agent(GetIOUPenalty_Grp_AgentRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetIOUPenalty_Grp_AgentType")]
        GetIOUPenalty_Grp_AgentTypeRp GetIOUPenalty_Grp_AgentType(GetIOUPenalty_Grp_AgentTypeRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetIOUPenalty_ByMType")]
        GetIOUPenalty_ByMTypeRp GetIOUPenalty_ByMType(GetIOUPenalty_ByMTypeRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetExpTranByAgentCage")]
        GetExpTranByAgentCageRp GetExpTranByAgentCage(GetExpTranByAgentCageRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCapitalTran_Store")]
        GetCapitalTran_StoreRp GetCapitalTran_Store(GetCapitalTran_StoreRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentSummary_CapitalTran_Dtl")]
        GetAgentSummary_CapitalTran_DtlRp GetAgentSummary_CapitalTran_Dtl(GetAgentSummary_CapitalTran_DtlRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentSummary_IOUStatusDtl2")]
        GetAgentSummary_IOUStatusDtl2Rp GetAgentSummary_IOUStatusDtl2(GetAgentSummary_IOUStatusDtl2Rt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetRollChkSum_ByCurrCode")]
        GetRollChkSum_ByCurrCodeRp GetRollChkSum_ByCurrCode(GetRollChkSum_ByCurrCodeRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetRollChkSum_ByCurrCode_Instant")]
        GetRollChkSum_ByCurrCode_InstantRp GetRollChkSum_ByCurrCode_Instant(GetRollChkSum_ByCurrCode_InstantRt pRt);

        #endregion "AgentSummary_CompAll 集團概況"

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetBFExpense")]
        GetBFExpenseRp GetBFExpense(GetBFExpenseRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetBFExpenseWithCurrCode")]
        GetBFExpenseWithCurrCodeRp GetBFExpenseWithCurrCode(GetBFExpenseWithCurrCodeRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetExpenseDtl_BF")]
        GetExpenseDtl_BFRp GetExpenseDtl_BF(GetExpenseDtl_BFRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetExpenseDtl_EXP")]
        GetExpenseDtl_EXPRp GetExpenseDtl_EXP(GetExpenseDtl_EXPRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetExpenseDtl_CurrMTH")]
        GetExpenseDtl_CurrMTHRp GetExpenseDtl_CurrMTH(GetExpenseDtl_CurrMTHRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetUsrSMSGroupSet")]
        GetUsrSMSGroupSetRp GetUsrSMSGroupSet(GetUsrSMSRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetUsrSMSTel_ByAgentCodeIn")]
        GetUsrSMSTel_ByAgentCodeInRp GetUsrSMSTel_ByAgentCodeIn(GetUsrSMSRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetUsrSMSTel_ByUser")]
        GetUsrSMSTel_ByUserRp GetUsrSMSTel_ByUser(GetUsrSMSRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetDocumentByRefRid")]
        GetDocumentByRefRidRp GetDocumentByRefRid(GetDocumentByRefRidRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetDocument_Agent")]
        SetDocument_AgentRp SetDocument_Agent(SetDocument_AgentRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetDocumentWithAgentContract_Agent")]
        SetDocument_AgentRp SetDocumentWithAgentContract_Agent(SetDocumentWithAgentContractRt pRt);

        //#region "SMS"
        //[OperationInspectorBehavior][OperationContract]
        //[WebInvoke(Method = "POST", UriTemplate = "/SetSMSAgentWelcome")]
        //SetSMSAgentWelcomeRp SetSMSAgentWelcome(SetSMSAgentWelcomeRt pRt);
        //#endregion "SMS"

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "../GetRollingByYearMth")]
        GetRollingByYearMthRp GetRollingByYearMth(GetRollingByYearMthRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "../GetAgentCredit_AgentCodeIn")]
        GetAgentCredit_AgentCodeInRp GetAgentCredit_AgentCodeIn(Data.RequestModels.GetAgentByCodeInRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "../GetJunketLst")]
        GetJunketLstRp GetJunketLst();

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "../GetAgentJunket")]
        GetAgentJunketRp GetAgentJunket(Data.RequestModels.GetByAgentCodeIn pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "../GetAgentJunketSales")]
        GetAgentJunketSalesRp GetAgentJunketSales(Data.RequestModels.GetByAgentCodeIn pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "../GetAgentJunket_ByRowID")]
        GetAgentJunket_ByRowIDRp GetAgentJunket_ByRowID(Data.RequestModels.GetByRowIdRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "../GetAgentJunketSales_ByRowID")]
        GetAgentJunketSales_ByRowIDRp GetAgentJunketSales_ByRowID(Data.RequestModels.GetByRowIdRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "../SetAgentJunket")]
        ResponseModels.SetBaseRp SetAgentJunket(SetAgentJunketRt pRt);


        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "../SetAgentJunketSales")]
        ResponseModels.SetBaseRp SetAgentJunketSales(SetAgentJunketSalesRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "../GetAgentSummary_CustomerByAgentCode")]
        GetAgentSummary_CustomerByAgentCodeRp GetAgentSummary_CustomerByAgentCode(GetAgentSummary_CustomerByAgentCodeRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "../GetAgentSummary_PaymentSolution")]
        GetAgentSummary_PaymentSolutionRp GetAgentSummary_PaymentSolution(GetAgentSummary_PaymentSolutionRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "../GetAgentSummary_PaymentSolutionDtl")]
        GetAgentSummary_PaymentSolutionDtlRp GetAgentSummary_PaymentSolutionDtl(GetAgentSummary_PaymentSolutionDtlRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "../GetAgentSummary_TripPoint")]
        GetAgentSummary_TripPointRp GetAgentSummary_TripPoint(GetAgentSummary_TripPointRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "../GetAgentCompanyStoreCard")]
        GetAgentCompanyStoreCardRp GetAgentCompanyStoreCard(GetAgentCompanyStoreCardRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "../GetAgentExpCredit")]
        GetAgentExpCreditRp GetAgentExpCredit(GetAgentExpCreditRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentPointExpCredit")]
        GetAgentPointExpCreditRp GetAgentPointExpCredit(GetAgentPointExpCreditRt rt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "../GetDLAgentExpCredit")]
        GetDLAgentExpCreditRp GetDLAgentExpCredit(GetDLAgentExpCreditRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "../GetAgentExtByAgentCodeIn")]
        GetAgentExtByAgentCodeInRp GetAgentExtByAgentCodeIn(GetAgentExtByAgentCodeInRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetAgentExpCredit")]
        string SetAgentExpCredit(SetAgentExpCreditRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetAgentExt")]
        string SetAgentExt(SetAgentExtRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetBTM_Api_EmptyCard")]
        GetBTM_Api_EmptyCardRp GetBTM_Api_EmptyCard(GetBTM_Api_EmptyCardRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetBTM_Api_CreateCard")]
        string GetBTM_Api_CreateCard(GetBTM_Api_CreateCardRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetNegativeStoreSendEmail")]
        string SetNegativeStoreSendEmail(SetNegativeStoreSendEmailRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentSummary_RollingAmtByComp")]
        GetAgentSummary_RollingAmtByCompRp GetAgentSummary_RollingAmtByComp(GetAgentSummary_RollingAmtByCompRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentSummary_RollingAmtByComp_Instant")]
        GetAgentSummary_RollingAmtByComp_InstantRp GetAgentSummary_RollingAmtByComp_Instant(GetAgentSummary_RollingAmtByComp_InstantRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetChipTranByComp")]
        GetChipTranByCompRp GetChipTranByComp(GetChipTranByCompRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentSummary_MthInterestByComp")]
        GetAgentSummary_MthInterestByCompRp GetAgentSummary_MthInterestByComp(GetAgentSummary_MthInterestByCompRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCapitalTranDtl_ByComp")]
        GetCapitalTranDtl_ByCompRp GetCapitalTranDtl_ByComp(GetCapitalTranDtl_ByCompRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentCommDrinkDtl_Agent")]
        GetAgentCommDrinkDtl_AgentRp GetAgentCommDrinkDtl_Agent(GetAgentCommDrinkDtl_AgentRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCreditControlLabelDisplay_ByAgentCodeIn")]
        GetCreditControlLabelDisplay_ByAgentCodeInRp GetCreditControlLabelDisplay_ByAgentCodeIn(GetCreditControlLabelDisplay_ByAgentCodeInRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentTypeRatio")]
        GetAgentTypeRatioRp GetAgentTypeRatio(GetAgentTypeRatioRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentTypeRatioV2")]
        GetAgentTypeRatioV2Rp GetAgentTypeRatioV2(GetAgentTypeRatioV2Rt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentSummary_CreditRollRatio")]
        GetAgentSummary_CreditRollRatioRp GetAgentSummary_CreditRollRatio(GetAgentSummary_CreditRollRatioRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetLargeSizeImages")]
        GetLargeSizeImagesRp GetLargeSizeImages();

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentSummaryCredit_UpLvl_Dtl_ByCurrCode")]
        GetAgentSummaryCredit_UpLvl_Dtl_ByCurrCodeRp GetAgentSummaryCredit_UpLvl_Dtl_ByCurrCode(GetAgentSummaryCredit_UpLvl_Dtl_ByCurrCodeRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentSummary_MDBoss")]
        GetAgentSummary_MDBossRp GetAgentSummary_MDBoss(GetAgentSummary_MDBossRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetQuestByAgentCodeIn")]
        GetQuestByAgentCodeInRp GetQuestByAgentCodeIn(GetQuestByAgentCodeInRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetRoveList")]
        GetRoveListRp GetRoveList(GetRoveListRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetRoveDtlList")]
        GetRoveDtlListRp GetRoveDtlList(GetRoveDtlListRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetRoveIdentity_ByTranNo")]
        GetRoveIdentity_ByTranNoRp GetRoveIdentity_ByTranNo(GetRoveIdentity_ByTranNoRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetRoveIdentity_ByRefRID")]
        GetRoveIdentity_ByRefRIDRp GetRoveIdentity_ByRefRID(GetRoveIdentity_ByRefRIDRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetRove")]
        SetRoveRp SetRove(SetRoveRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentFollow")]
        GetAgentFollowRp GetAgentFollow(GetAgentFollowRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentFollowDtl")]
        GetAgentFollowDtlRp GetAgentFollowDtl(GetAgentFollowDtlRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentFollowDtl_ByAgentCodeIn")]
        GetAgentFollowDtl_ByAgentCodeInRp GetAgentFollowDtl_ByAgentCodeIn(GetAgentFollowDtl_ByAgentCodeInRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetStaffFollowLst")]
        GetStaffFollowLstRp GetStaffFollowLst(GetStaffFollowLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetStaffFollowDtl")]
        GetStaffFollowDtlRp GetStaffFollowDtl(GetStaffFollowDtlRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetTeamList_Agent")]
        GetTeamList_AgentRp GetTeamList_Agent(GetTeamList_AgentRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetTeamMemberListByAgent")]
        GetTeamMemberListByAgentRp GetTeamMemberListByAgent(GetTeamMemberListByAgentRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetTeamMemberList_Agent")]
        GetTeamMemberList_AgentRp GetTeamMemberList_Agent(GetTeamMemberList_AgentRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetAgentFollowInfo")]
        SetAgentFollowInfoRp SetAgentFollowInfo(SetAgentFollowInfoRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetStaffAgentFollow")]
        SetStaffFollowInfoRp SetStaffAgentFollow(SetStaffFollowInfoRt pRt);

        #region CustBlackList

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCustBlackListList")]
        GetCustBlackListListRp GetCustBlackListList(GetCustBlackListListRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCustBlackList_ByRowId")]
        GetCustBlackList_ByRowIDRp GetCustBlackList_ByRowId(RollsMary.Data.RequestModels.GetByRowIdRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetCustBlackList")]
        ResponseModels.SetBaseRp SetCustBlackList(SetCustBlackListRt pRt);

        #endregion CustBlackList

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/MergeRoveTran")]
        MergeRoveTranRp MergeRoveTran(MergeRoveTranRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetRoveCountryMapping")]
        GetRoveCountryMappingRp GetRoveCountryMapping();

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCreditControlAgent")]
        GetCreditControlAgentRp GetCreditControlAgent(GetCreditControlAgentRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentContact")]
        GetAgentContactRp GetAgentContact(GetAgentContactRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetAgentContact")]
        string SetAgentContact(SetAgentContactRt pRt);


        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentRemarkHis_ByUsrRID")]
        GetAgentRemarkHis_ByUsrRIDRp GetAgentRemarkHis_ByUsrRID(GetAgentRemarkHis_ByUsrRIDRt rt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCustomerChipTranInfo")]
        GetCustomerChipTranInfoRp GetCustomerChipTranInfo(GetCustomerChipTranInfoRt rt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCustomerBalChipTranDtl")]
        GetCustomerBalChipTranDtlRp GetCustomerBalChipTranDtl(GetCustomerBalChipTranDtlRt rt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCustomerWalletInfo")]
        GetCustomerWalletInfoRp GetCustomerWalletInfo(GetCustomerWalletInfoRt rt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentContactMethodLstByAgent")]
        GetAgentContactMethodLstByAgentRp GetAgentContactMethodLstByAgent(GetAgentContactMethodLstByAgentRt rt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentContactMethod")]
        GetAgentContactMethodRp GetAgentContactMethod(GetAgentContactMethodRt rt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetAgentContactMethod")]
        SetAgentContactMethodRp SetAgentContactMethod(SetAgentContactMethodRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetGroupMarkerSet")]
        GetGroupMarkerSetRp GetGroupMarkerSet(GetGroupMarkerSetRt rt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetGroupMarkerSet")]
        SetGroupMarkerSetRp SetGroupMarkerSet(SetGroupMarkerSetRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentSummary_ExpTran")]
        GetAgentSummary_ExpTranRp GetAgentSummary_ExpTran(GetAgentSummary_ExpTranRt rt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentComment")]
        GetAgentCommentRp GetAgentComment(GetAgentCommentRt rt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SUNCRM_GetAgentPerformance_Rolling")]
        SUNCRM_GetAgentPerformance_RollingRp SUNCRM_GetAgentPerformance_Rolling(GetAgentCRMDashboardByKeyRt rt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SUNCRM_GetAgentPerformance")]
        SUNCRM_GetAgentPerformanceRp SUNCRM_GetAgentPerformance(GetAgentCRMDashboardByKeyRt rt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SUNCRM_GetAgentLastActivity")]
        SUNCRM_GetAgentLastActivityRp SUNCRM_GetAgentLastActivity(GetAgentCRMDashboardByKeyRt rt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCRMAgentCheckIn")]
        GetCRMAgentCheckInRp GetCRMAgentCheckIn(GetCRMAgentCheckInRt rt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SUNCRM_GetAgentPerformance")]
        GetAgentWinLossByYearsRp GetAgentWinLossByYears(GetAgentWinLossByYearsRt rt);
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentIdentityLst")]
        GetAgentIdentityLstRp GetAgentIdentityLst(GetAgentIdentityLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetAgentIdentity")]
        string SetAgentIdentity(SetAgentIdentityRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentPerference")]
        GetAgentPerferenceRp GetAgentPerference(GetAgentPerferenceRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentMeetUp")]
        GetAgentMeetUpRp GetAgentMeetUp(GetAgentMeetUpRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentContractLst")]
        GetAgentContractLstRp GetAgentContractLst(GetAgentContractLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentAccountTypeTranList")]
        GetAgentAccountTypeTranListRp GetAgentAccountTypeTranList(GetAgentAccountTypeTranListRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetExpenseTotalAmount")]
        GetExpenseTotalAmountRp GetExpenseTotalAmount(Data.RequestModels.GetByAgentCodeIn pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetMDAgentList_MDD")]
        GetMDAgentList_MDDRp GetMDAgentList_MDD(GetMDAgentSearchRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetMDAgentNewAssignList_MDD")]
        GetMDAgentNewAssignList_MDDRp GetMDAgentNewAssignList_MDD(GetMDAgentSearchRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetMDAgentTransferList_MDD")]
        GetMDAgentTransferList_MDDRp GetMDAgentTransferList_MDD(GetMDAgentSearchRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentSummary_CheckInDetail")]
        GetAgentSummary_CheckInDetailRp GetAgentSummary_CheckInDetail(Data.RequestModels.GetByAgentCodeIn pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentPreferenceByAgent")]
        GetAgentPreferenceByAgentRp GetAgentPreferenceByAgent(Data.RequestModels.GetByAgentCodeIn pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentContactSituationByAgent")]
        GetAgentContactSituationByAgentRp GetAgentContactSituationByAgent(Data.RequestModels.GetByAgentCodeIn pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentContactLst")]
        GetAgentContactLstRp GetAgentContactLst(GetAgentContactLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentContactByAgent")]
        GetAgentContactByAgentRp GetAgentContactByAgent(GetAgentContactByAgentRt pRt);


        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentCommentSituationByAgent")]
        GetAgentCommentSituationByAgentRp GetAgentCommentSituationByAgent(Data.RequestModels.GetByAgentCodeIn pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetComplaintLst")]
        GetComplaintLstRp GetComplaintLst(GetComplaintLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetComplaintByAgent")]
        GetComplaintByAgentRp GetComplaintByAgent(GetComplaintByAgentRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAdviceLst")]
        GetAdviceLstRp GetAdviceLst(GetAdviceLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAdviceByAgent")]
        GetAdviceByAgentRp GetAdviceByAgent(GetAdviceByAgentRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetDocumentByRefRid_MDD")]
        GetDocumentByRefRid_MDDRp GetDocumentByRefRid_MDD(GetDocumentByRefRid_MDDRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetMDWinLossMthDtl_MDD")]
        GetMDWinLossMthDtl_MDDRp GetMDWinLossMthDtl_MDD(GetMDWinLossMthDtl_MDDRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentCreditLabel")]
        GetAgentCreditLabelRp GetAgentCreditLabel(RollsMary.Data.RequestModels.GetByAgentCodeIn pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentContactByAgentCodeIn")]
        GetAgentContactByAgentCodeInRp GetAgentContactByAgentCodeIn(Data.RequestModels.GetByAgentCodeIn pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCRMAgentSMSPreference")]
        GetCRMAgentSMSPreferenceRp GetCRMAgentSMSPreference(GetCRMAgentSMSPreferenceRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetCRMAgentSMSPreference")]
        SetCRMAgentSMSPreferenceRp SetCRMAgentSMSPreference(SetCRMAgentSMSPreferenceRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetSMSAgentFollow")]
        GetSMSAgentFollowRp GetSMSAgentFollow(GetSMSAgentFollowRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCustWinLossTranLog")]
        GetCustWinLossTranLogRp GetCustWinLossTranLog(GetCustWinLossTranLogRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCustWinLossTranEditLog")]
        GetCustWinLossTranEditLogRp GetCustWinLossTranEditLog(GetCustWinLossTranEditLogRt pRt);


        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetDocumentById")]
        GetDocumentByIdRp GetDocumentById(long pRowID);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetImagesWithoutThumb")]
        GetImagesWithoutThumbRp GetImagesWithoutThumb();

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentSummary_ExpTran_ByExpCategory")]
        GetAgentSummary_ExpTran_ByExpCategoryRp GetAgentSummary_ExpTran_ByExpCategory(GetAgentSummary_ExpTran_ByExpCategoryRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentAccountTypeTranV2Lst")]
        GetAgentAccountTypeTranV2LstRp GetAgentAccountTypeTranV2Lst(GetAgentAccountTypeTranV2LstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetIOUTran_ByGuid")]
        GetIOUTran_ByGuidRp GetIOUTran_ByGuid(GetIOUTran_ByGuidRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentSummaryCredit_UpLvl_V3")]
        GetAgentSummaryCredit_UpLvl_V3Rp GetAgentSummaryCredit_UpLvl_V3(GetAgentSummaryCredit_UpLvl_Dtl_V3Rt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetIOUContractNo")]
        GetIOUContractNoRp GetIOUContractNo(GetIOUContractNoRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetSMSIntroduceFollowStaffTemplateType")]
        GetSMSIntroduceFollowStaffTemplateTypeRp GetSMSIntroduceFollowStaffTemplateType(GetSMSIntroduceFollowStaffTemplateTypeRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentFollowDtl_SMS_WELCOME_LVL4TO9")]
        GetAgentFollowDtl_SMS_WELCOME_LVL4TO9Rp GetAgentFollowDtl_SMS_WELCOME_LVL4TO9(GetAgentFollowDtl_SMS_WELCOME_LVL4TO9Rt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/ProcessAgentTypeImport")]
        ProcessAgentTypeImportRp ProcessAgentTypeImport(ProcessAgentTypeImportRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentTypeImportList")]
        GetAgentTypeImportListRp GetAgentTypeImportList(GetAgentTypeImportListRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentTypeImportDtl")]
        GetAgentTypeImportDtlRp GetAgentTypeImportDtl(GetAgentTypeImportDtlRt pRt);

        [WebInvoke(Method = "POST", UriTemplate = "/GetCRMBookingSummaryForAgent")]
        GetCRMBookingSummaryForAgentRp GetCRMBookingSummaryForAgent(GetCRMBookingSummaryForAgentRt pRt);

        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentFollowHistory")]
        GetAgentFollowHistoryRp GetAgentFollowHistory(GetAgentFollowHistoryRt pRt);

        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentAuthAccessLst")]
        GetAgentAuthAccessLstRp GetAgentAuthAccessLst(GetAgentAuthAccessLstRt pRt);

        [WebInvoke(Method = "POST", UriTemplate = "/SetAgentAuthAccess")]
        ResponseModels.SetBaseRp SetAgentAuthAccess(SetAgentAuthAccessRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetFollowUserByUsrId")]
        GetFollowUserByUsrIdRp GetFollowUserByUsrId(GetFollowUserByUsrIdRt pRt);


        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GenAgentSpecialCreateSMS")]
        ResponseModels.SetBaseRp GenAgentSpecialCreateSMS(GenAgentSpecialCreateSMSRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetExpTranSummaryByAgentCage")]
        GetExpTranSummaryByAgentCageRp GetExpTranSummaryByAgentCage(GetExpTranSummaryByAgentCageRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetExpTran_Dtl")]
        GetExpTran_DtlRp GetExpTran_Dtl(GetExpTran_DtlRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetIOURejectLog")]
        SetIOURejectLogRp SetIOURejectLog(SetIOURejectLogRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetIOURejectLog")]
        GetIOURejectLogRp GetIOURejectLog(GetIOURejectLogRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetUsr_ByRowId")]
        GetUsr_ByRowIDForAgentRp GetUsr_ByRowId(RollsMary.Data.RequestModels.GetByRowIdRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetProcessAgentStatusChangeSMS")]
        ResponseModels.SetBaseRp SetProcessAgentStatusChangeSMS(SetProcessAgentStatusChangeSMSRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/CheckAgentIsCreateQualified")]
        ResponseModels.SetBaseRp CheckAgentIsCreateQualified(CheckAgentIsCreateQualifiedRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetApiGoogleTranslate")]
        SetApiGoogleTranslateRp SetApiGoogleTranslate(SetApiGoogleTranslateRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetRemittanceTranList")]
        GetRemittanceTranListRp GetRemittanceTranList(GetRemittanceTranListRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetRemittanceLabel")]
        GetRemittanceLabelRp GetRemittanceLabel(Data.RequestModels.GetByAgentCodeIn pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentAppsAuthAccess")]
        GetAgentAppsAuthAccessRp GetAgentAppsAuthAccess(GetAgentAppsAuthAccessRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetAgentAppsAuthAccess")]
        SetAgentAppsAuthAccessRp SetAgentAppsAuthAccess(SetAgentAppsAuthAccessRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SendTelbAgentWebPasswordSMS")]
        SendTelbAgentWebPasswordSMSRp SendTelbAgentWebPasswordSMS(SendTelbAgentWebPasswordSMSRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SendTelbAgentResetWebPasswordSMS")]
        SendTelbAgentResetWebPasswordSMSRp SendTelbAgentResetWebPasswordSMS(SendTelbAgentResetWebPasswordSMSRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetProcessAgentAccountType")]
        ResponseModels.SetBaseRp SetProcessAgentAccountType(SetProcessAgentAccountTypeRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetProcessManualAgentAccountTypeV4")]
        SetProcessManualAgentAccountTypeV4Rp SetProcessManualAgentAccountTypeV4(SetProcessManualAgentAccountTypeV4Rt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentAccTypeInfoByAgentCodeInV4")]
        GetAgentAccTypeInfoByAgentCodeInV4Rp GetAgentAccTypeInfoByAgentCodeInV4(GetAgentAccTypeInfoByAgentCodeInV4Rt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentUpLvlAccountTypeByAgentCodeIn")]
        GetAgentUpLvlAccountTypeByAgentCodeInRp GetAgentUpLvlAccountTypeByAgentCodeIn(Data.RequestModels.GetByAgentCodeIn pRt);
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentAccountTypeLabel")]
        GetAgentAccountTypeLabelRp GetAgentAccountTypeLabel(GetAgentAccountTypeLabelRt pRt);
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentTypeLabelElite")]
        GetAgentTypeLabelEliteRp GetAgentTypeLabelElite(GetAgentTypeLabelEliteRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentSummaryProfileNotifyByAgentCodeIn")]
        GetAgentSummaryProfileNotifyByAgentCodeInRp GetAgentSummaryProfileNotifyByAgentCodeIn(GetAgentSummaryProfileNotifyByAgentCodeInRt pRt);

        #region BlackList

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetBlackListList")]
        GetBlackListListRp GetBlackListList(GetBlackListListRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetBlackList_ByRowID")]
        GetBlackList_ByRowIDRp GetBlackList_ByRowID(RollsMary.Data.RequestModels.GetByRowIdRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetBlackList")]
        ResponseModels.SetBaseRp SetBlackList(SetBlackListRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetBlackListImportDtl")]
        GetBlackListImportDtlRp GetBlackListImportDtl(GetBlackListImportDtlRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetBlackListImportLst")]
        GetBlackListImportLstRp GetBlackListImportLst(GetBlackListImportLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetBlackListImport")]
        SetBlackListImportRp SetBlackListImport(SetBlackListImportRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetBlackListByIDNoInEmployeeBlackList")]
        GetBlackListByIDNoInEmployeeBlackListRp GetBlackListByIDNoInEmployeeBlackList(GetBlackListByIDNoInEmployeeBlackListRt pRt);

        #endregion BlackList

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/ImmediatelyAgentAccountTypeUpDownV4")]
        ResponseModels.SetBaseRp ImmediatelyAgentAccountTypeUpDownV4(ImmediatelyAgentAccountTypeUpDownV4Rt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/CheckAgentIsCategoryInActiveWhiteList")]
        CheckAgentIsCategoryInActiveWhiteListRp CheckAgentIsCategoryInActiveWhiteList(CheckAgentIsCategoryInActiveWhiteListRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetBlackListInfoByMatchKeyV2")]
        GetBlackListInfoByMatchKeyV2Rp GetBlackListInfoByMatchKeyV2(GetBlackListInfoByMatchKeyV2Rt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetDocumentByCategoryType")]
        GetDocumentByCategoryTypeRp GetDocumentByCategoryType(GetDocumentByCategoryTypeRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/CheckAgentAccAppFormVisibility")]
        CheckAgentAccAppFormVisibilityRp CheckAgentAccAppFormVisibility(CheckAgentAccAppFormVisibilityRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentAccTypeLog")]
        GetAgentAccTypeLogRp GetAgentAccTypeLog(GetAgentAccTypeLogRt pRt);


        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetLookUpItemListByTypes")]
        GetLookUpItemListByTypesRp GetLookUpItemListByTypes(GetLookUpItemListByTypesRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetProcessImportManualAgentAccountTypeV4")]
        SetProcessImportManualAgentAccountTypeV4Rp SetProcessImportManualAgentAccountTypeV4(SetProcessImportManualAgentAccountTypeV4Rt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetSunPosExpTranList")]
        GetSunPosExpTranListRp GetSunPosExpTranList(GetSunPosExpTranListRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetSunPosExpTranSummaryByAgentCage")]
        GetSunPosExpTranSummaryByAgentCageRp GetSunPosExpTranSummaryByAgentCage(GetSunPosExpTranSummaryByAgentCageRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetSunPosExpTranDtl")]
        GetSunPosExpTranDtlRp GetSunPosExpTranDtl(GetSunPosExpTranDtlRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetUnlockFinanceAppAgentTel")]
        SetUnlockFinanceAppAgentTelRp SetUnlockFinanceAppAgentTel(SetUnlockFinanceAppAgentTelRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetFinanceAppsAgentTelLock")]
        GetFinanceAppsAgentTelLockRp GetFinanceAppsAgentTelLock(GetFinanceAppsAgentTelLockRt pRt);

        [WebInvoke(Method = "POST", UriTemplate = "/SetTranLogDetail")]
        string SetTranLogDetail(SetTranLogDetailRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetTranLogDetail")]
        GetTranLogDetailRp GetTranLogDetail(GetTranLogDetailRt pRt);
        
        
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/CheckAccountInfoApplicationByAgentCodeIn")]
        CheckAccountInfoApplicationByAgentCodeInRp CheckAccountInfoApplicationByAgentCodeIn(CheckAccountInfoApplicationByAgentCodeInRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetProcessAccountInfoApplication")]
        ResponseModels.SetBaseRp SetProcessAccountInfoApplication(SetProcessAccountInfoApplicationRt pRt);
   
    }
}
