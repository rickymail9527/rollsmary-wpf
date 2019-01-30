using RollsMary.Data.RequestModels.CreditControl;
using RollsMary.Wcf.Behaviors;
using RollsMary.Wcf.ResponseModels.CreditControl;
using System.ServiceModel;
using System.ServiceModel.Web;

namespace RollsMary.Wcf.Interfaces {

    [ServiceContract]
    public interface ICreditControlService {

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCreditControlAgentList")]
        GetCreditControlAgentListRp GetCreditControlAgentList(GetCreditControlAgentListRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCreditControlAgentListV2")]
        GetCreditControlAgentListV2Rp GetCreditControlAgentListV2(GetCreditControlAgentListV2Rt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCreditControlAgentContactHistory")]
        GetCreditControlAgentContactHistoryRp GetCreditControlAgentContactHistory(GetCreditControlAgentContactHistoryRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCreditControlAgentContactHistoryV2")]
        GetCreditControlAgentContactHistoryV2Rp GetCreditControlAgentContactHistoryV2(GetCreditControlAgentContactHistoryV2Rt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCreditControlAgentContactPerson")]
        GetCreditControlAgentContactPersonRp GetCreditControlAgentContactPerson(GetCreditControlAgentContactPersonRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCreditControlAgentDocument")]
        GetCreditControlAgentDocumentRp GetCreditControlAgentDocument(GetCreditControlAgentDocumentRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCreditControlAgentIOUOutstanding")]
        GetCreditControlAgentIOUOutstandingRp GetCreditControlAgentIOUOutstanding(GetCreditControlAgentIOUOutstandingRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCreditControlContact_ByRowID")]
        GetCreditControlContact_ByRowIDRp GetCreditControlContact_ByRowID(RollsMary.Data.RequestModels.GetByRowIdRt pRt);
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCreditcontrolAgentContactByAgentCodeIn")]
        GetCreditControlContact_ByAgentCodeInRp GetCreditControlContact_ByAgentCodeIn(GetCreditControlContact_ByAgentCodeInRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCreditControl_AgentCredit")]
        GetCreditControl_AgentCreditRp GetCreditControl_AgentCredit(GetCreditControl_AgentCreditRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCreditControlAgentIOUReturn")]
        GetCreditControlAgentIOUReturnRp GetCreditControlAgentIOUReturn(GetCreditControlAgentIOUOutstandingRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCreditControlBookmark")]
        GetCreditControlBookmarkRp GetCreditControlBookmark(GetCreditControlBookmarkRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCreditControlAgentStore")]
        GetCreditControlAgentStoreRp GetCreditControlAgentStore(GetCreditControlAgentIOUOutstandingRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCreditControlAgent_Penalty")]
        GetCreditControlAgent_PenaltyRp GetCreditControlAgent_Penalty(GetCreditControlAgent_PenaltyRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCreditControl_Freeze")]
        GetCreditControl_FreezeRp GetCreditControl_Freeze(GetCreditControl_FreezeRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCreditControl_FreezeV2")]
        GetCreditControl_FreezeV2Rp GetCreditControl_FreezeV2(GetCreditControl_FreezeRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCreditControl_FreezeDtl")]
        GetCreditControl_FreezeDtlRp GetCreditControl_FreezeDtl(GetCreditControl_FreezeDtlRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCreditControlAssess")]
        GetCreditControlAssessRp GetCreditControlAssess(GetCreditControlAssessRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCreditControlAssessV2")]
        GetCreditControlAssessV2Rp GetCreditControlAssessV2(GetCreditControlAssessV2Rt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCreditControlAgent")]
        GetCreditControlAgentRp GetCreditControlAgent(GetCreditControlAgentRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCreditControl_AgentAuth")]
        GetCreditControl_AgentAuthRp GetCreditControl_AgentAuth(GetCreditControl_AgentAuthRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCreditControl_CapitalTran_Dtl")]
        GetCreditControl_CapitalTran_DtlRp GetCreditControl_CapitalTran_Dtl(GetCreditControl_CapitalTran_DtlRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCreditControl_ChipTran_Dtl")]
        GetCreditControl_ChipTran_DtlRp GetCreditControl_ChipTran_Dtl(GetCreditControl_ChipTran_DtlRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCreditControl_BAmountByCurrCode")]
        GetCreditControl_BAmountByCurrCodeRp GetCreditControl_BAmountByCurrCode(GetCreditControl_BAmountByCurrCodeRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCreditControl_AmountByCurrCode")]
        GetCreditControl_AmountByCurrCodeRp GetCreditControl_AmountByCurrCode(GetCreditControl_AmountByCurrCodeRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCreditControl_HoldChipAmtByCurrCode")]
        GetCreditControl_HoldChipAmtByCurrCodeRp GetCreditControl_HoldChipAmtByCurrCode(GetCreditControl_HoldChipAmtByCurrCodeRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetChipTran")]
        GetChipTranRp GetChipTran(GetChipTranRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCreditControl_CommDtl")]
        GetCreditControl_CommDtlRp GetCreditControl_CommDtl(GetCreditControl_CommDtlRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCreditControlAgent_UpLvl")]
        GetCreditControlAgent_UpLvlRp GetCreditControlAgent_UpLvl(GetCreditControlAgent_UpLvlRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCreditControlAgent_UpLvl_AgentLevel")]
        GetCreditControlAgent_UpLvl_AgentLevelRp GetCreditControlAgent_UpLvl_AgentLevel(GetCreditControlAgent_UpLvl_AgentLevelRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCreditControlAgent_UpLvl_Dtl")]
        GetCreditControlAgent_UpLvl_DtlRp GetCreditControlAgent_UpLvl_Dtl(GetCreditControlAgent_UpLvl_DtlRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCreditControlAssess_ByRowID")]
        GetCreditControlAssess_ByRowIDRp GetCreditControlAssess_ByRowID(RollsMary.Data.RequestModels.GetByRowIdRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetMonthlyInterest")]
        GetMonthlyInterestRp GetMonthlyInterest(GetMonthlyInterestRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCreditControlAgentRolling")]
        GetCreditControlAgentRollingRp GetCreditControlAgentRolling(GetCreditControlAgentRollingRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCreditControlMarkerDtl")]
        GetCreditControlMarkerDtlRp GetCreditControlMarkerDtl(GetCreditControlMarkerDtlRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCreditControlMarkerSummary")]
        GetCreditControlMarkerSummaryRp GetCreditControlMarkerSummary(GetCreditControlMarkerSummaryRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCreditControlMarkerSummaryDtl")]
        GetCreditControlMarkerSummaryDtlRp GetCreditControlMarkerSummaryDtl(GetCreditControlMarkerSummaryDtlRt pRt);


        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCreditControlMarkerReturnProportionChart")]
        GetCreditControlMarkerReturnProportionChartRp GetCreditControlMarkerReturnProportionChart(GetCreditControlMarkerReturnProportionChartRt pRt);


        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCreditControlMarkerReturnExpireDtlProportionChart")]
        GetCreditControlMarkerReturnExpireDtlProportionChartRp GetCreditControlMarkerReturnExpireDtlProportionChart(GetCreditControlMarkerReturnExpireDtlProportionChartRt pRt);


        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCreditControlMarkerReturnChart")]
        GetCreditControlMarkerReturnChartRp GetCreditControlMarkerReturnChart(GetCreditControlMarkerReturnChartRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCreditControl_AllIOUTrace")]
        GetCreditControl_AllIOUTraceRp GetCreditControl_AllIOUTrace(GetCreditControl_AllIOUTraceRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCreditControlCustWinLossTranList")]
        GetCreditControlCustWinLossTranListRp GetCreditControlCustWinLossTranList(GetCreditControlCustWinLossTranListRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCreditControlNotice_ByAgentCodeIn")]
        GetCreditControlNotice_ByAgentCodeInRp GetCreditControlNotice_ByAgentCodeIn(GetCreditControlNotice_ByAgentCodeInRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCreditControlPenaltyProblem_ByAgentCodeIn")]
        GetCreditControlPenaltyProblem_ByAgentCodeInRp GetCreditControlPenaltyProblem_ByAgentCodeIn(GetCreditControlPenaltyProblem_ByAgentCodeInRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCreditControlTmpCredit_ByAgentCodeIn")]
        GetCreditControlTmpCredit_ByAgentCodeInRp GetCreditControlTmpCredit_ByAgentCodeIn(GetCreditControlTmpCredit_ByAgentCodeInRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCreditControlNotice_ByRowID")]
        GetCreditControlNotice_ByRowIDRp GetCreditControlNotice_ByRowID(RollsMary.Data.RequestModels.GetByRowIdRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCreditControlPenaltyProblem_ByRowID")]
        GetCreditControlPenaltyProblem_ByRowIDRp GetCreditControlPenaltyProblem_ByRowID(RollsMary.Data.RequestModels.GetByRowIdRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCreditControlTmpCredit_ByRowID")]
        GetCreditControlTmpCredit_ByRowIDRp GetCreditControlTmpCredit_ByRowID(RollsMary.Data.RequestModels.GetByRowIdRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCreditControlNoticeData")]
        GetCreditControlNoticeDataRp GetCreditControlNoticeData(GetCreditControlNoticeDataRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCreditControlLabelDisplay_ByAgentCodeIn")]
        GetCreditControlLabelDisplay_ByAgentCodeInRp GetCreditControlLabelDisplay_ByAgentCodeIn(GetCreditControlLabelDisplay_ByAgentCodeInRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCreditControlRollingChart")]
        GetCreditControlRollingChartRp GetCreditControlRollingChart(GetCreditControlRollingChartRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCreditControlAppointmentAnalysis")]
        GetCreditControlAppointmentAnalysisRp GetCreditControlAppointmentAnalysis(GetCreditControlAppointmentAnalysisRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCreditControlAppointmentAnalysisList")]
        GetCreditControlAppointmentAnalysisListRp GetCreditControlAppointmentAnalysisList(GetCreditControlAppointmentAnalysisListRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCreditControlContactChart")]
        GetCreditControlContactChartRp GetCreditControlContactChart(GetCreditControlContactChartRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCreditControlContactNoContactLst")]
        GetCreditControlContactNoContactLstRp GetCreditControlContactNoContactLst(GetCreditControlContactNoContactLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCurrListByDate")]
        GetCurrListByDateRp GetCurrListByDate();

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCreditControlMarkerSum")]
        GetCreditControlMarkerSumRp GetCreditControlMarkerSum();

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCreditControlMarkerAnalysis")]
        GetCreditControlMarkerAnalysisRp GetCreditControlMarkerAnalysis(GetCreditControlMarkerAnalysisRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCreditControlMarkerAnalysisChart")]
        GetCreditControlMarkerAnalysisChartRp GetCreditControlMarkerAnalysisChart(GetCreditControlMarkerAnalysisChartRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCreditControl_MthInterestByComp")]
        GetCreditControl_MthInterestByCompRp GetCreditControl_MthInterestByComp(GetCreditControl_MthInterestByCompRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCreditControl_AgentSummary")]
        GetCreditControl_AgentSummaryRp GetCreditControl_AgentSummary(GetCreditControl_AgentSummaryRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCreditControlCapital")]
        GetCreditControlCapitalRp GetCreditControlCapital(GetCreditControlCapitalRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCapitalTranDtl_ByComp")]
        GetCapitalTranDtl_ByCompRp GetCapitalTranDtl_ByComp(GetCapitalTranDtl_ByCompRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCreditControlOverCreditMarker")]
        GetCreditControlOverCreditMarkerRp GetCreditControlOverCreditMarker(GetCreditControlOverCreditMarkerRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCreditControlMaxCreditMarker")]
        GetCreditControlMaxCreditMarkerRp GetCreditControlMaxCreditMarker(GetCreditControlMaxCreditMarkerRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentCredit_AgentCodeIn")]
        GetAgentCredit_AgentCodeInRp GetAgentCredit_AgentCodeIn(GetAgentCredit_AgentCodeInRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetCreditControlContact")]
        SetCreditControlContactRp SetCreditControlContact(SetCreditControlContactRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetCreditControlDoc")]
        SetCreditControlDocRp SetCreditControlDoc(RollsMary.Data.RequestModels.SetCreditControlDocRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetCreditControlBookmark")]
        SetCreditControlBookmarkRp SetCreditControlBookmark(SetCreditControlBookmarkRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetCreditControlAssess")]
        SetCreditControlAssessRp SetCreditControlAssess(SetCreditControlAssessRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetCreditControlNotice")]
        SetCreditControlNoticeRp SetCreditControlNotice(SetCreditControlNoticeRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetCreditControlPenaltyProblem")]
        SetCreditControlPenaltyProblemRp SetCreditControlPenaltyProblem(SetCreditControlPenaltyProblemRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetCreditControlTmpCredit")]
        SetCreditControlTmpCreditRp SetCreditControlTmpCredit(SetCreditControlTmpCreditRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCreditControlAgentListByFilterSet")]
        GetCreditControlAgentListByFilterSetRp GetCreditControlAgentListByFilterSet(GetCreditControlAgentListByFilterSetRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCreditControlFilterSet")]
        GetCreditControlFilterSetRp GetCreditControlFilterSet(GetCreditControlFilterSetRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCreditControlCreditSum")]
        GetCreditControlCreditSumRp GetCreditControlCreditSum(GetCreditControlCreditSumRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentCapital")]
        GetAgentCapitalRp GetAgentCapital(GetAgentCapitalRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentSummary_MthInterestByComp")]
        GetAgentSummary_MthInterestByCompRp GetAgentSummary_MthInterestByComp(GetAgentSummary_MthInterestByCompRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentCredit_AgentSummary")]
        GetAgentCredit_AgentSummaryRp GetAgentCredit_AgentSummary(GetAgentCapitalRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentFollowGroupDetail")]
        GetAgentFollowGroupDetailRp GetAgentFollowGroupDetail(RollsMary.Data.RequestModels.GetByAgentCodeIn pRt);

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
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentSummary_CapitalTran_Dtl")]
        GetAgentSummary_CapitalTran_DtlRp GetAgentSummary_CapitalTran_Dtl(GetAgentSummary_CapitalTran_DtlRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetDocumentByRefRid")]
        GetDocumentByRefRidRp GetDocumentByRefRid(GetDocumentByRefRidRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCreditControlAppointment")]
        GetCreditControlAppointmentRp GetCreditControlAppointment(GetCreditControlAppointmentRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetCreditControlAppointment")]
        SetCreditControlAppointmentRp SetCreditControlAppointment(SetCreditControlAppointmentRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCreditControlAppointment_ByRowID")]
        GetCreditControlAppointment_ByRowIDRp GetCreditControlAppointment_ByRowID(Data.RequestModels.GetByRowIdRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetLyncsonReport")]
        GetLyncsonReportRp GetLyncsonReport(Data.RequestModels.CreditControl.GetLyncsonReportRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetLyncsonReportLst")]
        GetLyncsonReportLstRp GetLyncsonReportLst(GetLyncsonReportLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetLyncsonReport")]
        SetLyncsonReportRp SetLyncsonReport(SetLyncsonReportRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/ActionLyncsonReport")]
        ActionLyncsonReportRp ActionLyncsonReport(ActionLyncsonReportRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetBFTranOutstanding_ByAgentCodeIn")]
        GetBFTranOutstanding_ByAgentCodeInRp GetBFTranOutstanding_ByAgentCodeIn(GetBFTranOutstanding_ByAgentCodeInRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentFollow")]
        GetAgentFollowRp GetAgentFollow(GetAgentFollowRt pRt);


        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCreditControlAgentFollow")]
        GetCreditControlAgentFollowRp GetCreditControlAgentFollow(GetCreditControlAgentFollowRt pRt);


        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetTeamMemberList_CreditControl")]
        GetTeamMemberList_CreditControlRp GetTeamMemberList_CreditControl(GetTeamMemberList_CreditControlRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentFollowDtl_ByAgentCodeIn")]
        GetAgentFollowDtl_ByAgentCodeInRp GetAgentFollowDtl_ByAgentCodeIn(GetAgentFollowDtl_ByAgentCodeInRt pRt);


        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCreditControlAgentFollowDtl_ByAgentCodeIn")]
        GetCreditControlAgentFollowDtl_ByAgentCodeInRp GetCreditControlAgentFollowDtl_ByAgentCodeIn(GetCreditControlAgentFollowDtl_ByAgentCodeInRt pRt);
    }
}
