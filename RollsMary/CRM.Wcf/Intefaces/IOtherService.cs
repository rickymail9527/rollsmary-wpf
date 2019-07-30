using CRM.Data.RequestModels.Other;
using CRM.Wcf.Behaviors;
using CRM.Wcf.ResponseModels.Other;
using RollsMary.Share.Global.Constants;
using System.ServiceModel;
using System.ServiceModel.Web;

namespace CRM.Wcf.Interfaces {
    // NOTE: You can use the "Rename" command on the "Refactor" menu to change the interface name "IOtherService" in both code and config file together.
    [ServiceContract]
    public interface IOtherService {

        #region CasinoCard
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCasinoCard")]
        GetCasinoCardRp GetCasinoCard(GetCasinoCardRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetCasinoCard")]
        SetCasinoCardRp SetCasinoCard(SetCasinoCardRt pRt, ActionType type);

        #endregion

        #region 戶口跟進組別管理

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentFollowUp")]
        GetAgentFollowUpRp GetAgentFollowUp(GetAgentFollowUpRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentFollowUpDtl")]
        GetAgentFollowUpDtlRp GetAgentFollowUpDtl(GetAgentFollowUpDtlRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentFollowUpTeamMemberList")]
        GetAgentFollowUpTeamMemberListRp GetAgentFollowUpTeamMemberList(GetAgentFollowUpTeamMemberListRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetAgentFollowUp")]
        SetAgentFollowUpRp SetAgentFollowUp(SetAgentFollowUpRt pRt, ActionType type);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetAgentFollowUpDtl")]
        SetAgentFollowUpDtlRp SetAgentFollowUpDtl(SetAgentFollowUpDtlRt pRt, ActionType type);
        #endregion

        #region 投訴管理
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetComplaint")]
        GetComplaintRp GetComplaint(GetComplaintRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetComplaintLst")]
        GetComplaintLstRp GetComplaintLst(GetComplaintLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetComplaintFollow")]
        GetComplaintFollowRp GetComplaintFollow(GetComplaintFollowRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetComplaintFollowLst")]
        GetComplaintFollowLstRp GetComplaintFollowLst(GetComplaintFollowLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetComplaintUserLst")]
        GetComplaintUserLstRp GetComplaintUserLst(GetComplaintUserLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetComplaint")]
        SetComplaintRp SetComplaint(SetComplaintRt pRt, ActionType type);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetComplaintFollow")]
        SetComplaintFollowRp SetComplaintFollow(SetComplaintFollowRt pRt, ActionType type);

        #endregion

        #region 集團意見及需求管理
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAdviceLst")]
        GetAdviceLstRp GetAdviceLst(GetAdviceLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAdvice")]
        GetAdviceRp GetAdvice(GetAdviceRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetAdvice")]
        SetAdviceRp SetAdvice(SetAdviceRt pRt, ActionType type);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetRptAdvice")]
        GetRptAdviceRp GetRptAdvice(GetRptAdviceRt pRt);

        //[OperationInspectorBehavior]
        //[OperationContract]
        //[WebInvoke(Method = "POST", UriTemplate = "/SetAdviceFollow")]
        //SetAdviceFollowRp SetAdviceFollow(SetAdviceFollowRt pRt);

        //[OperationInspectorBehavior]
        //[OperationContract]
        //[WebInvoke(Method = "POST", UriTemplate = "/GetAdviceFollow")]
        //GetAdviceFollowRp GetAdviceFollow(GetAdviceFollowRt pRt);

        //[OperationInspectorBehavior]
        //[OperationContract]
        //[WebInvoke(Method = "POST", UriTemplate = "/GetAdviceFollowLst")]
        //GetAdviceFollowLstRp GetAdviceFollowLst(GetAdviceFollowLstRt pRt);
        #endregion

        #region 積分買賣管理
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetPointsTradingLst")]
        GetPointsTradingLstRp GetPointsTradingLst(GetPointsTradingLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetPointsTrading")]
        GetPointsTradingRp GetPointsTrading(GetPointsTradingRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetPointsTrading")]
        SetPointsTradingRp SetPointsTrading(SetPointsTradingRt pRt, ActionType type);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetPointsTradingRemarks")]
        GetPointsTradingRemarksRp GetPointsTradingRemarks(GetPointsTradingRemarksRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetPointsTradingRemarksLst")]
        GetPointsTradingRemarksLstRp GetPointsTradingRemarksLst(GetPointsTradingRemarksLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetPointsTradingHistory")]
        GetPointsTradingHistoryRp GetPointsTradingHistory(GetPointsTradingHistoryRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetPointsTradingHistoryLst")]
        GetPointsTradingHistoryLstRp GetPointsTradingHistoryLst(GetPointsTradingHistoryLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetPointsTradingRemarks")]
        SetPointsTradingRemarksRp SetPointsTradingRemarks(SetPointsTradingRemarksRt pRt, ActionType type);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetPointsTradingHistory")]
        SetPointsTradingHistoryRp SetPointsTradingHistory(SetPointsTradingHistoryRt pRt, ActionType type);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetRptPointsTrading")]
        GetRptPointsTradingRp GetRptPointsTrading(GetRptPointsTradingRt pRt);

        #endregion

        #region Process List
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetProcessLst")]
        GetProcessLstRp GetProcessLst(GetProcessLstRt pRt);
        #endregion

        #region Complaint
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCompByUser")]
        GetCompByUserRp GetCompByUser(GetCompByUserRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCompByUserRid")]
        GetCompByUserRidRp GetCompByUserRid(GetCompByUserRidRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetRptComplaint")]
        GetRptComplaintRp GetRptComplaint(GetRptComplaintRt pRt);
        #endregion

        #region Agent Auth list
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentAuthList_ByAgentCode")]
        GetAgentAuthList_ByAgentCodeRp GetAgentAuthList_ByAgentCode(GetAgentAuthList_ByAgentCodeRt pRt);
        #endregion

        #region User Master
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetUsers_ByDept")]
        GetUsers_ByDeptRp GetUsers_ByDept(GetUsers_ByDeptRt pRt);
        #endregion
    }
}
