using RollsMary.WebAPI.SUN.DataContext.SUN_SUNERPDataContext;
using RollsMary.WebAPI.SUN.DomainService.Base;
using RollsMary.WebAPI.SUN.Models.ApiPointApplication;
using RollsMary.WebAPI.SUN.Models.AutoMapper;
using System;
using System.Linq;

namespace RollsMary.WebAPI.SUN.DomainService.PointApplication {
    public class PointApplicationRepository : BaseRepository, IPointApplicationRepository {
        private IAutoMapper _autoMapper;
        public PointApplicationRepository(IAutoMapper pAutoMapper) {
            _autoMapper = pAutoMapper;
        }

        public GetPointApplicationResultRp RetrievePointApplicationBy(long pRowID, long pUserID) {
            Func<SUN_SUNERPDataContext, GetPointApplicationResultRp> logic =
                dc => _autoMapper.Mapper.Map<SUN_GetPointApplicationResult, GetPointApplicationResultRp>(dc.SUN_GetPointApplication(pRowID, pUserID).FirstOrDefault());
            return RetrieveDataFromSUNERP(logic);
        }

        public GetAgentLatestPointApplicationResultRp RetrieveAgentLatestPointApplicationBy(string pAgentCodeIn) {
            Func<SUN_SUNERPDataContext, GetAgentLatestPointApplicationResultRp> logic =
                dc => _autoMapper.Mapper.Map<SUN_GetAgentLatestPointApplicationResult, GetAgentLatestPointApplicationResultRp>(dc.SUN_GetAgentLatestPointApplication(pAgentCodeIn).FirstOrDefault());
            return RetrieveDataFromSUNERP(logic);
        }
    }
}