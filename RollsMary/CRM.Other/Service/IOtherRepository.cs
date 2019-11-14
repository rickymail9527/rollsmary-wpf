using CRM.Other.OtherService;
using RollsMary.Share.Global.Constants;
using System.Threading.Tasks;

namespace CRM.Other.Service {
    public interface IOtherRepository {

        #region 投訴管理
        GetComplaintRp GetComplaint(GetComplaintRt pRt);
        Task<GetComplaintLstRp> GetComplaintLstAsync(GetComplaintLstRt pRt);
        Task<GetComplaintFollowRp> GetComplaintFollowAsync(GetComplaintFollowRt pRt);
        Task<GetComplaintFollowLstRp> GetComplaintFollowLstAsync(GetComplaintFollowLstRt pRt);
        Task<GetComplaintUserLstRp> GetComplaintUserLstAsync(GetComplaintUserLstRt pRt);
        SetComplaintRp SetComplaint(SetComplaintRt pRt, ActionType pType);
        SetComplaintFollowRp SetComplaintFollow(SetComplaintFollowRt pRt, ActionType pType);
        #endregion

        #region 集團意見及需求管理
        Task<GetAdviceLstRp> GetAdviceLstAsync(GetAdviceLstRt pRt);
        Task<GetAdviceRp> GetAdviceAsync(GetAdviceRt pRt);
        SetAdviceRp SetAdvice(SetAdviceRt pRt, ActionType pType);
        GetRptAdviceRp GetRptAdvice(GetRptAdviceRt pRt);

        //SetAdviceFollowRp SetAdviceFollow(SetAdviceFollowRt pRt);
        //GetAdviceFollowRp GetAdviceFollow(GetAdviceFollowRt pRt);
        //GetAdviceFollowLstRp GetAdviceFollowLst(GetAdviceFollowLstRt pRt);
        #endregion
        //#region tasksheet
        //Task<GetTaskSheetRp> GetTaskSheetAsync(GetTaskSheetRt pRt);
        //GetTaskSheetRp GetTaskSheet(GetTaskSheetRt pRt);
        //Task<GetTaskSheetTypeLstRp> GetTaskSheetTypeLstAsync(GetTaskSheetTypeLstRt pRt);
        //GetTaskSheetTypeLstRp GetTaskSheetTypeLst(GetTaskSheetTypeLstRt pRt);
        //#endregion
        #region 積分買賣管理
        Task<GetPointsTradingLstRp> GetPointsTradingLstAsync(GetPointsTradingLstRt pRt);
        GetPointsTradingLstRp GetPointsTradingLst(GetPointsTradingLstRt pRt);
        Task<GetPointsTradingRp> GetPointsTradingAsync(GetPointsTradingRt pRt);
        GetPointsTradingRp GetPointsTrading(GetPointsTradingRt pRt);
        SetPointsTradingRp SetPointsTrading(SetPointsTradingRt pRt, ActionType pType);
        Task<GetPointsTradingRemarksRp> GetPointsTradingRemarksAsync(GetPointsTradingRemarksRt pRt);
        GetPointsTradingRemarksRp GetPointsTradingRemarks(GetPointsTradingRemarksRt pRt);
        Task<GetPointsTradingRemarksLstRp> GetPointsTradingRemarksLstAsync(GetPointsTradingRemarksLstRt pRt);
        GetPointsTradingRemarksLstRp GetPointsTradingRemarksLst(GetPointsTradingRemarksLstRt pRt);
        Task<GetPointsTradingHistoryRp> GetPointsTradingHistoryAsync(GetPointsTradingHistoryRt pRt);
        GetPointsTradingHistoryRp GetPointsTradingHistory(GetPointsTradingHistoryRt pRt);
        Task<GetPointsTradingHistoryLstRp> GetPointsTradingHistoryLstAsync(GetPointsTradingHistoryLstRt pRt);
        GetPointsTradingHistoryLstRp GetPointsTradingHistoryLst(GetPointsTradingHistoryLstRt pRt);
        SetPointsTradingRemarksRp SetPointsTradingRemarks(SetPointsTradingRemarksRt pRt, ActionType pType);
        SetPointsTradingHistoryRp SetPointsTradingHistory(SetPointsTradingHistoryRt pRt, ActionType pType);
        GetRptPointsTradingRp GetRptPointsTrading(GetRptPointsTradingRt pRt);

        #endregion

        #region Process List
        GetProcessLstRp GetProcessLst(GetProcessLstRt pRt);
        #endregion

        #region Complaint
        GetCompByUserRp GetCompByUser(GetCompByUserRt pRt);
        GetCompByUserRidRp GetCompByUserRid(GetCompByUserRidRt pRt);
        GetRptComplaintRp GetRptComplaint(GetRptComplaintRt pRt);
        #endregion

        #region Agent Auth List
        GetAgentAuthList_ByAgentCodeRp GetAgentAuthList_ByAgentCode(GetAgentAuthList_ByAgentCodeRt pRt);
        #endregion

        #region User Maser
        GetUsers_ByDeptRp GetUsers_ByDept(GetUsers_ByDeptRt pRt);
        #endregion
    }
}
