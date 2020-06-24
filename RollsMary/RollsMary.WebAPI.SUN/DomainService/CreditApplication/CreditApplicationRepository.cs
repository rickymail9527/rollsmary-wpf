using RollsMary.WebAPI.SUN.DataContext.SUN_SUNERPDataContext;
using RollsMary.WebAPI.SUN.DomainService.AgentApplication;
using RollsMary.WebAPI.SUN.DomainService.Base;
using RollsMary.WebAPI.SUN.Models.ApiCreditApplication;
using RollsMary.WebAPI.SUN.Models.AutoMapper;
using System;
using System.Linq;
using static RollsMary.Share.Global.Constants.AgentApplication;

namespace RollsMary.WebAPI.SUN.DomainService.CreditApplication {
    public class CreditApplicationRepository : BaseRepository, ICreditApplicationRepository {
        private IAutoMapper _autoMapper;
        private IAgentApplicationRepository _agentApplicationRepository;
        public CreditApplicationRepository(IAutoMapper pAutoMapper, IAgentApplicationRepository pAgentApplicationRepository) {
            _autoMapper = pAutoMapper;
            _agentApplicationRepository = pAgentApplicationRepository;
        }
        public GetCreditApplicationResultRp RetrieveCreditApplicationBy(long pRowID, long pUserID) {
            Func<SUN_SUNERPDataContext, GetCreditApplicationResultRp> logic =
                dc => _autoMapper.Mapper.Map<SUN_GetCreditApplicationResult, GetCreditApplicationResultRp>(dc.SUN_GetCreditApplication(pRowID, pUserID).FirstOrDefault());
            return RetrieveDataFromSUNERP(logic);
        }

        public GetCreditApplicationPreloadDataResultRp RetrieveCreditApplicationPreloadDataBy(string pAgentCodeIn, SubRecType pSubRecType, string pSubType, string pCurrCode) {
            Func<SUN_SUNERPDataContext, GetCreditApplicationPreloadDataResultRp> logic =
                dc => _autoMapper.Mapper.Map<SUN_GetCreditApplicationPreloadDataResult, GetCreditApplicationPreloadDataResultRp>(dc.SUN_GetCreditApplicationPreloadData(pAgentCodeIn, pSubRecType.ToString(), pSubType, pCurrCode).FirstOrDefault());
            return RetrieveDataFromSUNERP(logic);
        }

        public GetAgentLatestCreditApplicationResultRp RetrieveAgentLatestCreditApplicationBy(string pAgentCodeIn, SubRecType pSubRecType) {
            Func<SUN_SUNERPDataContext, GetAgentLatestCreditApplicationResultRp> logic =
                dc => _autoMapper.Mapper.Map<SUN_GetAgentLatestCreditApplicationResult, GetAgentLatestCreditApplicationResultRp>(dc.SUN_GetAgentLatestCreditApplication(pSubRecType.ToString(), pAgentCodeIn).FirstOrDefault());
            return RetrieveDataFromSUNERP(logic);
        }
    }
}