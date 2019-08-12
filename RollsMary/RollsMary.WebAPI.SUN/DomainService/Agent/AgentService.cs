using System;
using RollsMary.Share.Global.Constants;
using RollsMary.WebAPI.SUN.Models.ApiAgent;

namespace RollsMary.WebAPI.SUN.DomainService.Agent
{
    public class AgentService : IAgentService
    {
        private IAgentRepository _agentRepository;
        private const int MAX_PREVIOUS_MONTHS = 2;
        private const string TRAN_YEARMTH_FORMAT = "yyyyMM";
        private readonly DateTime CURRENT_DATE, MAX_PREVIOUS_DATE;
        public AgentService(IAgentRepository pAgentRepository)
        {
            _agentRepository = pAgentRepository;
            CURRENT_DATE = DateTime.Today;
            MAX_PREVIOUS_DATE = CURRENT_DATE.AddMonths(-MAX_PREVIOUS_MONTHS).AddDays(-CURRENT_DATE.Day + 1);
        }
        public GetAgentAchievementSummary RetrieveAgentAchievementSummary(string pAgentCodeIn)
        {
            var dbResult = _agentRepository.RetrieveAgentAchievementSummary(pAgentCodeIn, "N", string.Empty, 
                pAmtType => (string.Compare(pAmtType, AgentAchievement.ROLLING, true) == 0 || string.Compare(pAmtType, AgentAchievement.WIN_LOSS) == 0),
                CheckTranRecordsDateNotExpireMaxPreviousMonths);
            GetAgentAchievementSummary result = new GetAgentAchievementSummary();
            result.CreatedDate = dbResult.CreatedDate;
            result.TotalCreatedDays = (int)(CURRENT_DATE - result.CreatedDate).TotalDays;
            decimal? totalRollings, totalWinLosses;
            dbResult.LatestMonthsTotal.TryGetValue(AgentAchievement.ROLLING, out totalRollings);
            result.Latest3MonthsTotalRollings = totalRollings ?? 0;
            dbResult.LatestMonthsTotal.TryGetValue(AgentAchievement.WIN_LOSS, out totalWinLosses);
            result.Latest3MonthsTotalWinLosses = totalWinLosses ?? 0;
            return result;
        }

        private bool CheckTranRecordsDateNotExpireMaxPreviousMonths(string pYearMth)
        {
            DateTime date;

            if (DateTime.TryParseExact(pYearMth,
                                       TRAN_YEARMTH_FORMAT,
                                       System.Globalization.CultureInfo.InvariantCulture,
                                       System.Globalization.DateTimeStyles.None,
                                       out date))
            {
                if (date.Date.CompareTo(MAX_PREVIOUS_DATE) >= 0 && date.Date.CompareTo(CURRENT_DATE) <= 0)
                    return true;
            }
            return false;
        }

        public GetAgentCreditSummary RetrieveAgentCreditSummary(string pAgentCodeIn)
        {
            return _agentRepository.RetrieveAgentCreditSummary(pAgentCodeIn);
        }
    }
}