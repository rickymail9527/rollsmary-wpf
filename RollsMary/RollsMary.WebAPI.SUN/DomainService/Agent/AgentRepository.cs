using Newtonsoft.Json;
using RollsMary.WebAPI.SUN.DataContext.SUN_SUNERPDataContext;
using RollsMary.WebAPI.SUN.DataContext.SUNCRMDataContext;
using RollsMary.WebAPI.SUN.DomainService.Base;
using RollsMary.WebAPI.SUN.Models.ApiAgent;
using RollsMary.WebAPI.SUN.Models.ApiAgent.Domain;
using RollsMary.WebAPI.SUN.Models.AutoMapper;
using System;
using System.Collections.Generic;
using System.Linq;

namespace RollsMary.WebAPI.SUN.DomainService.Agent {
    public class AgentRepository : BaseRepository, IAgentRepository {
        private IAutoMapper _autoMapper;
        public AgentRepository(IAutoMapper pAutoMapper) {
            _autoMapper = pAutoMapper;
        }

        public GetAgentAchievementSummaryDBResult RetrieveAgentAchievementSummary(string pAgentCodeIn, string pShowSubLevel, string pLocation, string pShowTypes, DateTime pMinYearMthDate, DateTime pMaxYearMthDate, string pAmountTypes) {
            Func<SUNCRMDataContext, GetAgentAchievementSummaryDBResult> logic =
                dc => {
                    var agentCreatedDate = dc.GetAgentByCodeIn(pAgentCodeIn).Select(r => r.wCreateDate).FirstOrDefault();
                    if (agentCreatedDate == default(DateTime))
                        throw new Exception("There is not \"active\" agent with the agent code.");
                    else {
                        var latestMonthsTotal = dc.SUN_GetAgentAchievementSummary(pAgentCodeIn, pShowSubLevel, pLocation, pShowTypes, pMinYearMthDate, pMaxYearMthDate, pAmountTypes)
                        .GroupBy(r => r.wAmountType).ToDictionary(r => r.Key, r => r.Sum(col => col.wValue));
                        GetAgentAchievementSummaryDBResult result = new GetAgentAchievementSummaryDBResult(agentCreatedDate, latestMonthsTotal);

                        return result;
                    }
                };
            return RetrieveDataFromRollsMary(logic);
        }

        public GetAgentCreditSummary RetrieveAgentCreditSummary(string pAgentCodeIn) {
            Func<SUNCRMDataContext, GetAgentCreditSummary> logic =
                dc => {
                    var bAgentExist = dc.GetAgentByCodeIn(pAgentCodeIn).Any();
                    if (!bAgentExist)
                        throw new Exception("There is not \"active\" agent with the agent code.");
                    else {
                        GetAgentCreditSummary result = dc.GetRptMDV4CreditSummary(pAgentCodeIn, "Y").Select(r => new GetAgentCreditSummary() {
                            DirectCreditAmt = r.wCreditAmt,
                            TempCreditAmt = r.wCreditPresetAmt,
                            TotalCreditDebitAmt = (r.wSumTTLOutstanding_N ?? 0) + (r.wSumTTLOutstanding_OD ?? 0),
                            TotalOverdueAmt = r.wOverdueAmt
                        }).FirstOrDefault();
                        return result;
                    }
                };
            return RetrieveDataFromRollsMary(logic);
        }

        public string GetCageCodeInBy(int pCageCompNo) {

            Func<SUNCRMDataContext, string> logic =
                dc => dc.GetCageByCompNoLst(pCageCompNo).Select(r => r.wCageCodeIn).FirstOrDefault();
            return RetrieveDataFromRollsMary(logic);
        }

        public GetAgentOtherContactsListRp RetrieveAgentOtherContactsList(string pAgentCodeIn) {
            Func<SUN_SUNERPDataContext, GetAgentOtherContactsListRp> logic =
                dc => {
                    GetAgentOtherContactsListRp rp = new GetAgentOtherContactsListRp();
                    rp.Result = _autoMapper.Mapper.Map<IEnumerable<GetAgentOtherContactsListResult>, IEnumerable<GetAgentOtherContactsRp>>(dc.GetAgentOtherContactsList(pAgentCodeIn)).ToList();
                    rp.wSuccess = true;
                    rp.RecordCount = rp.Result.Count();
                    return rp;
                };
            return RetrieveDataFromSUNERP(logic);
        }

        public SetAgentOtherContactsRp SetAgentOtherContacts(List<SetAgentOtherContactsInput> pRequestList, int pMainCompNo, long? pUpdBy) {

            Func<SUN_SUNERPDataContext, SetAgentOtherContactsRp> logic =
                dc => {
                    int? errCode = null;
                    string errMsg = null;
                    SetAgentOtherContactsRp rp = new SetAgentOtherContactsRp();
                    var result = dc.SetAgentOtherContacts(JsonConvert.SerializeObject(pRequestList), pMainCompNo, pUpdBy, 0, ref errCode, ref errMsg).FirstOrDefault();
                    rp.wCode = errCode.GetValueOrDefault();
                    rp.wSuccess = !(errCode > 0);
                    rp.wMessage = errMsg;
                    rp.RecordCount = !rp.wSuccess ? 0 : result?.AffectedRecordCount ?? 0;
                    return rp;
                };
            return WriteDataToSUNERP(logic);
        }
    }
}