using System.Collections.Generic;
using System.Threading.Tasks;
using RollsMary.Agent.AgentService;

namespace RollsMary.Agent.Service {

    public interface IAgentRepository {

        //AgentSummary Credit
        Task<GetAgentSummary_UpLvInfoRp> GetAgentSummary_UpLvInfoAsync(GetAgentSummary_UpLvInfoRt pRt);
        Task<GetAgentSummaryCredit_UpLvlRp> GetAgentSummaryCredit_UpLvlAsync(GetAgentSummary_CreditRt pRt);
        Task<GetAgentSummaryCredit_UpLvl_DtlRp> GetAgentSummaryCredit_UpLvl_DtlAsync(GetAgentSummary_CreditRt pRt);
        Task<GetAgentSummaryCredit_UpLvl_AgentLevelRp> GetAgentSummaryCredit_UpLvl_AgentLevelAsync(GetAgentSummary_CreditRt pRt);

        GetMonthlyInterestRp GetMonthlyInterest(GetMonthlyInterestRt pRt);
        Task<GetMonthlyInterestRp> GetMonthlyInterestAsync(GetMonthlyInterestRt pRt);

        GetAgentCapitalRp GetAgentCapital(GetAgentCapitalRt pRt);
        GetAgentCredit_AgentSummaryRp GetAgentCredit_AgentSummary(GetAgentCapitalRt pRt);
        GetCapitalTranDtlRp GetCapitalTranDtl(GetCapitalTranDtlRt pRt);
        Task<GetAgentAccountTypeTranListRp> GetAgentAccountTypeTranList(GetAgentAccountTypeTranListRt pRt);
        Task<GetExpenseTotalAmountRp> GetExpenseTotalAmount(GetByAgentCodeIn pRt);

        GetAgentSummary_ExistRp GetAgentSummary_Exist(GetAgentSummaryRt pRt);
        GetAgentSummary_PermitRp GetAgentSummary_Permit(string pAgentCodeIn, long pUsrRid);
        Task<GetAgentSummaryRp> GetAgentSummary(GetAgentSummaryRt pRt);

        Task<GetAgentSummary_RollingLvRp> GetAgentSummary_RollingLv(GetAgentSummary_RollingLvRt pRt);
        Task<GetAgentFollowGroupDetailRp> GetAgentFollowGroupDetail(string pAgentCodeIn);
        Task<GetAgentByAgentCodeRp> GetAgentByAgentCode(GetAgentByAgentCodeRt pRt);
        Task<GetAgentAuthByCodeInRp> GetAgentAuthByCodeIn(GetAgentAuthByCodeInRt pRt);
        Task<GetAgentRemarkHistoryRp> GetAgentRemarkHistoryListAsync(GetAgentRemarkHistoryRt pRt);
        GetAgentRemarkHistoryRp GetAgentRemarkHistoryList(GetAgentRemarkHistoryRt pRt);

        Task<GetAgentRemarkHisForAgentSummay_MDDRp> GetAgentRemarkHisForAgentSummay_MDD(GetAgentRemarkHisForAgentSummay_MDDRt pRt);
        Task<GetCustWinLossTranListRp> GetCustWinLossTranList(GetCustWinLossTranListRt pRt);
        Task<GetPokerCustWinLossTranListRp> GetPokerCustWinLossTranList(GetPokerCustWinLossTranListRt pRt);
        Task<GetCustWinLossTranList_MDDRp> GetCustWinLossTranList_MDD(GetCustWinLossTranList_MDDRt pRt);

        Task<GetAgentCardInfoListRp> GetAgentCardInfoList(GetAgentCardInfoListRt pRt);

        Task<GetAgentCardInfo_MDDListRp> GetAgentCardInfo_MDDList(GetAgentCardInfo_MDDRt pRt);


        Task<GetAgentSummary_AmountByCageRp> GetAgentSummary_AmountByCage(GetAgentSummary_AmountByCageRt pRt);
        Task<GetAgentSummary_ALLIOUTraceRp> GetAgentSummary_ALLIOUTrace(GetAgentSummary_ALLIOUTraceRt pRt);
        Task<GetAgentSummary_AllIOUTrace_MDDRp> GetAgentSummary_AllIOUTrace_MDD(GetAgentSummary_AllIOUTrace_MDDRt pRt);
        Task<GetAgentCreditTran_MDDRp> GetAgentCreditTran_MDDList(GetAgentCreditTran_MDDRt pRt);
        Task<GetAgentSummary_RollingAmtRp> GetAgentSummary_RollingAmt(GetAgentSummary_RollingAmtRt pRt);
        Task<GetAgentSummary_RollingAmtDtlRp> GetAgentSummary_RollingAmtDtlAsync(GetAgentSummary_RollingAmtDtlRt pRt);
        GetAgentSummary_RollingAmtDtlRp GetAgentSummary_RollingAmtDtl(GetAgentSummary_RollingAmtDtlRt pRt);
        //Customer
        Task<GetCustomerLstRp> GetCustomerLst(GetCustomerLstRt pRt);
        Task<GetCustomerFilterRp> GetCustomerFilter(GetCustomerLstRt pRt);
        Task<GetCustomer_ByRowIDRp> GetCustomer_ByRowId(long RowID);

        Task<SetActionUpdateTelRequestAgentRp> SetActionUpdateTelRequestAgent(SetActionUpdateTelRequestAgentRt pRt);
        Task<SetBaseRp> SetCustomer(SetCustomerRt pRt);
        Task<GetCustomerAgentCodeInRp> GetCustomerAgentCodeIn(GetCustomerAgentCodeInRt pRt);
        Task<GetCustomerAgentCodeIn_MDDRp> GetCustomerAgentCodeIn_MDD(GetCustomerAgentCodeIn_MDDRt pRt);

        Task<SetCustomerMergerRp> SetCustomerMerger(SetCustomerMergerRt pRt);
        Task<GetChkDuplicateCustomerRp> GetChkDuplicateCustomer(GetChkDuplicateCustomerRt pRt);
        Task<GetCheckAllCustomerRp> GetCheckAllCustomer(GetCheckAllCustomerRt pRt);
        Task<GetCustomerUC_AgentRp> GetCustomerUC(GetCustomerUC_AgentRt pRt);
        Task<GetAgentRoveCntByAgentCodeInRp> GetAgentRoveCntByAgentCodeIn(GetAgentRoveCntByAgentCodeInRt pRt);

        //AgentRemark
        Task<GetAgentRemarkHisLstRp> GetAgentRemarkHisLst(GetAgentRemarkHisLstRt pRt);
        Task<GetAgentRemark_ByRowIDRp> GetAgentRemark_ByRowId(long RowID);
        Task<SetBaseRp> SetAgentRemark(List<GetAgentRemarkHis_ByRowIDResult> pCustomerData, char pActionType);

        //AgentLst

        Task<GetAgentLst_ByRowIDRp> GetAgentLst_ByRowId(long RowID);
        Task<GetAgent_ByKeyRp> GetAgent_ByKey(long? RowID, string agentCode = null);


        Task<GetAgent_ByFollowRp> GetAgent_ByFollowAsync(GetAgent_ByFollowRt pRt);
        Task<SetAgentRp> SetAgent(List<GetAgent_ByKeyResult> pCustomerData, List<GetUsrSMSTel_ByUserResult> pUsrSMSTelData, List<GetUsrSMSGroupSetResult> pUsrSMSGroupSetData, List<GetAgentAccountTypeTranV2LstResult> pAgentAccountTypeLogData, char pActionType, List<GetTranLogDetailResult> pTranLogDetail);

        Task<SetBaseRp> SetProcessAccountInfoApplication(List<GetAgent_ByKeyResult> pCustomerData, List<GetUsrSMSTel_ByUserResult> pUsrSMSTelData, List<GetUsrSMSGroupSetResult> pUsrSMSGroupSetData, List<GetAgentAccountTypeTranV2LstResult> pAgentAccountTypeLogData,
                                                                      List<GetTranLogDetailResult> pTranLogDetail, char pActionType,
                                                                      string pAgentCodeIn, string pAlteredAgentCodeIn, string pAllAlteredStr, string pAllAlteredManageStr, string pAppliedReason,
                                                                      string pAgentExtDataJson, string pAgentAuthAccessJson, string pDataChangedFieldJson, long? pUpdBy, long? pAuthBy);

        Task<SetBaseRp> SetProcessAccountInfoApplication_AgentExt(SetAgentExtRt pRt, string pAgentCodeIn, string pAppliedReason, long? pUpdBy, long? pAuthBy);

        Task<GetNewAgentCodeListRp> GetNewAgentCodeList(GetNewAgentCodeListRt pRt);
        Task<GetAgentListRp> GetAgentList(GetAgentListRt pRt);
        GetBTM_Api_EmptyCardRp GetBTM_Api_EmptyCard(GetBTM_Api_EmptyCardRt pRt);
        string GetBTM_Api_CreateCard(GetBTM_Api_CreateCardRt pRt);

        //AgentRove
        Task<GetAgentRove_ByRowIDRp> GetAgentRove_ByRowId(long RowID);
        Task<SetBaseRp> SetAgentRove(System.Collections.Generic.List<GetAgentRove_ByRowIDResult> pAgentRoveData, char pActionType);
        Task<GetAgentRoveListRp> GetAgentRoveLst(GetAgentRoveListRt pRt);

        //AgentDtl
        Task<GetAgentAnyTranRp> GetAgentAnyTran(GetAgentAnyTranRt pRt);
        Task<GetAgentLangRp> GetAgentLang();
        Task<GetAgentSameCodeRp> GetAgentSameCode(string agentCode, string agentCodeOld);
        Task<GetAgentExistsRp> GetAgentExists(string pType, string pValue, long pRowId);

        //Rove
        Task<GetRoveTranListRp> GetRoveTranList(GetRoveTranListRt pRt);
        Task<SetBaseRp> SetRoveTran(SetRoveTranRt pRt);



        Task<GetAgentRoveSameCodeRp> GetAgentRoveSameCode(string pAgentCodeOld);

        Task<GenAccessTokenRp> GenAccessToken(string pRt);
        Task<GetActiveRptRp> GetActiveReport(string pRt);
        Task<GetExcelExportRp> GetExcelExport(string pToken);

        #region "AgentSummary_CompAll 集團概況"

        Task<GetAgentSummary_AmountByCurrCodeRp> GetAgentSummary_AmountByCurrCodeAsync(GetAgentSummary_AmountByCurrCodeRt pRt);
        GetAgentSummary_BAmountByCurrCodeRp GetAgentSummary_BAmountByCurrCode(GetAgentSummary_BAmountByCurrCodeRt pRt);
        GetAgentSummary_HoldChipAmtByCurrCodeRp GetAgentSummary_HoldChipAmtByCurrCode(GetAgentSummary_HoldChipAmtByCurrCodeRt pRt);
        GetChipTranRp GetChipTran(GetChipTranRt pRt);
        Task<GetChipTranRp> GetChipTranAsync(GetChipTranRt pRt);
        Task<GetAgentSummary_ChipTran_DtlRp> GetAgentSummary_ChipTran_DtlAsync(GetAgentSummary_ChipTran_DtlRt pRt);
        GetIOUPenalty_Grp_AgentRp GetIOUPenalty_Grp_Agent(GetIOUPenalty_Grp_AgentRt pRt);
        GetIOUPenalty_Grp_AgentTypeRp GetIOUPenalty_Grp_AgentType(GetIOUPenalty_Grp_AgentTypeRt pRt);
        GetIOUPenalty_ByMTypeRp GetIOUPenalty_ByMType(GetIOUPenalty_ByMTypeRt pRt);
        Task<GetIOUPenalty_ByMTypeRp> GetIOUPenalty_ByMTypeAsync(GetIOUPenalty_ByMTypeRt pRt);
        GetExpTranByAgentCageRp GetExpTranByAgentCage(GetExpTranByAgentCageRt pRt);
        GetCapitalTran_StoreRp GetCapitalTran_Store(GetCapitalTran_StoreRt pRt);
        Task<GetCapitalTran_StoreRp> GetCapitalTran_StoreAsync(GetCapitalTran_StoreRt pRt);
        Task<GetAgentSummary_CapitalTran_DtlRp> GetAgentSummary_CapitalTran_DtlAsync(GetAgentSummary_CapitalTran_DtlRt pRt);
        GetAgentSummary_IOUStatusDtl2Rp GetAgentSummary_IOUStatusDtl2(GetAgentSummary_IOUStatusDtl2Rt pRt);
        GetRollChkSum_ByCurrCodeRp GetRollChkSum_ByCurrCode(GetRollChkSum_ByCurrCodeRt pRt);
        GetRollChkSum_ByCurrCode_InstantRp GetRollChkSum_ByCurrCode_Instant(GetRollChkSum_ByCurrCode_InstantRt pRt);

        #endregion "AgentSummary_CompAll 集團概況"

        //查數易-->積分-->積分概況-->前累積分
        GetBFExpenseRp GetBFExpense(GetBFExpenseRt pRt);

        GetBFExpenseWithCurrCodeRp GetBFExpenseWithCurrCode(GetBFExpenseWithCurrCodeRt pRt);

        GetExpenseDtl_BFRp GetExpenseDtl_BF(GetExpenseDtl_BFRt pRT);

        GetExpenseDtl_EXPRp GetExpenseDtl_EXP(GetExpenseDtl_EXPRt pRT);

        GetExpenseDtl_CurrMTHRp GetExpenseDtl_CurrMTH(GetExpenseDtl_CurrMTHRt pRT);

        //Usr SMS
        Task<GetUsrSMSGroupSetRp> GetUsrSMSGroupSetAsync(GetUsrSMSRt pRt);

        Task<GetUsrSMSTel_ByAgentCodeInRp> GetUsrSMSTel_ByAgentCodeInAsync(GetUsrSMSRt pRt);
        Task<GetUsrSMSTel_ByUserRp> GetUsrSMSTel_ByUserAsync(GetUsrSMSRt pRt);

        Task<GetDocumentByRefRidRp> GetDocumentByRefRid(GetDocumentByRefRidRt pRt);

        Task<SetDocument_AgentRp> SetDocumentAsync(SetDocument_AgentRt pSetDocumentRt);

        Task<SetDocument_AgentRp> SetDocumentWithAgentContractAsync(SetDocumentWithAgentContractRt pSetDocumentRt);

        GetRollingByYearMthRp GetRollingByYearMth(GetRollingByYearMthRt pRt);

        Task<GetAgentCredit_AgentCodeInRp> GetAgentCredit_AgentCodeIn(GetAgentByCodeInRt pRt);

        Task<GetJunketLstRp> GetJunketLst();
        Task<GetAgentJunketRp> GetAgentJunket(GetByAgentCodeIn pRt);
        Task<GetAgentJunketSalesRp> GetAgentJunketSales(GetByAgentCodeIn pRt);
        Task<GetAgentJunket_ByRowIDRp> GetAgentJunket_ByRowID(long RowID);
        Task<GetAgentJunketSales_ByRowIDRp> GetAgentJunketSales_ByRowID(long RowID);
        Task<SetBaseRp> SetAgentJunket(SetAgentJunketRt pRt);
        Task<SetBaseRp> SetAgentJunketSales(SetAgentJunketSalesRt pRt);

        Task<GetAgentSummary_CustomerByAgentCodeRp> GetAgentSummary_CustomerByAgentCode(GetAgentSummary_CustomerByAgentCodeRt pRt);
        Task<GetAgentSummary_PaymentSolutionRp> GetAgentSummary_PaymentSolutionPopUp(GetAgentSummary_PaymentSolutionRt pRt);
        GetAgentSummary_PaymentSolutionRp GetAgentSummary_PaymentSolution(GetAgentSummary_PaymentSolutionRt pRt);

        GetAgentSummary_TripPointRp GetAgentSummary_TripPoint(GetAgentSummary_TripPointRt pRt);

        GetAgentSummary_PaymentSolutionDtlRp GetAgentSummary_PaymentSolutionDtl(GetAgentSummary_PaymentSolutionDtlRt pRt);
        Task<GetExpTranByAgentCageRp> GetExpTranByAgentCageTask(GetExpTranByAgentCageRt pRt);
        Task<GetAgentCompanyStoreCardRp> GetAgentCompanyStoreCard(GetAgentCompanyStoreCardRt pRt);
        Task<GetAgentExpCreditRp> GetAgentExpCredit(GetAgentExpCreditRt pRt);
        Task<GetAgentPointExpCreditRp> GetAgentPointExpCredit(GetAgentPointExpCreditRt pRt);
        GetAgentExtByAgentCodeInRp GetAgentExtByAgentCodeIn(GetAgentExtByAgentCodeInRt pRt);
        Task<GetAgentExtByAgentCodeInRp> GetAgentExtByAgentCodeInAsync(GetAgentExtByAgentCodeInRt pRt);

        Task<GetDLAgentExpCreditRp> GetDLAgentExpCredit(GetDLAgentExpCreditRt pRt);

        Task<string> SetAgentExpCredit(SetAgentExpCreditRt pRt);
        Task<string> SetAgentExt(SetAgentExtRt pRt);
        Task<string> SetNegativeStoreSendEmail(SetNegativeStoreSendEmailRt pRt);
        //sms
        //Task<SetSMSAgentWelcomeRp> SetSMSAgentWelcome(SetSMSAgentWelcomeRt pRt);

        GetAgentSummary_RollingAmtByCompRp GetAgentSummary_RollingAmtByComp(GetAgentSummary_RollingAmtByCompRt pRt);

        GetAgentSummary_RollingAmtByComp_InstantRp GetAgentSummary_RollingAmtByComp_Instant(GetAgentSummary_RollingAmtByComp_InstantRt pRt);

        GetChipTranByCompRp GetChipTranByComp(GetChipTranByCompRt pRt);

        GetAgentSummary_MthInterestByCompRp GetAgentSummary_MthInterestByComp(GetAgentSummary_MthInterestByCompRt pRt);

        GetCapitalTranDtl_ByCompRp GetCapitalTranDtl_ByComp(GetCapitalTranDtl_ByCompRt pRt);

        GetAgentCommDrinkDtl_AgentRp GetAgentCommDrinkDtl_Agent(GetAgentCommDrinkDtl_AgentRt pRt);

        Task<GetCreditControlLabelDisplay_ByAgentCodeInRp> GetCreditControlLabelDisplay_ByAgentCodeInAsync(GetCreditControlLabelDisplay_ByAgentCodeInRt pRt);

        Task<GetAgentTypeRatioRp> GetAgentTypeRatioAsync(GetAgentTypeRatioRt pRt);

        Task<GetAgentTypeRatioV2Rp> GetAgentTypeRatioV2Async(GetAgentTypeRatioV2Rt pRt);

        Task<GetAgentSummary_CreditRollRatioRp> GetAgentSummary_CreditRollRatioAsync(GetAgentSummary_CreditRollRatioRt pRt);

        Task<GetLargeSizeImagesRp> GetLargeSizeImages();

        GetAgentSummaryCredit_UpLvl_Dtl_ByCurrCodeRp GetAgentSummaryCredit_UpLvl_Dtl_ByCurrCode(GetAgentSummaryCredit_UpLvl_Dtl_ByCurrCodeRt pRt);

        GetQuestByAgentCodeInRp GetQuestByAgentCodeIn(GetQuestByAgentCodeInRt pRt);

        Task<GetQuestByAgentCodeInRp> GetQuestByAgentCodeInAsync(GetQuestByAgentCodeInRt pRt);

        //CustBlackList
        Task<GetCustBlackList_ByRowIDRp> GetCustBlackList_ByRowId(long RowID);
        Task<SetBaseRp> SetCustBlackList(System.Collections.Generic.List<GetCustBlackList_ByRowIDResult> pAgentRoveData, char pActionType);
        Task<GetCustBlackListListRp> GetCustBlackListLst(GetCustBlackListListRt pRt);
        Task<GetRoveListRp> GetRoveListAsync(GetRoveListRt pRt);

        GetRoveListRp GetRoveList(GetRoveListRt pRt);
        Task<GetRoveDtlListRp> GetRoveDtlListAsync(GetRoveDtlListRt pRt);
        Task<GetRoveIdentity_ByTranNoRp> GetRoveIdentity_ByTranNoAsync(GetRoveIdentity_ByTranNoRt pRt);
        Task<GetRoveIdentity_ByRefRIDRp> GetRoveIdentity_ByRefRIDAsync(GetRoveIdentity_ByRefRIDRt pRt);

        GetAgentFollowRp GetAgentFollow(GetAgentFollowRt pRt);
        GetAgentFollowDtlRp GetAgentFollowDtl(GetAgentFollowDtlRt pRt);
        Task<GetAgentFollowRp> GetAgentFollowAsync(GetAgentFollowRt pRt);
        Task<GetAgentFollowDtlRp> GetAgentFollowDtlAsync(GetAgentFollowDtlRt pRt);
        GetStaffFollowLstRp GetStaffFollowLst(GetStaffFollowLstRt pRt);
        GetStaffFollowDtlRp GetStaffFollowDtl(GetStaffFollowDtlRt pRt);
        Task<GetStaffFollowLstRp> GetStaffFollowLstAsync(GetStaffFollowLstRt pRt);
        Task<GetStaffFollowDtlRp> GetStaffFollowDtlAsync(GetStaffFollowDtlRt pRt);
        Task<GetTeamList_AgentRp> GetTeamList_Agent(GetTeamList_AgentRt pRt);
        Task<GetTeamMemberListByAgentRp> GetTeamMemberListByAgent(GetTeamMemberListByAgentRt pRt);
        Task<GetTeamMemberList_AgentRp> GetTeamMemberList_Agent(GetTeamMemberList_AgentRt pRt);
        Task<SetAgentFollowInfoRp> SetAgentFollowInfo(SetAgentFollowInfoRt pRt);
        Task<SetStaffFollowInfoRp> SetStaffAgentFollow(SetStaffFollowInfoRt pRt);

        Task<SetRoveRp> SetRove(SetRoveRt pRt);

        Task<MergeRoveTranRp> MergeRoveTran(MergeRoveTranRt pRt);

        GetRoveCountryMappingRp GetRoveCountryMapping();
        Task<GetAgentContactRp> GetAgentContact(GetAgentContactRt pRt);
        Task<string> SetAgentContact(SetAgentContactRt pRt);

        Task<GetCreditControlAgentRp> GetCreditControlAgentAsync(GetCreditControlAgentRt pRt);
        Task<GetAgentRemarkHis_ByUsrRIDRp> GetAgentRemarkHis_ByUsrRIDAsync(GetAgentRemarkHis_ByUsrRIDRt pRt);
        Task<GetCustomerChipTranInfoRp> GetCustomerChipTranInfo(GetCustomerChipTranInfoRt pRt);
        GetCustomerBalChipTranDtlRp GetCustomerBalChipTranDtl(GetCustomerBalChipTranDtlRt pRt);
        GetCustomerWalletInfoRp GetCustomerWalletInfo(GetCustomerWalletInfoRt pRt);

        GetAgentContactMethodLstByAgentRp GetAgentContactMethodLstByAgent(GetAgentContactMethodLstByAgentRt pRt);
        GetAgentContactMethodRp GetAgentContactMethod(GetAgentContactMethodRt pRt);
        SetAgentContactMethodRp SetAgentContactMethod(SetAgentContactMethodRt pRt);

        Task<GetGroupMarkerSetRp> GetGroupMarkerSetAsync(GetGroupMarkerSetRt pRt);
        SetGroupMarkerSetRp SetGroupMarkerSet(SetGroupMarkerSetRt pRt);

        Task<GetAgentSummary_ExpTranRp> GetAgentSummary_ExpTranAsync(GetAgentSummary_ExpTranRt pRt);

        GetAgentCommentRp GetAgentComment(GetAgentCommentRt pRt);
        Task<SUNCRM_GetAgentPerformance_RollingRp> SUNCRM_GetAgentPerformance_RollingAsync(GetAgentCRMDashboardByKeyRt pRt);
        Task<SUNCRM_GetAgentLastActivityRp> SUNCRM_GetAgentLastActivityAsync(GetAgentCRMDashboardByKeyRt pRt);

        Task<SUNCRM_GetAgentPerformanceRp> SUNCRM_GetAgentPerformanceAsync(GetAgentCRMDashboardByKeyRt pRt);

        Task<GetCRMAgentCheckInRp> GetCRMAgentCheckInAsync(GetCRMAgentCheckInRt pRt);

        Task<GetAgentWinLossByYearsRp> GetAgentWinLossByYears(GetAgentWinLossByYearsRt pRt);

        Task<GetAgentIdentityLstRp> GetAgentIdentityLst(GetAgentIdentityLstRt pRt);

        Task<string> SetAgentIdentity(SetAgentIdentityRt pRt);

        Task<GetAgentPerferenceRp> GetAgentPerference(GetAgentPerferenceRt pRt);

        Task<GetAgentMeetUpRp> GetAgentMeetUp(GetAgentMeetUpRt pRt);

        Task<GetAgentSummary_MDBossRp> GetAgentSummary_MDBoss(GetAgentSummary_MDBossRt pRt);

        Task<GetAgentContractLstRp> GetAgentContractLst(GetAgentContractLstRt pRt);
        Task<GetAgentFollowDtl_ByAgentCodeInRp> GetAgentFollowDtl_ByAgentCodeIn(GetAgentFollowDtl_ByAgentCodeInRt pRt);

        Task<GetMDAgentList_MDDRp> GetMDAgentList_MDD(GetMDAgentSearchRt pRt);

        Task<GetMDAgentNewAssignList_MDDRp> GetMDAgentNewAssignList_MDD(GetMDAgentSearchRt pRt);

        Task<GetMDAgentTransferList_MDDRp> GetMDAgentTransferList_MDD(GetMDAgentSearchRt pRt);

        Task<GetAgentSummary_CheckInDetailRp> GetAgentSummary_CheckInDetail(GetByAgentCodeIn pRt);

        Task<GetAgentPreferenceByAgentRp> GetAgentPreferenceByAgent(GetByAgentCodeIn pRt);

        Task<GetAgentContactSituationByAgentRp> GetAgentContactSituationByAgent(GetByAgentCodeIn pRt);

        Task<GetAgentContactLstRp> GetAgentContactLst(GetAgentContactLstRt pRt);

        Task<GetAgentContactByAgentRp> GetAgentContactByAgent(GetAgentContactByAgentRt pRt);

        Task<GetAgentCommentSituationByAgentRp> GetAgentCommentSituationByAgent(GetByAgentCodeIn pRt);

        Task<GetComplaintLstRp> GetComplaintLst(GetComplaintLstRt pRt);

        Task<GetComplaintByAgentRp> GetComplaintByAgent(GetComplaintByAgentRt pRt);

        Task<GetAdviceLstRp> GetAdviceLst(GetAdviceLstRt pRt);

        Task<GetAdviceByAgentRp> GetAdviceByAgent(GetAdviceByAgentRt pRt);

        Task<GetDocumentByRefRid_MDDRp> GetDocumentByRefRid_MDD(GetDocumentByRefRid_MDDRt pRt);

        Task<GetMDWinLossMthDtl_MDDRp> GetMDWinLossMthDtl_MDD(GetMDWinLossMthDtl_MDDRt pRt);
        Task<GetAgentCreditLabelRp> GetAgentCreditLabel(GetByAgentCodeIn pRt);

        Task<GetAgentContactByAgentCodeInRp> GetAgentContactByAgentCodeIn(GetByAgentCodeIn pRt);

        Task<GetCRMAgentSMSPreferenceRp> GetCRMAgentSMSPreferenceAsync(GetCRMAgentSMSPreferenceRt pRt);

        Task<SetCRMAgentSMSPreferenceRp> SetCRMAgentSMSPreferenceAsync(SetCRMAgentSMSPreferenceRt pRt);

        Task<GetSMSAgentFollowRp> GetSMSAgentFollowAsync(GetSMSAgentFollowRt pRt);

        GetSMSAgentFollowRp GetSMSAgentFollow(GetSMSAgentFollowRt pRt);

        GetCustWinLossTranLogRp GetCustWinLossTranLog(GetCustWinLossTranLogRt pRt);

        GetCustWinLossTranEditLogRp GetCustWinLossTranEditLog(GetCustWinLossTranEditLogRt pRt);


        Task<SetDocument_AgentRp> SetDocumentTmpAsync(SetDocument_AgentRt pSetDocumentRt, double imgSize);

        SetDocument_AgentRp SetDocumentTmp(SetDocument_AgentRt pSetDocumentRt, double imgSize);

        Task<GetDocumentByIdRp> GetDocumentByIdAsync(long pRowID);

        Task<GetImagesWithoutThumbRp> GetImagesWithoutThumbAsync();

        Task<GetAgentSummary_ExpTran_ByExpCategoryRp> GetAgentSummary_ExpTran_ByExpCategoryAsync(GetAgentSummary_ExpTran_ByExpCategoryRt pRt);

        Task<GetAgentAccountTypeTranV2LstRp> GetAgentAccountTypeTranV2Lst(GetAgentAccountTypeTranV2LstRt pRt);

        Task<GetIOUTran_ByGuidRp> GetIOUTran_ByGuidAsync(GetIOUTran_ByGuidRt pRt);

        Task<GetAgentSummaryCredit_UpLvl_V3Rp> GetAgentSummaryCredit_UpLvl_V3Async(GetAgentSummaryCredit_UpLvl_Dtl_V3Rt pRt);

        Task<GetIOUContractNoRp> GetIOUContractNoAsync(GetIOUContractNoRt pRt);

        Task<GetSMSIntroduceFollowStaffTemplateTypeRp> GetSMSIntroduceFollowStaffTemplateType(GetSMSIntroduceFollowStaffTemplateTypeRt pRt);

        Task<GetAgentFollowDtl_SMS_WELCOME_LVL4TO9Rp> GetAgentFollowDtl_SMS_WELCOME_LVL4TO9(GetAgentFollowDtl_SMS_WELCOME_LVL4TO9Rt pRt);

        Task<ProcessAgentTypeImportRp> ProcessAgentTypeImportAsync(ProcessAgentTypeImportRt pRt);

        Task<GetAgentTypeImportListRp> GetAgentTypeImportListAsync(GetAgentTypeImportListRt pRt);
        Task<GetAgentTypeImportDtlRp> GetAgentTypeImportDtlAsync(GetAgentTypeImportDtlRt pRt);

        GetCRMBookingSummaryForAgentRp GetCRMBookingSummaryForAgent(GetCRMBookingSummaryForAgentRt pRt);

        Task<GetAgentFollowHistoryRp> GetAgentFollowHistoryAsync(GetAgentFollowHistoryRt pRt);

        Task<GetAgentAuthAccessLstRp> GetAgentAuthAccessLstAsync(GetAgentAuthAccessLstRt pRt);

        Task<SetBaseRp> SetAgentAuthAccess(SetAgentAuthAccessRt pRt);

        Task<GetFollowUserByUsrIdRp> GetFollowUserByUsrId(GetFollowUserByUsrIdRt pRt);

        Task<SetBaseRp> GenAgentSpecialCreateSMS(GenAgentSpecialCreateSMSRt pRt);

        Task<SetIOURejectLogRp> SetIOURejectLog(SetIOURejectLogRt pRt);
        Task<GetIOURejectLogRp> GetIOURejectLog(GetIOURejectLogRt pRt);

        GetExpTranSummaryByAgentCageRp GetExpTranSummaryByAgentCage(GetExpTranSummaryByAgentCageRt pRt);
        Task<GetExpTran_DtlRp> GetExpTran_DtlTask(GetExpTran_DtlRt pRt);

        GetUsr_ByRowIDForAgentRp GetUsr_ByRowId(long RowID);

        Task<SetBaseRp> SetProcessAgentStatusChangeSMS(SetProcessAgentStatusChangeSMSRt pRt);

        SetBaseRp CheckAgentIsCreateQualified(CheckAgentIsCreateQualifiedRt pRt);

        Task<SetApiGoogleTranslateRp> SetApiGoogleTranslate(SetApiGoogleTranslateRt pRt);

        Task<GetRemittanceTranListRp> GetRemittanceTranList(GetRemittanceTranListRt pRt);

        Task<GetRemittanceLabelRp> GetRemittanceLabelAsync(GetByAgentCodeIn pRt);

        //BlackList
        Task<GetBlackList_ByRowIDRp> GetBlackList_ByRowID(long RowID);
        Task<SetBaseRp> SetBlackList(System.Collections.Generic.List<GetBlackList_ByRowIDResult> pBlackListData, char pActionType);
        Task<GetBlackListListRp> GetBlackListLst(GetBlackListListRt pRt);
        Task<GetBlackListImportDtlRp> GetBlackListImportDtl(GetBlackListImportDtlRt pRt);
        Task<GetBlackListImportLstRp> GetBlackListImportLst(GetBlackListImportLstRt pRt);
        Task<SetBlackListImportRp> SetBlackListImport(SetBlackListImportRt pRt);
        Task<GetBlackListByIDNoInEmployeeBlackListRp> GetBlackListByIDNoInEmployeeBlackList(GetBlackListByIDNoInEmployeeBlackListRt pRt);
        #region SUNERP

        Task<GetAgentSummaryProfileNotifyByAgentCodeInRp> GetAgentSummaryProfileNotifyByAgentCodeIn(GetAgentSummaryProfileNotifyByAgentCodeInRt pRt);
        #endregion

        Task<GetAgentAppsAuthAccessRp> GetAgentAppsAuthAccessAsync(GetAgentAppsAuthAccessRt pRt);






        Task<SetAgentAppsAuthAccessRp> SetAgentAppsAuthAccessAsync(SetAgentAppsAuthAccessRt pRt);

        Task<SendTelbAgentWebPasswordSMSRp> SendTelbAgentWebPasswordSMSAsync(SendTelbAgentWebPasswordSMSRt pRt);
        Task<SetBaseRp> SetProcessAgentAccountType(SetProcessAgentAccountTypeRt pRt);
        Task<SetProcessManualAgentAccountTypeV4Rp> SetProcessManualAgentAccountTypeV4(SetProcessManualAgentAccountTypeV4Rt pRt);
        Task<GetAgentAccTypeInfoByAgentCodeInV4Rp> GetAgentAccTypeInfoByAgentCodeInV4(GetAgentAccTypeInfoByAgentCodeInV4Rt pRt);
        Task<GetAgentUpLvlAccountTypeByAgentCodeInRp> GetAgentUpLvlAccountTypeByAgentCodeIn(GetByAgentCodeIn pRt);
        Task<GetAgentAccountTypeLabelRp> GetAgentAccountTypeLabel(GetAgentAccountTypeLabelRt pRt);
        Task<GetAgentTypeLabelEliteRp> GetAgentTypeLabelElite(GetAgentTypeLabelEliteRt pRt);

        Task<SendTelbAgentResetWebPasswordSMSRp> SendTelbAgentResetWebPasswordSMSAsync(SendTelbAgentResetWebPasswordSMSRt pRt);
        SetBaseRp ImmediatelyAgentAccountTypeUpDownV4(ImmediatelyAgentAccountTypeUpDownV4Rt pRt);

        GetAgentAccTypeLogRp GetAgentAccTypeLog(GetAgentAccTypeLogRt pRt);

        CheckAgentIsCategoryInActiveWhiteListRp CheckAgentIsCategoryInActiveWhiteList(CheckAgentIsCategoryInActiveWhiteListRt pRt);

        GetBlackListInfoByMatchKeyV2Rp GetBlackListInfoByMatchKeyV2(GetBlackListInfoByMatchKeyV2Rt pRt);

        Task<GetBlackListInfoByMatchKeyV2Rp> GetBlackListInfoByMatchKeyV2Async(GetBlackListInfoByMatchKeyV2Rt pRt);

        GetDocumentByCategoryTypeRp GetDocumentByCategoryType(GetDocumentByCategoryTypeRt pGetDocumentByCategoryTypeRt);

        CheckAgentAccAppFormVisibilityRp CheckAgentAccAppFormVisibility(CheckAgentAccAppFormVisibilityRt pRt);

        GetLookUpItemListByTypesRp GetLookUpItemListByTypes(GetLookUpItemListByTypesRt pRt);

        Task<SetProcessImportManualAgentAccountTypeV4Rp> SetProcessImportManualAgentAccountTypeV4(SetProcessImportManualAgentAccountTypeV4Rt pRt);

        Task<GetSunPosExpTranListRp> GetSunPosExpTranList(GetSunPosExpTranListRt pRt);

        GetSunPosExpTranSummaryByAgentCageRp GetSunPosExpTranSummaryByAgentCage(GetSunPosExpTranSummaryByAgentCageRt pRt);

        Task<GetSunPosExpTranDtlRp> GetSunPosExpTranDtl(GetSunPosExpTranDtlRt pRt);

        SetUnlockFinanceAppAgentTelRp SetUnlockFinanceAppAgentTel(SetUnlockFinanceAppAgentTelRt pRt);

        GetFinanceAppsAgentTelLockRp GetFinanceAppsAgentTelLock(GetFinanceAppsAgentTelLockRt pRt);
		
        CheckAccountInfoApplicationByAgentCodeInRp CheckAccountInfoApplicationByAgentCodeIn(CheckAccountInfoApplicationByAgentCodeInRt pRt);

    }
}
