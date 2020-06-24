using RollsMary.WebAPI.SUN.DataContext.SUN_SUNERPDataContext;
using RollsMary.WebAPI.SUN.DomainService.AgentApplication;
using RollsMary.WebAPI.SUN.DomainService.Base;
using RollsMary.WebAPI.SUN.Models.ApiPenaltyApplication;
using RollsMary.WebAPI.SUN.Models.AutoMapper;
using System;
using System.Linq;

namespace RollsMary.WebAPI.SUN.DomainService.PenaltyApplication {
    public class PenaltyApplicationRepository : BaseRepository, IPenaltyApplicationRepository {
        private IAutoMapper _autoMapper;
        private IAgentApplicationRepository _agentApplicationRepository;
        public PenaltyApplicationRepository(IAutoMapper pAutoMapper, IAgentApplicationRepository pAgentApplicationRepository) {
            _autoMapper = pAutoMapper;
            _agentApplicationRepository = pAgentApplicationRepository;
        }

        public GetPenaltyApplicationResultRp RetrievePenaltyApplicationBy(long pRowID, long pUserID) {
            Func<SUN_SUNERPDataContext, GetPenaltyApplicationResultRp> logic =
                dc => _autoMapper.Mapper.Map<SUN_GetPenaltyApplicationResult, GetPenaltyApplicationResultRp>(dc.SUN_GetPenaltyApplication(pRowID, pUserID).FirstOrDefault());
            return RetrieveDataFromSUNERP(logic);
        }

        public GetAgentLatestPenaltyApplicationResultRp RetrieveAgentLatestPenaltyApplicationBy(string pAgentCodeIn) {
            Func<SUN_SUNERPDataContext, GetAgentLatestPenaltyApplicationResultRp> logic =
                dc => _autoMapper.Mapper.Map<SUN_GetAgentLatestPenaltyApplicationResult, GetAgentLatestPenaltyApplicationResultRp>(dc.SUN_GetAgentLatestPenaltyApplication(pAgentCodeIn).FirstOrDefault());
            return RetrieveDataFromSUNERP(logic);
        }
    }
}