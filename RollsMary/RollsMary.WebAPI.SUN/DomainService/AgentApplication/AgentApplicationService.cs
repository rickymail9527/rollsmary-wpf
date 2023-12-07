using RollsMary.Share.Global.Constants;
using RollsMary.WebAPI.SUN.Models.AgentApplication;
using System;
using System.Collections.Generic;
using System.Linq;
using static RollsMary.Share.Global.Constants.AgentApplication;

namespace RollsMary.WebAPI.SUN.DomainService.AgentApplication {
    public class AgentApplicationService : IAgentApplicationService {
        private IAgentApplicationRepository _agentApplicationRepository;
        public AgentApplicationService(IAgentApplicationRepository pAgentApplicationRepository) {
            _agentApplicationRepository = pAgentApplicationRepository;
        }

        public List<GetAgentApplicationTotalItemRp> RetrieveAgentApplicationTotalByStatus(long pUserID, List<SubRecType> pSubRecTypes, AgentApplicationStatus? pRecStatusKey, string pKeywords) {
            var result = _agentApplicationRepository.RetrieveAgentApplicationTotalByStatus(pUserID, pSubRecTypes == null ? null : $"|{string.Join("|", pSubRecTypes.Distinct().Select(key => key.ToString()))}|", pRecStatusKey == null ? null : ((char)pRecStatusKey).ToString(), pKeywords);

            result.Item2.AddRange(VALID_STATUS_LIST
                .Where(status => !result.Item2.Any(r => r.Key == status) && (!result.Item1 || status != AgentApplicationStatus.REVIEWING))
                .Select(status => new GetAgentApplicationTotalItemRp() { RecStatus = (char)status }));
            return result.Item2;
        }

        public Tuple<int, List<GetAgentApplicationListItemRp>> RetrieveAgentApplicationListByStatus(long pUserID, List<SubRecType> pSubRecTypes, List<AgentApplicationStatus> pRecStatusKeys, string pKeywords, int pPage, int pPageSize) {
            return _agentApplicationRepository.RetrieveAgentApplicationListByStatus(pUserID, pSubRecTypes == null ? null : $"|{string.Join("|", pSubRecTypes.Distinct().Select(key => key.ToString()))}|", pRecStatusKeys == null ? null : $"|{string.Join("|", pRecStatusKeys.Distinct().Select(key => (char)key))}|", pKeywords, pPage, pPageSize);
        }

        protected SetAgentApplicationRp CreateAgentApplication(RecType pRecType, long executedBy, string pAgentCodeIn, Share.Global.Constants.AgentApplication.SubRecType pSubRecType, string pAppliedReason, string pIndividualJson, string pDtlJson) {
            return _agentApplicationRepository.SetAgentApplication(null, pRecType, executedBy, pAgentCodeIn, (char)AgentApplicationStatus.REVIEWING, pSubRecType, pAppliedReason, null, null, 'I', false, ConstantString.MOBILE_MAIN_COMPNO, pIndividualJson, pDtlJson);
        }

        protected SetAgentApplicationRp ExamineAgentApplication(long? rowID, Share.Global.Constants.AgentApplication.RecType pRecType, long executedBy, char? pRecStatus, string pAppliedReason, string pExaminedReason, string pIndividualJson, string pDtlJson) {
            return _agentApplicationRepository.SetAgentApplication(rowID, pRecType, executedBy, null, pRecStatus, null, pAppliedReason, pExaminedReason, null, 'U', true, ConstantString.MOBILE_MAIN_COMPNO, pIndividualJson, pDtlJson);
        }

        protected SetAgentApplicationRp CancelAgentApplication(long? rowID, Share.Global.Constants.AgentApplication.RecType pRecType, long executedBy) {
            return _agentApplicationRepository.SetAgentApplication(rowID, pRecType, executedBy, null, null, null, null, null, null, 'C', false, ConstantString.MOBILE_MAIN_COMPNO, null, null);
        }

        protected SetAgentApplicationRp ResubmitAgentApplication(long? rowID, Share.Global.Constants.AgentApplication.RecType pRecType, long executedBy, string pAppliedReason, string pIndividualJson, string pDtlJson) {
            return _agentApplicationRepository.SetAgentApplication(rowID, pRecType, executedBy, null, (char)AgentApplicationStatus.REVIEWING, null, pAppliedReason, null, null, 'U', false, ConstantString.MOBILE_MAIN_COMPNO, pIndividualJson, pDtlJson);
        }

        protected SetAgentApplicationRp SetAgentApplication(long? rowID, Share.Global.Constants.AgentApplication.RecType pRecType, long executedBy, char? pRecStatus, string pAppliedReason, string pExaminedReason, string pIndividualJson, string pDtlJson) {
            return _agentApplicationRepository.SetAgentApplication(rowID, pRecType, executedBy, null, pRecStatus, null, pAppliedReason, pExaminedReason, null, 'U', false, ConstantString.MOBILE_MAIN_COMPNO, pIndividualJson, pDtlJson);
        }
    }
}