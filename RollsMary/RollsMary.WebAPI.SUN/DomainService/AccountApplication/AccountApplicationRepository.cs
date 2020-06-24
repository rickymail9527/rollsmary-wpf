using RollsMary.WebAPI.SUN.DataContext.SUN_SUNERPDataContext;
using RollsMary.WebAPI.SUN.DomainService.AgentApplication;
using RollsMary.WebAPI.SUN.DomainService.Base;
using RollsMary.WebAPI.SUN.Models.ApiAccountApplication;
using RollsMary.WebAPI.SUN.Models.AutoMapper;
using System;
using System.Linq;

namespace RollsMary.WebAPI.SUN.DomainService.AccountApplication {
    public class AccountApplicationRepository : BaseRepository, IAccountApplicationRepository {
        private IAutoMapper _autoMapper;
        private IAgentApplicationRepository _agentApplicationRepository;
        public AccountApplicationRepository(IAutoMapper pAutoMapper, IAgentApplicationRepository pAgentApplicationRepository) {
            _autoMapper = pAutoMapper;
            _agentApplicationRepository = pAgentApplicationRepository;
        }

        public GetAccountApplicationResultRp RetrieveAccountApplicationBy(long pRowID, long pUserID) {
            Func<SUN_SUNERPDataContext, GetAccountApplicationResultRp> logic =
                dc => _autoMapper.Mapper.Map<SUN_GetAccountApplicationResult, GetAccountApplicationResultRp>(dc.SUN_GetAccountApplication(pRowID, pUserID).FirstOrDefault());
            return RetrieveDataFromSUNERP(logic);
        }

        public GetAgentLatestAccountApplicationResultRp RetrieveAgentLatestAccountApplicationBy(string pAgentCodeIn) {
            Func<SUN_SUNERPDataContext, GetAgentLatestAccountApplicationResultRp> logic =
                dc => _autoMapper.Mapper.Map<SUN_GetAgentLatestAccountApplicationResult, GetAgentLatestAccountApplicationResultRp>(dc.SUN_GetAgentLatestAccountApplication(pAgentCodeIn).FirstOrDefault());
            return RetrieveDataFromSUNERP(logic);
        }
    }
}