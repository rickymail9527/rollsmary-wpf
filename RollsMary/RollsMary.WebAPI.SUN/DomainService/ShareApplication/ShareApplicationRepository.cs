using RollsMary.WebAPI.SUN.DataContext.SUN_SUNERPDataContext;
using RollsMary.WebAPI.SUN.DomainService.AgentApplication;
using RollsMary.WebAPI.SUN.DomainService.Base;
using RollsMary.WebAPI.SUN.Models.ApiShareApplication;
using RollsMary.WebAPI.SUN.Models.AutoMapper;
using System;
using System.Linq;

namespace RollsMary.WebAPI.SUN.DomainService.ShareApplication {
    public class ShareApplicationRepository : BaseRepository, IShareApplicationRepository {
        private IAutoMapper _autoMapper;
        private IAgentApplicationRepository _agentApplicationRepository;
        public ShareApplicationRepository(IAutoMapper pAutoMapper, IAgentApplicationRepository pAgentApplicationRepository) {
            _autoMapper = pAutoMapper;
            _agentApplicationRepository = pAgentApplicationRepository;
        }

        public GetShareApplicationResultRp RetrieveShareApplicationBy(long pRowID, long pUserID) {
            Func<SUN_SUNERPDataContext, GetShareApplicationResultRp> logic =
                dc => _autoMapper.Mapper.Map<SUN_GetShareApplicationResult, GetShareApplicationResultRp>(dc.SUN_GetShareApplication(pRowID, pUserID).FirstOrDefault());
            return RetrieveDataFromSUNERP(logic);
        }

        public GetShareApplicationPreloadDataResultRp RetrieveShareApplicationPreloadDataBy(long pUserRID, string pAgentCodeIn, string pCurrCode) {
            Func<SUN_SUNERPDataContext, GetShareApplicationPreloadDataResultRp> logic =
                dc => _autoMapper.Mapper.Map<SUN_GetShareApplicationPreloadDataResult, GetShareApplicationPreloadDataResultRp>(dc.SUN_GetShareApplicationPreloadData(pUserRID, pAgentCodeIn, pCurrCode).FirstOrDefault());
            return RetrieveDataFromSUNERP(logic);
        }

        public GetAgentLatestShareApplicationResultRp RetrieveAgentLatestShareApplicationBy(string pAgentCodeIn) {
            Func<SUN_SUNERPDataContext, GetAgentLatestShareApplicationResultRp> logic =
                dc => _autoMapper.Mapper.Map<SUN_GetAgentLatestShareApplicationResult, GetAgentLatestShareApplicationResultRp>(dc.SUN_GetAgentLatestShareApplication(pAgentCodeIn).FirstOrDefault());
            return RetrieveDataFromSUNERP(logic);
        }
    }
}