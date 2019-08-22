using RollsMary.WebAPI.SUN.DataContext.SUNCRMDataContext;
using RollsMary.WebAPI.SUN.DomainService.Base;
using RollsMary.WebAPI.SUN.Global;
using RollsMary.WebAPI.SUN.Models.ApiAgent;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Xml;
using System.Xml.Linq;
using RollsMary.WebAPI.SUN.Models.ApiSUNCRM;
using RollsMary.WebAPI.SUN.Models.AutoMapper;
using RollsMary.WebAPI.SUN.DomainService.OptionList;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Global.OptionLst;
using RollsMary.WebAPI.SUN.Models.ApiAgentMD;

namespace RollsMary.WebAPI.SUN.DomainService.Agent
{
    public class AgentRepository : BaseRepository, IAgentRepository
    {

        public GetAgentAchievementSummaryDBResult RetrieveAgentAchievementSummary(string pAgentCodeIn, string pShowSubLevel, string pLocation, Func<string, bool> pLimitedAmtTypeRange, Func<string, bool> pCheckTranRecordsDateNotExpireMaxPreviousMonths)
        {
            Func<SUNCRMDataContext, GetAgentAchievementSummaryDBResult> logic =
                dc =>
                {
                    var agentCreatedDate = dc.GetAgentByCodeIn(pAgentCodeIn).Select(r => r.wCreateDate).FirstOrDefault();
                    if (agentCreatedDate == default(DateTime))
                        throw new Exception("There is not \"active\" agent with the agent code.");
                    else
                    {
                        var latestMonthsTotal = dc.GetRptMDV4WinLossMthDtl(pAgentCodeIn, pShowSubLevel, pLocation)
                        .Where(r => pLimitedAmtTypeRange(r.wAmountType) &&
                        AgentAchievement.SHOW_TYPE_LIST.Contains(r.wShowType) && pCheckTranRecordsDateNotExpireMaxPreviousMonths(r.wYearMth))
                        .GroupBy(r => r.wAmountType).ToDictionary(r => r.Key, r => r.Sum(col => col.wValue));
                        GetAgentAchievementSummaryDBResult result = new GetAgentAchievementSummaryDBResult(agentCreatedDate, latestMonthsTotal);
                        
                        return result;
                    }
                };
            return RetrieveDataFromRollsMary(logic);
        }

        public GetAgentCreditSummary RetrieveAgentCreditSummary(string pAgentCodeIn)
        {
            Func<SUNCRMDataContext, GetAgentCreditSummary> logic =
                dc =>
                {
                    var bAgentExist = dc.GetAgentByCodeIn(pAgentCodeIn).Any();
                    if (!bAgentExist)
                        throw new Exception("There is not \"active\" agent with the agent code.");
                    else
                    {
                        GetAgentCreditSummary result = dc.GetRptMDV4CreditSummary(pAgentCodeIn).Select(r => new GetAgentCreditSummary()
                        {
                            DirectCreditAmt = r.wCreditAmt,
                            TempCreditAmt = r.wCreditPresetAmt,
                            TotalCreditDebitAmt = (r.wSumTTLOutstanding_N ?? 0) + (r.wSumTTLOutstanding_OD ?? 0)
                        }).FirstOrDefault();
                        var loyalityRating = dc.GetEAgentMDInfo(null, pAgentCodeIn, string.Empty, IsNew.N.ToString())
                        .Select(r => LoyaltyRatingOptLst.Options.Where(opt => opt.Key.Equals(r.wLoyaltyRating))
                        .Select(opt => opt.wDescr).FirstOrDefault()).FirstOrDefault();
                        if (result == null && loyalityRating != null)
                            result = new GetAgentCreditSummary();
                        result.LoyalityRating = loyalityRating;
                        return result;
                    }
                };
            return RetrieveDataFromRollsMary(logic);
        }

        public string GetCageCodeInBy(int pCageCompNo)
        {

            Func<SUNCRMDataContext, string> logic =
                dc => dc.GetCageByCompNoLst(pCageCompNo).Select(r => r.wCageCodeIn).FirstOrDefault();
            return RetrieveDataFromRollsMary(logic);
        }
    }
}