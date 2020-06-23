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

        //public SetAgentApplicationRp SetSpecificCommissionApplication(long? pRowID, long pExecutedBy, string pAgentCodeIn, char? pRecStatus, string pSpecificCommissionType, string pAppliedReason, string pExaminedReason, string pDeptRemark, char pActionType, bool pIsExamined, int pMainCompNo, SpecificCommissionApplicationDomainRt pCA) {
        //    return _agentApplicationRepository.SetAgentApplication(pRowID, Share.Global.Constants.AgentApplication.REC_TYPE.CREDIT_APP, pExecutedBy, pAgentCodeIn, pRecStatus, pSpecificCommissionType, pAppliedReason, pExaminedReason, pDeptRemark, pActionType, pIsExamined, pMainCompNo, JsonConvert.SerializeObject(pCA), null);
        //}
    }
}