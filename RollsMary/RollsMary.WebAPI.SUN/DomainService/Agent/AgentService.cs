using RollsMary.Data.Infos.Base;
using RollsMary.Share.Global.Constants;
using RollsMary.WebAPI.SUN.DomainService.AgentMD;
using RollsMary.WebAPI.SUN.DomainService.OptionList;
using RollsMary.WebAPI.SUN.DomainService.RollsMaryDoc;
using RollsMary.WebAPI.SUN.Models.ApiAgent;
using RollsMary.WebAPI.SUN.Models.ApiAgent.Domain;
using RollsMary.WebAPI.SUN.Models.ApiGeneral;
using System;
using System.Collections.Generic;
using System.Linq;

namespace RollsMary.WebAPI.SUN.DomainService.Agent {
    public class AgentService : IAgentService {
        private IAgentRepository _agentRepository;
        private IAgentMDRepository _agentMDRepository;
        private const int MAX_PREVIOUS_MONTHS = 2;
        private const string TRAN_YEARMTH_FORMAT = "yyyyMM";
        private readonly DateTime CURRENT_DATE, MAX_PREVIOUS_DATE;
        private readonly BaseInfo _documentRepository;
        private readonly IDocumentRepository _ownDocRepository;
        private readonly ICountryOptionRepository _countryOptionRepository;

        public AgentService(IAgentRepository pAgentRepository, IAgentMDRepository pAgentMDRepository, BaseInfo pDocumentRepository, IDocumentRepository pOwnDocRepository, ICountryOptionRepository pCountryOptionRepository) {
            _agentRepository = pAgentRepository;
            _agentMDRepository = pAgentMDRepository;
            CURRENT_DATE = DateTime.Today;
            MAX_PREVIOUS_DATE = CURRENT_DATE.AddMonths(-MAX_PREVIOUS_MONTHS).AddDays(-CURRENT_DATE.Day + 1);
            _documentRepository = pDocumentRepository;
            _ownDocRepository = pOwnDocRepository;
            _countryOptionRepository = pCountryOptionRepository;
        }
        public GetAgentAchievementSummary RetrieveAgentAchievementSummary(string pAgentCodeIn) {
            var dbResult = _agentRepository.RetrieveAgentAchievementSummary(pAgentCodeIn, "N", string.Empty,
                $"|{string.Join("|", AgentAchievement.SHOW_TYPE_LIST)}|",
                MAX_PREVIOUS_DATE, CURRENT_DATE,
                $"|{string.Join("|", AgentAchievement.AMOUNT_TYPE_LIST)}|");
            GetAgentAchievementSummary result = new GetAgentAchievementSummary();
            result.CreatedDate = dbResult.CreatedDate;
            result.TotalCreatedDays = (int)(CURRENT_DATE - result.CreatedDate).TotalDays;
            decimal? totalRollings, totalPokerRollings, totalWinLosses;
            dbResult.LatestMonthsTotal.TryGetValue(AgentAchievement.ROLLING, out totalRollings);
            result.Latest3MonthsTotalRollings = totalRollings ?? 0;
            dbResult.LatestMonthsTotal.TryGetValue(AgentAchievement.POKER_ROLLING, out totalPokerRollings);
            result.Latest3MonthsPokerTotalRollings = totalPokerRollings ?? 0;
            dbResult.LatestMonthsTotal.TryGetValue(AgentAchievement.WIN_LOSS, out totalWinLosses);
            result.Latest3MonthsTotalWinLosses = totalWinLosses ?? 0;
            return result;
        }

        public GetAgentCreditSummary RetrieveAgentCreditSummary(string pAgentCodeIn) {
            var result = _agentRepository.RetrieveAgentCreditSummary(pAgentCodeIn);
            var agentMDInfo = _agentMDRepository.RetrieveEAgentMDInfo(pAgentCodeIn, string.Empty, IsNew.N.ToString());
            if (agentMDInfo?.Result?.LoyaltyRating != null) {
                var repo = new LookupOptionRepository();
                var loyaltyRatingOptionList = repo.GenerateOptions($"|{LookupType.LOYALITYRATING_ALL}|");
                var loyaltyRating = loyaltyRatingOptionList.Where(opt => opt.Key.Equals(agentMDInfo.Result.LoyaltyRating))
                .Select(opt => opt.Desc).FirstOrDefault();
                if (result == null && loyaltyRating != null) {
                    result = new GetAgentCreditSummary();
                }
                result.LoyalityRating = loyaltyRating;
            }
            return result;
        }

        public Tuple<int, List<GetDocumentByCategoryTypeRp>> RetrieveEAgentDocumentList(long pAgentRowID, string[] pTypeList, int pPage, int pPageSize) {
            return _ownDocRepository.GetDocumentByCategoryAndTypes(pAgentRowID, ConstantString.DOCUMENT_CAT_AGENTMD, pTypeList == null ? CreditApplicationDocumentType.TYPE_LIST : pTypeList, new DocumentStatus[1] { DocumentStatus.ACTIVE }, pPage, pPageSize);
        }

        public GetAgentOtherContactsListRp RetrieveAgentOtherContactsList(string pAgentCodeIn) {
            return _agentRepository.RetrieveAgentOtherContactsList(pAgentCodeIn);
        }

        public SetAgentOtherContactsRp SetAgentOtherContacts(string pAgentCodeIn, SetAgentOtherContacts[] pAgentOtherContactsList, long pUpdBy) {
            if (pAgentOtherContactsList != null && pAgentOtherContactsList.Any()) {
                var countryDialOptionList = _countryOptionRepository.RetrieveCountryList();
                SetAgentOtherContactsInput contactRequest;
                List<SetAgentOtherContactsInput> requestList = new List<SetAgentOtherContactsInput>();
                foreach (var contact in pAgentOtherContactsList) {
                    if (!string.IsNullOrEmpty(contact.CountryCode)) {
                        contactRequest = countryDialOptionList.Where(r => r.CountryCode.Equals(contact.CountryCode))
                                             .Select(r => new SetAgentOtherContactsInput() {
                                                 RowID = contact.RowID,
                                                 AgentCodeIn = pAgentCodeIn,
                                                 FullName = contact.FullName,
                                                 DialCode = r.DialCode?.ToString(),
                                                 Tel = contact.Tel,
                                                 CountryCode = r.CountryCode,
                                                 Relation = contact.Relation,
                                                 RecordStatus = (char)contact.RecordStatus
                                             }).FirstOrDefault();
                        if (contactRequest != null) {
                            requestList.Add(contactRequest);
                        }
                    }
                }
                if (requestList.Any())
                    return _agentRepository.SetAgentOtherContacts(requestList, ConstantString.MOBILE_MAIN_COMPNO, pUpdBy);
            }
            return null;
        }
    }
}