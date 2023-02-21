using System.Threading.Tasks;
using RollsMary.Base.BaseService;

namespace RollsMary.Base.Service {

    public interface IBaseRepository {

        GetCheckActionAuthorityRp GetCheckActionAuthority(GetCheckActionAuthorityRt pRt);

        Task<GetCheckActionAuthorityRp> GetCheckActionAuthorityAsync(GetCheckActionAuthorityRt pRt);

        GetAgentByAgentCodeUCRp GetAgentByAgentCodeUC(GetAgentByAgentCodeUCRt pGetAgentByAgentCodeUCRt);

        Task<GetAgentByAgentCodeUCRp> GetAgentByAgentCodeUCAsync(GetAgentByAgentCodeUCRt pGetAgentByAgentCodeUCRt);
        GetAgentFurtherInfoByAgentCodeUCRp GetAgentFurtherInfoByAgentCodeUC(GetAgentFurtherInfoByAgentCodeUCRt pGetAgentFurtherInfoByAgentCodeUCRt);
        Task<GetAgentFurtherInfoByAgentCodeUCRp> GetAgentFurtherInfoByAgentCodeUCAsync(GetAgentFurtherInfoByAgentCodeUCRt pGetAgentFurtherInfoByAgentCodeUCRt);

        GetTeamList_BaseRp GetTeamList_Base(GetTeamList_BaseRt pRt);
        Task<GetCustomerUCRp> GetCustomerUCAsync(GetCustomerUCRt pGetCustomerUCRy);
        GetTeamMemberList_BaseRp GetTeamMemberList_Base(GetTeamMemberList_BaseRt pRt);
        Task<GetDocumentByRowIDRp> GetDocumentByRowIDAsync(GetDocumentByRowIDRt pGetDocumentRt);
        GetUserRp GetUser_Base(GetUserRt pRt);

        GetExpTranCard_ByRowIDRp GetExpTranCard_ByRowId(long RowID);

        Task<GeteSettleTranAdditionalFeeRp> GeteSettleTranAdditionalFee(GeteSettleTranAdditionalFeeRt pRt);

        GetSMSLang_ByAgentCodeInRp GetSMSLang_ByAgentCodeIn(GetSMSLang_ByAgentCodeInRt pRt);
        Task<GetDocumentByCategoryTypeRp> GetDocumentByCategoryTypeAsync(GetDocumentByCategoryTypeRt pGetDocumentByCategoryTypeRt);

        GetDocumentByRowIDRp GetDocumentByRowID(GetDocumentByRowIDRt pGetDocumentRt);

        GetDocumentByCategoryTypeRp GetDocumentByCategoryType(GetDocumentByCategoryTypeRt pGetDocumentByCategoryTypeRt);

        GetAgentInfoForRollingUCRp GetAgentInfoForRollingUC(GetAgentInfoForRollingUCRt pGetAgentInfoForRollingUCRt);

        Task<GetAgentInfoForRollingUCRp> GetAgentInfoForRollingUCAsync(GetAgentInfoForRollingUCRt pGetAgentInfoForRollingUCRt);

        Task<SetTransferCentreRp> SetTransferCentreAsync(SetTransferCentreRt pSetTransferCentreRt);

        Task<SetDocumentRp> SetDocumentAsync(SetDocumentRt pSetDocumentRt);
        Task<SetDocumentWithAgentContractRp> SetDocumentWithAgentContractAsync(SetDocumentWithAgentContractRt pSetDocumentWithAgentContractRt);

        Task<GetAgentByAgentCodeRp> GetAgentByAgentCode(GetAgentByAgentCodeUCRt pGetAgentByAgentCodeUCRt);

        GetAgentLock_ByRowIDRp GetAgentLock_ByRowID(GetByRowIdRt_Base pRt);

        GetIVRAuthPersonRp GetIVRAuthPerson(GetIVRAuthPersonRt pRt);

        SetAgentLockRp SetAgentLock(SetAgentLockRt pSetAgentLockRt);

        SetAgentRp_Base SetAgent(SetAgentRt_Base pSetAgentRt);

        GetAgent_ByKeyRp_Base GetAgent_ByKey(GetByAgentCodeIn_Base pRt);

        Task<GetAgentTreeRp> GetAgentTreeAsync(GetAgentTreeRt_Base pRt);

        Task<GetPrintoutAlignLstRp> GetPrintoutAlignLst(GetPrintoutAlignLstRt pRt);

        Task<SetPrintoutAlignRp> SetPrintoutAlign(SetPrintoutAlignRt pRt);

        //Task<string> SetProcessSMS(SetProcessSMSRt pRt);

        Task<OnlyMsgRp_Base> SetUsr(SetUsrRt pRt);

        Task<GenStaffCardActCodeRp> GenStaffCardActCode(GenStaffCardActCodeRt pRt);

        Task<GetMUserByUsrIdRp> GetMUserByUsrId(GetMUserByUsrIdRt pRt);

        Task<GetUserRp> GetUser(GetUserRt pRt);

        Task<SetUserRp> SetUser(SetUserRt pRt);

        Task<GetSettlePeriodListRp> GetSettlePeriodList(GetSettlePeriodListRt pRt);

        Task<GetCustomerByTelbCustIdOrRIdRp> GetCustomerByTelbCustIdOrRId(GetCustomerByTelbCustIdOrRIdRt pRt);

        Task<GetFunctionFilterRp> GetFunctionFilter(GetFunctionFilterRt pRt);

        SetFunctionFilterRp SetFunctionFilter(SetFunctionFilterRt pRt);

        Task<SetUserEnquiryLogRp> SetUserEnquiryLogAsync(SetUserEnquiryLogRt pRt);

        Task<GetAgentRelationRp> GetAgentRelationAsync(GetAgentRelationRt pRt);

        Task<GetAgentRelation_DisplayRp> GetAgentRelation_DisplayAsync(GetAgentRelationRt pRt);

        SetAgentRelationRp SetAgentRelation(SetAgentRelationRt pRt);

        Task<GetAgentLabelRp> GetAgentLabelAsync(GetAgentLabelRt pRt);

        GetAgentLabelRp GetAgentLabel(GetAgentLabelRt pRt);

        Task<GetAgentRemarkHistoryRp> GetAgentRemarkHistoryListAsync(GetAgentRemarkHistoryRt pRt);

        Task<GetFlowSetRp> GetFlowSetAsync(GetFlowSetRt pRt);

        Task<GetDataTableRp_Base> GetFlowDataAsync(GetFlowDataRt pRt);

        GetDataTableRp_Base GetFlowData(GetFlowDataRt pRt);

        Task<GetCardCodeRp> GetCardCodeAsync(GetCardCodeRt pRt);

        Task<GetIOUTran_Base_ByRowIDResultRp> GetIOUTran_Base_ByRowID(long RowId);

        Task<GetChipTran_Base_ByRowIDResultRp> GetChipTran_Base_ByRowID(long RowId);

        Task<GetChipTran_Base_ByGuidRp> GetChipTran_Base_ByGuid(GetChipTran_Base_ByGuidRt pRt);

        Task<GetCapitalTran_Base_ByRowIDResultRp> GetCapitalTran_Base_ByRowID(long RowId);

        Task<GetSpecialIOUTran_Base_ByRowIDResultRp> GetSpecialIOUTran_Base_ByRowIDAsync(long RowId);

        GetSpecialIOUTran_Base_ByRowIDResultRp GetSpecialIOUTran_Base_ByRowID(long RowId);

        Task<GetIOUTran_Base_RptAustResultRp> GetIOUTran_Base_RptAust(GetIOUTran_Base_RptAustRt pRt);

        Task<GetIOUTran_Base_PrintDataResultRp> GetIOUTran_Base_PrintData(GetIOUTran_Base_PrintDataRt pRt);

        Task<GetSpecialIOUTran_Base_PrintDataResultRp> GetSpecialIOUTran_Base_PrintData(GetIOUTran_Base_PrintDataRt pRt);

        Task<GetFoodDrinkBalSummaryRp> GetFoodDrinkBalSummaryAsync(GetFoodDrinkBalSummaryRt pRt);

        Task<GetFoodDrinkBalSummary_V2Rp> GetFoodDrinkBalSummary_V2Async(GetFoodDrinkBalSummary_V2Rt pRt);

        Task<GetSettleTranDtlSumDeduct_BaseRp> GetSettleTranDtlSumDeduct_BaseAsync(GetSettleTranDtlSumDeduct_BaseRt pRt);

        Task<GetSettleTranDtlSumPointExpDtl_BaseRp> GetSettleTranDtlSumPointExpDtl_BaseAsync(GetSettleTranDtlSumPointExpDtl_BaseRt pRt);

        GetUsrSMSTel_BASERp GetUsrSMSTel_BASE(GetUsrSMSTel_BASERt pRt);

        Task<GetTransferAllTranRp> GetTransferAllTranAsync(GetByGUIDRt pRt);

        GetTransferAllTranRp GetTransferAllTran(GetByGUIDRt pRt);
        Task<GetTransferAllTran_PrintRp> GetTransferAllTran_PrintAsync(GetByGUIDRt pRt);
        Task<GetSettleTranCommSummaryRp> GetSettleTranCommSummaryAsync(GetSettleTranCommSummaryRt pRt);

        Task<GetAgentPointAndCommByYearMthRp> GetAgentPointAndCommByYearMthAsync(GetAgentPointAndCommByYearMthRt pRt);

        SetTransferCentreRollBackRp SetTransferCentreRollBack(SetTransferCentreRollBackRt pRt);

        Task<SetTransferCentreRollBackRp> SetTransferCentreRollBackAsync(SetTransferCentreRollBackRt pRt);

        Task<GetAccountingSummaryValuesRp> GetAccountingSummaryValues(GetAccountingSummaryValuesRt pRt);

        Task<GetBaseExcelExportRp> GetBaseExcelExport(string pToken);

        Task<GenBaseAccessTokenRp> GenBaseAccessToken(string pParam);

        Task<GetAgentAuthList_ByAgentCodeInRp> GetAgentAuthList_ByAgentCodeInAsync(GetByAgentCodeIn_Base pRt);

        Task<GetAgentSubLevelList_ByAgentCodeInRp> GetAgentSubLevelList_ByAgentCodeInAsync(GetByAgentCodeIn_Base pRt);

        Task<GetAgentCustomerList_ByAgentCodeInRp> GetAgentCustomerList_ByAgentCodeInAsync(GetByAgentCodeIn_Base pRt);

        //Task<GetAgentRollRankRp> GetAgentRollRankAsync(GetAgentRollRankRt pRt);

        //Task<GetAgentRollingFlowRp> GetAgentRollingFlowAsync(GetAgentRollingFlowRt pRt);

        //Task<GetAgentCustWLSettleInstantRp> GetAgentCustWLSettleInstantAsync(GetAgentCustWLSettleInstantRt pRt);

        //Task<GetAgentIOURp> GetAgentIOUAsync(GetAgentIOURt pRt);

        ////Task<GetAgentCreditRp> GetAgentCreditAsync(GetAgentCreditRt pRt);

        //Task<GetAgentTypeCRMDashRp> GetAgentTypeCRMDashAsync(GetAgentTypeCRMDashRt pRt);

        Task<GetAgentSummaryCredit_UpLvl_V2Rp> GetAgentSummaryCredit_UpLvl_V2Async(GetAgentSummaryCredit_UpLvl_Dtl_V2Rt pRt);

        GetAgentSummaryCredit_UpLvl_Dtl_V2Rp GetAgentSummaryCredit_UpLvl_Dtl_V2(GetAgentSummaryCredit_UpLvl_Dtl_V2Rt pRt);

        GetAgentSummaryCredit_UpLvl_Dtl_V3_HoldCommRp GetAgentSummaryCredit_UpLvl_Dtl_V3_HoldComm(GetAgentSummaryCredit_UpLvl_Dtl_V3_HoldCommRt pRt);

        GetAgentSummaryCredit_Dtl_V2Rp GetAgentSummaryCredit_Dtl_V2(GetAgentSummaryCredit_UpLvl_Dtl_V2Rt pRt);

        GetAgentSummaryCredit_FreezeDtlRp GetAgentSummaryCredit_FreezeDtl(GetAgentSummaryCredit_FreezeDtlRt pRt);

        GetAgentSummaryCredit_IOUPenalty_V2Rp GetAgentSummaryCredit_IOUPenalty_V2(GetAgentSummaryCredit_IOUPenalty_V2Rt pRt);

        Task<GetHtmlRp> GetHtml(GetHtmlRt pRt);

        Task<GetMthEndFxRateRp> GetMthEndFxRate(GetMthEndFxRateRt pRt);

        SetMthEndFxRateRp SetMthEndFxRate(SetMthEndFxRateRt pRt);

        GetCentroidPersonCheckHTMLRp GetCentroidPersonCheckHTML(GetCentroidPersonCheckHTMLRt pRt);

        Task<GetCentroidPersonCheckHTMLRp> GetCentroidPersonCheckHTMLAsync(GetCentroidPersonCheckHTMLRt pRt);

        GetIOUTran_Base_GroupIOURp GetIOUTran_Base_GroupIOU(GetIOUTran_Base_GroupIOURt pRt);

        Task<GetAgentCreditLabelRp> GetAgentCreditLabelAsync(GetAgentCreditLabelRt pRt);

        GetAgentLock_ByAgentActionRp GetAgentLock_ByAgentAction(GetAgentLock_ByAgentActionRt pRt);

        Task<GetDeptCommunicationListRp> GetDeptCommunicationListAsync(GetDeptCommunicationListRt pRt);

        Task<SetDeptCommunicationRp> SetDeptCommunicationAsync(SetDeptCommunicationRt pRt);

        Task<GetAgentAuth_UserControlRp> GetAgentAuth_UserControlAsync(GetByAgentCodeIn_Base pRt);

        Task<GetUser_UserControlRp> GetUser_UserControlAsync();
        GetUser_UserControlRp GetUser_UserControl();

        GetAgentAuthList_AgentCodeRp GetAgentAuthList_AgentCode(GetAgentAuthList_AgentCodeRt pRt);

        GetAgentAuthList_ByCNameRp GetAgentAuthList_ByCName(GetAgentAuthList_ByCNameRt pRt);

        #region 查數易-->戶口過期次數&累計轉碼月份顯示

        Task<GetAgentSummaryCredit_OverdueCntRp> GetAgentSummaryCredit_OverdueCnt(GetAgentSummaryCredit_OverdueCntRt pRt);

        Task<GetAgentSummary_RollingMonthLstRp> GetAgentSummary_RollingMonthLst(GetAgentSummary_RollingMonthLstRt pRt);

        #endregion 查數易-->戶口過期次數&累計轉碼月份顯示

        Task<GetBFPointSummary_ByAgentCodeInRp> GetBFPointSummary_ByAgentCodeIn(GetBFPointSummary_ByAgentCodeInRt pRt);

        Task<GetMthEndCurrListRp> GetMthEndCurrList(GetMthEndCurrListRt pRt);

        GetAgentProfileRp GetAgentProfile(GetAgentCRMBarByKeyRt pRt);

        Task<GetAgentProfileRp> GetAgentProfileAsync(GetAgentCRMBarByKeyRt pRt);

        Task<GetAgentType_tagsRp> GetAgentType_tagsAsync(GetAgentCRMBarByKeyRt pRt);


        Task<GetAgentFollowRp> GetAgentFollowAsync(GetAgentCRMBarByKeyRt pRt);
        Task<GetAgentFollow_LeaderRp> GetAgentFollow_LeaderAsync(GetAgentCRMBarByKeyRt pRt);
        Task<GetAgentPerformanceRp> GetAgentPerformanceAsync(GetAgentCRMBarByKeyRt pRt);
        Task<GetAgentPerformance_RollingRp> GetAgentPerformance_RollingAsync(GetAgentCRMBarByKeyRt pRt);

        Task<GetAgentCredit_SUNCRMRp> GetAgentCredit_SUNCRMAsync(GetAgentCRMBarByKeyRt pRt);
        Task<GetAgentCheckInRp> GetAgentCheckInAsync(GetAgentCRMBarByKeyRt pRt);
        Task<GetAgentCheckIn_tagsRp> GetAgentCheckIn_tagsAsync(GetAgentCRMBarByKeyRt pRt);
        Task<GetAgentGamingProductsRp> GetAgentGamingProductsAsync(GetAgentCRMBarByKeyRt pRt);
        Task<GetAgentWinLossDtlRp> GetAgentWinLossDtlAsync(GetAgentCRMBarByKeyRt pRt);
        Task<GetAgentExpensesRp> GetAgentExpensesAsync(GetAgentCRMBarByKeyRt pRt);
        Task<GetAgentLastActivityRp> GetAgentLastActivityAsync(GetAgentCRMBarByKeyRt pRt);
        Task<GetAgentCheckinActivitiesRp> GetAgentCheckinActivitiesAsync(GetAgentCRMBarByKeyRt pRt);
        Task<GetAgentCheckinActivitiesDtlRp> GetAgentCheckinActivitiesDtlAsync(GetAgentCRMBarByKeyRt pRt);
        Task<GetAgentFavoriteVIPHotelRp> GetAgentFavoriteVIPHotelAsync(GetAgentCRMBarByKeyRt pRt);
        Task<GetAgentTreeViewRp> GetAgentTreeViewAsync(GetAgentCRMBarByKeyRt pRt);

        Task<GetAgentScheduleRp> GetAgentScheduleAsync(GetAgentCRMBarByKeyRt pRt);

        Task<GetAgentCommentRp> GetAgentCommentAsync(GetAgentCRMBarByKeyRt pRt);

        Task<GetAgentMeetUpRp> GetAgentMeetUpAsync(GetAgentCRMBarByKeyRt pRt);

        Task<GetAgentMeetUpDtlRp> GetAgentMeetUpDtlAsync(GetAgentCRMBarByKeyRt pRt);

        Task<GetAgentMeetUpV2Rp> GetAgentMeetUpV2Async(GetAgentCRMBarByKeyRt pRt);

        Task<GetAgentPreferenceAndInterestRp> GetAgentPreferenceAndInterestAsync(GetAgentCRMBarByKeyRt pRt);

        Task<GetAgentShoppingRecordRp> GetAgentShoppingRecordAsync(GetAgentCRMBarByKeyRt pRt);
        Task<OnlyMsgRp_Base> PostIpad3BoAsync(PostIpad3BORt pRt);

        Task<GetAgentLabelMDRp> GetAgentLabelMDAsync(GetAgentLabelMDRt pRt);

        Task<GetNameCardRp> GetNameCardAsync(GetNameCardRt pRt);
        Task<GetNameCardLstRp> GetNameCardLstAsync(GetNameCardLstRt pRt);
        Task<SetNameCardRp> SetNameCardAsync(SetNameCardRt pRt);

        Task<GetCustomerRemarkRp> GetCustomerRemarkAsync(GetCustomerRemarkRt pRt);

        Task<GetAgentIdentityLstRp> GetAgentIdentityLst(GetAgentIdentityLstRt pRt);
        Task<GetCalendarInfoByDateRp> GetCalendarInfoByDate(GetCalendarInfoByDateRt pRt);

        Task<GetCalendarInfoListRp> GetCalendarInfoList(GetCalendarInfoListRt pRt);

        Task<GetCalendarInfoRp> GetCalendarInfo(GetCalendarInfoRt pRt);
        Task<OnlyMsgRp_Base> SetCalendarInfo(SetCalendarInfoRt pRt);

        Task<GetAgentSummaryPhotoRp> GetAgentSummaryPhoto(GetAgentSummaryPhotoRt pRt);

        GetFunctionSearchPanelRp GetFunctionSearchPanel(GetFunctionSearchPanelRt pRt);

        Task<GetMD_AgentDataAnalysis_BaseRp> GetMD_AgentDataAnalysis_Base(GetMD_AgentDataAnalysis_BaseRt pRt);

        Task<string> GetAgentMobileStatus(string apiName, string pAgentCodeIn);

        Task<GetMDAgentList_MDDRp> GetMDAgentList_MDD(GetMDAgentSearchRt pRt);

        Task<GetMDAgentNewAssignList_MDDRp> GetMDAgentNewAssignList_MDD(GetMDAgentSearchRt pRt);

        Task<GetMDAgentTransferList_MDDRp> GetMDAgentTransferList_MDD(GetMDAgentSearchRt pRt);
        Task<GetAgentTripListByRollInTimeRp> GetAgentTripListByRollInTime(GetAgentTripListByRollInTimeRt pRt);
        Task<GetMDAgentTripList_MonthSchedule_MDDRp> GetMDAgentTripList_MonthSchedule_MDD(GetMDAgentTripList_MonthSchedule_MDDRt pRt);

        Task<GetMDAgentTripList_Month_MDDRp> GetMDAgentTripList_Month_MDD(GetMDAgentTripList_Month_MDDRt pRt);
        Task<GetTeamMemberList_MDDRp> GetTeamMemberList_MDD(GetTeamMemberList_MDDRt pRt);
        Task<GetMDTeamAnalysisRp> GetMDTeamAnalysis(GetMDTeamAnalysisRt pRt);

        Task<GetMDAgentTripDtlList_Month_MDDRp> GetMDAgentTripDtlList_Month_MDD(GetMDAgentTripDtlList_Month_MDDRt pRt);
        Task<GetDocumentLstByRefRIDRp> GetDocumentLstByRefRID(GetDocumentLstByRefRIDRt pRt);

        Task<GetMDBossPhoto_ByAgentCodeInRp> GetMDBossPhoto_ByAgentCodeIn(GetMDBossPhoto_ByAgentCodeInRt pRt);

        Task<SUNCRM_GetAgentScheduleByDateRp> SUNCRM_GetAgentScheduleByDate(SUNCRM_GetAgentScheduleByDateRt pRt);
        GetCheckIVRRp GetCheckIVR(GetCheckIVRRt pRt);

        Task<SUNCRM_GetAgentActivityDateRp> SUNCRM_GetAgentActivityDateAsync(SUNCRM_GetAgentActivityDateRt pRt);
        Task<GetAgentPreferenceAndInterestV2_MasterRp> GetAgentPreferenceAndInterestV2_MasterAsync();
        GetAgentPreferenceAndInterestV2_MasterRp GetAgentPreferenceAndInterestV2_Master();

        Task<GetAgentPreferenceAndInterestV2_DetailsRp> GetAgentPreferenceAndInterestV2_DetailsAsync(GetAgentCRMBarByKeyRt pRt);
        GetAgentPreferenceAndInterestV2_DetailsRp GetAgentPreferenceAndInterestV2_Details(GetAgentCRMBarByKeyRt pRt);

        Task<GetDocumentByGuidRp> GetDocumentByGuidAsync(GetDocumentByGuidRt pRt);

        Task<GetDocumentByGuidRp> GetDocumentByGuidSUNERPAsync(GetDocumentByGuidRt pRt);

        Task<GetMDAgentList_MDD_V2Rp> GetMDAgentList_MDD_V2(GetMDAgentSearchRt pRt);
        Task<GetFollowTeamMember_ByAgentCodeInRp> GetFollowTeamMember_ByAgentCodeIn(GetFollowTeamMember_ByAgentCodeInRt pRt);


        Task<GetIOUDialRp> GetIOUDialAsync(GetByRowIdRt_Base pRt);

        Task<SetIOUDialRp> SetIOUDialAsync(SetIOUDialRt pRt);

        GetSMSHistoryBySMSTypeRp GetSMSHistoryBySMSType(GetSMSHistoryBySMSTypeRt pRt);
        GetAgentAuthTelByAgentCodeInRp GetAgentAuthTelByAgentCodeIn(GetAgentAuthTelByAgentCodeInRt pRt);
        GetSMSTemplateByTemplatePrefixRp GetSMSTemplateByTemplatePrefix(GetSMSTemplateByTemplatePrefixRt pRt);
        Task<GetMD_AgentDataAnalysis_V2_Manage_MeetingRp> GetMD_AgentDataAnalysis_V2_Manage_MeetingAsync(GetMD_AgentDataAnalysis_V2Rt rt);
        Task<GetMD_AgentDataAnalysis_V2_Manage_DinnerRp> GetMD_AgentDataAnalysis_V2_Manage_DinnerAsync(GetMD_AgentDataAnalysis_V2Rt rt);
        Task<GetAgentPointExp_V2Rp> GetAgentPointExp_V2Async(GetAgentPointExp_V2Rt rt);
        GetRollComboRp GetRollCombo(GetRollComboRt pRt);
        Task<GetUsrSMSTel_ByAgentCodeInRp> GetUsrSMSTel_ByAgentCodeInAsync(GetUsrSMSRt pRt);

        Task<SetApiGoogleTranslateRp> SetApiGoogleTranslate(SetApiGoogleTranslateRt pRt);
        GetPreviewPrintOutInfoRp GetPreviewPrintOutInfo(GetPreviewPrintOutInfoRt pRt);

        Task<CallModifyBenefitsRp> CallModifyBenefitsAsync(CallModifyBenefitsRt pRt);

        Task<GetCapitalTran_FreezeSourceRp> GetCapitalTran_FreezeSourceAsync(GetCapitalTran_FreezeSourceRt pRt);

        Task<GetBPlayTranDtl_BaseRp> GetBPlayTranDtl_BaseAsync(GetBPlayTranDtl_BaseRt pRt);

        GetAgentReferrerUCRp GetAgentReferrerUC(GetAgentReferrerUCRt pRt);
        Task<GetAgentReferrerUCRp> GetAgentReferrerUCAsync(GetAgentReferrerUCRt pRt);

        GetUsrSMSTel_CountTelRp GetUsrSMSTel_CountTel(GetUsrSMSTel_CountTelRt pRt);

        Task<GetUsrSMSTel_CountTelRp> GetUsrSMSTel_CountTelAsync(GetUsrSMSTel_CountTelRt pRt);

        #region "SUNERP"


        Task<GetRecentAgentBenefitsListV2Rp> GetRecentAgentBenefitsListV2(GetRecentAgentBenefitsListV2Rt pRt);
        Task<GetDocumentByCategoryDocTypeRp> GetDocumentByCategoryDocTypeAsync(GetDocumentByCategoryDocTypeRt pRt);

        GetDocumentByCategoryDocTypeRp GetDocumentByCategoryDocType(GetDocumentByCategoryDocTypeRt pRt);

        Task<GetDocumentByCategoryTypeRp> GetDocumentByCategoryTypeSUNERPAsync(GetDocumentByCategoryTypeRt pGetDocumentByCategoryTypeRt);

        GetDocumentByCategoryTypeRp GetDocumentByCategoryTypeSUNERP(GetDocumentByCategoryTypeRt pGetDocumentByCategoryTypeRt);

        Task<SetDocumentRp> SetDocumentSUNERPAsync(SetDocumentRt pSetDocumentRt);

        SetDocumentRp SetDocumentSUNERP(SetDocumentRt pSetDocumentRt);

        Task<GetAgentSuggestCompAmountRp> GetSuggestCompAmountAsync(GetSuggestCompAmountRt pRt);

        GetLookUpItemListByTypesRp GetLookUpItemListByTypes(GetLookUpItemListByTypesRt pRt);

        Task<GetAgentBenefitsLstRp> GetAgentBenefitsLst(GetAgentBenefitsLstRt pRt);

        GetBlackListInfoByMatchKeyV2Rp GetBlackListInfoByMatchKeyV2(GetBlackListInfoByMatchKeyV2Rt pRt);

        Task<GetBlackListInfoByMatchKeyV2Rp> GetBlackListInfoByMatchKeyV2Async(GetBlackListInfoByMatchKeyV2Rt pRt);

        Task<GetAgentRelatedOutstandingRp> GetAgentRelatedOutstandingAsync(GetAgentRelatedOutstandingRt pRt);
        Task<GetRecentPitTranDataRp> GetRecentPitTranDataAsync(GetRecentPitTranDataRt pRt);
        GetSMSAgentOutstandingRp GetSMSAgentOutstanding(GetSMSAgentOutstandingRt pRt);
        Task<GetSMSAgentOutstandingRp> GetSMSAgentOutstandingAsync(GetSMSAgentOutstandingRt pRt);
        GetSMSAgentCreditLabelRp GetSMSAgentCreditLabel(GetByAgentCodeIn_Base pRt);
        Task<GetSMSAgentCreditLabelRp> GetSMSAgentCreditLabelAsync(GetByAgentCodeIn_Base pRt);
        string GetIsSkipAgentRelatedOutstandingAuthRight(long pUserRid, string pViewModelCode);

        #endregion  "SUNERP"

        #region "SUNERP Warehouse"
        Task<SUNCRM_GetAgentCalendarRp> SUNCRM_GetAgentCalendarAsync(SUNCRM_GetAgentCalendarRt pRt);

        SUNCRM_GetAgentActivityListRp SUNCRM_GetAgentActivityList(SUNCRM_GetAgentActivityListRt pRt);

        SUNCRM_GetAgentActivityCountRp SUNCRM_GetAgentActivityCount(SUNCRM_GetAgentActivityCountRt pRt);
        #endregion "SUNERP Warehouse"
    }
}
