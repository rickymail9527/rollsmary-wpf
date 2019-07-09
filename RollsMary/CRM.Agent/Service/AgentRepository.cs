using CRM.Agent.AgentService;
using RollsMary.Base.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using System;
using System.Threading.Tasks;

namespace CRM.Agent.Service {
    public class AgentRepository : IAgentRepository {

        private AgentServiceClient CreateClient() {
            //WSHttpBinding _certBaseBinding = ConnectionSet.CertBaseBinding;
            //_certBaseBinding.Security.Message.ClientCredentialType = MessageCredentialType.Certificate;
            //_certBaseBinding.Security.Message.EstablishSecurityContext = false;
            CustomHttpBinding _certBaseBinding = new CustomHttpBinding(SysInfo.USE_HTTPS);
            AgentServiceClient _client = new AgentServiceClient(_certBaseBinding, ConnectionSet.CRM_AgentEndpointAddress);
            //Acs.Gz.ServiceModel.Proxy<AgentService.IAgentService>.Configure(_client);
            //AgentServiceClient _client = new AgentServiceClient(SysInfo.WCF_BINDING);
            RollsMary.Share.Utils.ConfigureCustomBinding<IAgentService>(_client);
            return _client;
        }

        #region Account Relationships Analysis
        public ActionAccountRelationshipsAnalysisRp ActionAccountRelationshipsAnalysis(ActionAccountRelationshipsAnalysisRt pRt, ActionType pType) {
            ActionAccountRelationshipsAnalysisRp _rtn = new ActionAccountRelationshipsAnalysisRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.ActionAccountRelationshipsAnalysis(pRt, pType);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetDownlineSettingsRp GetDownlineSettings(GetDownlineSettingsRt getDownlineSettingsRt) {
            GetDownlineSettingsRp _rtn = new GetDownlineSettingsRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetDownlineSettings(getDownlineSettingsRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetAccountAnalysisRp GetAccountAnalysis(GetAccountAnalysisRt getAccountAnalysisRt) {
            GetAccountAnalysisRp _rtn = new GetAccountAnalysisRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetAccountAnalysis(getAccountAnalysisRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetAccountAnalysisAgentInfoRp GetAccountAnalysisAgentInfo(GetAccountAnalysisAgentInfoRt getAccountAnalysisAgentInfoRt) {
            GetAccountAnalysisAgentInfoRp _rtn = new GetAccountAnalysisAgentInfoRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetAccountAnalysisAgentInfo(getAccountAnalysisAgentInfoRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetAccountAnalysisAgentRollingRp GetAccountAnalysisAgentRolling(GetAccountAnalysisAgentRollingRt getAccountAnalysisAgentRollingRt) {
            GetAccountAnalysisAgentRollingRp _rtn = new GetAccountAnalysisAgentRollingRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetAccountAnalysisAgentRolling(getAccountAnalysisAgentRollingRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetAccountRelationshipAnalysisLstRp GetAccountRelationshipAnalysisLst(GetAccountRelationshipAnalysisLstRt pRt) {
            GetAccountRelationshipAnalysisLstRp _rtn = new GetAccountRelationshipAnalysisLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetAccountRelationshipAnalysisLst(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetAccountRelationshipAnalysisLstRp> GetAccountRelationshipAnalysisLstAsync(GetAccountRelationshipAnalysisLstRt pRt) {
            GetAccountRelationshipAnalysisLstRp _rtn = new GetAccountRelationshipAnalysisLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetAccountRelationshipAnalysisLstAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        public GetAgentAuthList_ByAgentCodeInForPassengerRp GetAgentAuthList_ByAgentCodeInForPassenger_Agent(GetAgentAuthList_ByAgentCodeInForPassengerRt pRt) {
            GetAgentAuthList_ByAgentCodeInForPassengerRp _rtn = new GetAgentAuthList_ByAgentCodeInForPassengerRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetAgentAuthList_ByAgentCodeInForPassenger(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        public GetUsers_ByDeptRp GetUsers_ByDept_Agent(GetUsers_ByDeptRt pRt) {
            GetUsers_ByDeptRp _rtn = new GetUsers_ByDeptRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetUsers_ByDept_Agent(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        #endregion

        #region Alteration Of Share


        public GetAlterationOfShareRp GetAlterationOfShare(GetAlterationOfShareRt pRt) {
            GetAlterationOfShareRp _rtn = new GetAlterationOfShareRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetAlterationOfShare(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public SetAlterationOfShareRp SetAlterationOfShare(SetAlterationOfShareRt pRt, ActionType pType) {
            SetAlterationOfShareRp _rtn = new SetAlterationOfShareRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetAlterationOfShare(pRt, pType);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        #endregion

    }
}


