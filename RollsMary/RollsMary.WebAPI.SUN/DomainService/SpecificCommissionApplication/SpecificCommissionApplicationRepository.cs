using RollsMary.WebAPI.SUN.DataContext.SUN_SUNERPDataContext;
using RollsMary.WebAPI.SUN.DomainService.AgentApplication;
using RollsMary.WebAPI.SUN.DomainService.Base;
using RollsMary.WebAPI.SUN.Models.ApiSpecificCommissionApplication;
using RollsMary.WebAPI.SUN.Models.AutoMapper;
using System;
using System.Linq;

namespace RollsMary.WebAPI.SUN.DomainService.SpecificCommissionApplication {
    public class SpecificCommissionApplicationRepository : BaseRepository, ISpecificCommissionApplicationRepository {
        private IAutoMapper _autoMapper;
        private IAgentApplicationRepository _agentApplicationRepository;
        public SpecificCommissionApplicationRepository(IAutoMapper pAutoMapper, IAgentApplicationRepository pAgentApplicationRepository) {
            _autoMapper = pAutoMapper;
            _agentApplicationRepository = pAgentApplicationRepository;
        }

        public GetSpecificCommissionApplicationResultRp RetrieveSpecificCommissionApplicationBy(long pRowID, long pUserID) {
            Func<SUN_SUNERPDataContext, GetSpecificCommissionApplicationResultRp> logic =
                dc => _autoMapper.Mapper.Map<SUN_GetSpecificCommissionApplicationResult, GetSpecificCommissionApplicationResultRp>(dc.SUN_GetSpecificCommissionApplication(pRowID, pUserID).FirstOrDefault());
            return RetrieveDataFromSUNERP(logic);
        }

        public GetAgentLatestSpecificCommissionApplicationResultRp RetrieveAgentLatestSpecificCommissionApplicationBy(string pAgentCodeIn) {
            Func<SUN_SUNERPDataContext, GetAgentLatestSpecificCommissionApplicationResultRp> logic =
                dc => _autoMapper.Mapper.Map<SUN_GetAgentLatestSpecificCommissionApplicationResult, GetAgentLatestSpecificCommissionApplicationResultRp>(dc.SUN_GetAgentLatestSpecificCommissionApplication(pAgentCodeIn).FirstOrDefault());
            return RetrieveDataFromSUNERP(logic);
        }
    }
}