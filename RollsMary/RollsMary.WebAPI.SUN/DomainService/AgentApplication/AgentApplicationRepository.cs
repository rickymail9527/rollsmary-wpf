using RollsMary.Share.Global.Constants;
using RollsMary.WebAPI.SUN.DataContext.SUN_SUNERPDataContext;
using RollsMary.WebAPI.SUN.DomainService.Base;
using RollsMary.WebAPI.SUN.Models.AgentApplication;
using RollsMary.WebAPI.SUN.Models.ApiSUNCRM;
using RollsMary.WebAPI.SUN.Models.AutoMapper;
using System;
using System.Collections.Generic;
using System.Linq;

namespace RollsMary.WebAPI.SUN.DomainService.AgentApplication {
    public class AgentApplicationRepository : BaseRepository, IAgentApplicationRepository {
        private IAutoMapper _autoMapper;
        public AgentApplicationRepository(IAutoMapper pAutoMapper) {
            _autoMapper = pAutoMapper;
        }
        public Tuple<bool, List<GetAgentApplicationTotalItemRp>> RetrieveAgentApplicationTotalByStatus(long pUserID, string pSubRecTypes, string pRecStatusKeys, string pKeywords) {
            Func<SUN_SUNERPDataContext, Tuple<bool, List<GetAgentApplicationTotalItemRp>>> logic =
                dc => {
                    bool? isOnlyApproverRole = null;
                    var result = _autoMapper.Mapper.Map<IEnumerable<SUN_GetAgentApplicationTotalByStatusResult>, IEnumerable<GetAgentApplicationTotalItemRp>>(dc.SUN_GetAgentApplicationTotalByStatus(pUserID, pSubRecTypes, pRecStatusKeys, pKeywords, ref isOnlyApproverRole)).ToList();
                    return new Tuple<bool, List<GetAgentApplicationTotalItemRp>>(isOnlyApproverRole ?? false, result);

                };
            return RetrieveDataFromSUNERP(logic);
        }

        public Tuple<int, List<GetAgentApplicationListItemRp>> RetrieveAgentApplicationListByStatus(long pUserID, string pSubRecTypes, string pRecStatusKeys, string pKeywords, int pPage, int pPageSize) {
            Func<SUN_SUNERPDataContext, Tuple<int, List<GetAgentApplicationListItemRp>>> logic =
                dc => {
                    var result = dc.SUN_GetAgentApplicationListByStatus(pUserID, pSubRecTypes, pRecStatusKeys, pKeywords, pPage, pPageSize).ToList();
                    return new Tuple<int, List<GetAgentApplicationListItemRp>>(result.Any() ? result[0].Total ?? 0 : 0, _autoMapper.Mapper.Map<List<SUN_GetAgentApplicationListByStatusResult>, List<GetAgentApplicationListItemRp>>(result));
                };
            return RetrieveDataFromSUNERP(logic);
        }

        public GetReturnedCommissionAndPenaltyApplicationPreloadDataResultRp RetrieveReturnedCommissionAndPenaltyApplicationPreloadDataBy(string pAgentCodeIn, CreditControlExt.RecType pCreditControlExtRecType) {
            Func<SUN_SUNERPDataContext, GetReturnedCommissionAndPenaltyApplicationPreloadDataResultRp> logic =
                dc => _autoMapper.Mapper.Map<SUN_GetReturnedCommissionAndPenaltyApplicationPreloadDataResult, GetReturnedCommissionAndPenaltyApplicationPreloadDataResultRp>(dc.SUN_GetReturnedCommissionAndPenaltyApplicationPreloadData(pAgentCodeIn, pCreditControlExtRecType.ToString()).FirstOrDefault());
            return RetrieveDataFromSUNERP(logic);
        }

        public SetAgentApplicationRp SetAgentApplication(long? pRowID, Share.Global.Constants.AgentApplication.RecType pRecType, long executedBy, string pAgentCodeIn, char? pRecStatus, Share.Global.Constants.AgentApplication.SubRecType? pSubRecType, string pAppliedReason, string pExaminedReason, string pDeptRemark, char pActionType, bool pIsExamined, int pMainCompNo, string pIndividualJson, string pDtlJson) {
            Func<SUN_SUNERPDataContext, SetAgentApplicationRp> logic =
                dc => {
                    int? errCode = null;
                    string errMsg = null;
                    SetAgentApplicationRp rp = new SetAgentApplicationRp();
                    var result = dc.SUN_SetAgentApplication(pRowID, pRecType.ToString(), pSubRecType?.ToString(), executedBy, pAgentCodeIn, pRecStatus, pAppliedReason, pExaminedReason, pDeptRemark, pActionType, pIsExamined, pMainCompNo, pIndividualJson, pDtlJson, 0, ref errCode, ref errMsg).FirstOrDefault();
                    rp.wCode = errCode.GetValueOrDefault();
                    rp.wSuccess = !(errCode > 0);
                    rp.wMessage = errMsg;
                    rp.AgentApplicationResult = !rp.wSuccess ? null : new ResultDataModel { RowID = result?.RowID ?? 0 };
                    return rp;
                };
            return WriteDataToSUNERP(logic);
        }
    }
}