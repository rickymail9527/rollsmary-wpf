using RollsMary.WebAPI.SUN.DataContext.SUN_SUNERPDataContext;
using RollsMary.WebAPI.SUN.DomainService.AgentApplication;
using RollsMary.WebAPI.SUN.DomainService.Base;
using RollsMary.WebAPI.SUN.Models.ApiReturnedCommissionApplication;
using RollsMary.WebAPI.SUN.Models.AutoMapper;
using System;
using System.Linq;

namespace RollsMary.WebAPI.SUN.DomainService.ReturnedCommissionApplication {
    public class ReturnedCommissionApplicationRepository : BaseRepository, IReturnedCommissionApplicationRepository {
        private IAutoMapper _autoMapper;
        private IAgentApplicationRepository _agentApplicationRepository;
        public ReturnedCommissionApplicationRepository(IAutoMapper pAutoMapper, IAgentApplicationRepository pAgentApplicationRepository) {
            _autoMapper = pAutoMapper;
            _agentApplicationRepository = pAgentApplicationRepository;
        }

        public GetReturnedCommissionApplicationResultRp RetrieveReturnedCommissionApplicationBy(long pRowID, long pUserID) {
            Func<SUN_SUNERPDataContext, GetReturnedCommissionApplicationResultRp> logic =
                dc => _autoMapper.Mapper.Map<SUN_GetReturnedCommissionApplicationResult, GetReturnedCommissionApplicationResultRp>(dc.SUN_GetReturnedCommissionApplication(pRowID, pUserID).FirstOrDefault());
            return RetrieveDataFromSUNERP(logic);
        }

        public GetReturnedCommissionApplicationPreloadDataResultRp RetrieveReturnedCommissionApplicationPreloadDataBy(string pAgentCodeIn) {
            Func<SUN_SUNERPDataContext, GetReturnedCommissionApplicationPreloadDataResultRp> logic =
                dc => _autoMapper.Mapper.Map<SUN_GetReturnedCommissionApplicationPreloadDataResult, GetReturnedCommissionApplicationPreloadDataResultRp>(dc.SUN_GetReturnedCommissionApplicationPreloadData(pAgentCodeIn).FirstOrDefault());
            return RetrieveDataFromSUNERP(logic);
        }

        public GetAgentLatestReturnedCommissionApplicationResultRp RetrieveAgentLatestReturnedCommissionApplicationBy(string pAgentCodeIn) {
            Func<SUN_SUNERPDataContext, GetAgentLatestReturnedCommissionApplicationResultRp> logic =
                dc => _autoMapper.Mapper.Map<SUN_GetAgentLatestReturnedCommissionApplicationResult, GetAgentLatestReturnedCommissionApplicationResultRp>(dc.SUN_GetAgentLatestReturnedCommissionApplication(pAgentCodeIn).FirstOrDefault());
            return RetrieveDataFromSUNERP(logic);
        }
    }
}