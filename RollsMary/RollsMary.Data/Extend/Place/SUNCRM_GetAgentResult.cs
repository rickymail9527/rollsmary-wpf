using System.Collections.Generic;

namespace RollsMary.Data.DataContext.Place_CRMContext {
    public class SUNCRM_GetAgentResult {
        public List<SUNCRM_GetAgentCodeInResult> CodeIn { get; set; }
        public List<SUNCRM_GetAgentProfileResult> Profile { get; set; }
        public List<SUNCRM_GetAgentFollowResult> Follow { get; set; }
        public List<SUNCRM_GetAgentType_tagsResult> Type_tags { get; set; }
        public List<SUNCRM_GetAgentImageResult> Image { get; set; }
        public List<SUNCRM_GetAgentPerformanceResult> Performance { get; set; }
        public List<SUNCRM_GetAgentPerformance_RollingResult> Performance_Rolling { get; set; }
        public List<SUNCRM_GetAgentCreditResult> Credit { get; set; }
        public List<SUNCRM_GetAgentCredit_tagsResult> Credit_tags { get; set; }
        public List<SUNCRM_GetAgentCheckInResult> CheckIn { get; set; }
        public List<SUNCRM_GetAgentCheckIn_tagsResult> CheckIn_tags { get; set; }
        public List<SUNCRM_GetAgentGamingProductsResult> GamingProducts { get; set; }
        public List<SUNCRM_GetAgentWinLossDtlResult> WinLossDtl { get; set; }
        public List<SUNCRM_GetAgentExpensesResult> Expenses { get; set; }
        public List<SUNCRM_GetAgentLastActivityResult> LastActivity { get; set; }
        public List<SUNCRM_GetAgentCheckinActivitiesResult> CheckinActivities { get; set; }
        public List<SUNCRM_GetAgentCheckinActivitiesDtlResult> CheckinActivitiesDtl { get; set; }

        public List<SUNCRM_GetAgentScheduleByDateResult> Schedule { get; set; }
        public List<SUNCRM_GetAgentActivityDateResult> AgentActivity { get; set; }
        public List<SUNCRM_GetAgentMeetUpV2Result> Meet { get; set; }
        public List<SUNCRM_GetAgentCommentResult> Request { get; set; }
        public List<SUNCRM_GetAgentCommentResult> Complaint { get; set; }

        public List<SUNCRM_GetAgentFavoriteVIPHotelResult> FavoriteVIPHotel { get; set; }
        public List<SUNCRM_GetAgentTreeViewResult> TreeView { get; set; }
        public List<SUNCRM_GetAgentShoppingRecordResult> ShoppingRecord { get; set; }
        public List<SUNCRM_GetAgentPreferenceAndInterestResult> PreferenceAndInterest { get; set; }
        public List<SUNCRM_GetAgentPreferenceAndInterestV2_MasterResult> PreferenceMaster { get; set; }
        public List<SUNCRM_GetAgentPreferenceAndInterestV2_DetailsResult> PreferenceDetail { get; set; }
    }
}
