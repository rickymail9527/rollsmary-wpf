using CRM.Data.Infos.Agent;
using CRM.Data.RequestModels.Agent;
using CRM.Wcf.Interfaces;
using CRM.Wcf.ResponseModels.Agent;
using RollsMary.Share.Global.Constants;
using System;
using System.Linq;

namespace CRM.Wcf.Services {
    // NOTE: You can use the "Rename" command on the "Refactor" menu to change the class name "AgentService" in code, svc and config file together.
    // NOTE: In order to launch WCF Test Client for testing this service, please select AgentService.svc or AgentService.svc.cs at the Solution Explorer and start debugging.
    public class AgentService : IAgentService {

        #region Account Relationships Analysis
        public ActionAccountRelationshipsAnalysisRp ActionAccountRelationshipsAnalysis(ActionAccountRelationshipsAnalysisRt pRt, ActionType type) {
            ActionAccountRelationshipsAnalysisRp _rp = new ActionAccountRelationshipsAnalysisRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.ActionAccountRelationshipsAnalysis(pRt, type, ref _ErrCode, ref _msg).ToList();
                _rp.ErrCode = _ErrCode;
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }
            return _rp;
        }

        public GetDownlineSettingsRp GetDownlineSettings(GetDownlineSettingsRt pRt) {
            GetDownlineSettingsRp _rp = new GetDownlineSettingsRp();
            string _msg = String.Empty;
            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetDownlineSettings(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetAccountAnalysisRp GetAccountAnalysis(GetAccountAnalysisRt pRt) {
            GetAccountAnalysisRp _rp = new GetAccountAnalysisRp();
            string _msg = String.Empty;
            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetAccountAnalysis(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetAccountAnalysisAgentInfoRp GetAccountAnalysisAgentInfo(GetAccountAnalysisAgentInfoRt pRt) {
            GetAccountAnalysisAgentInfoRp _rp = new GetAccountAnalysisAgentInfoRp();
            string _msg = String.Empty;
            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetAccountAnalysisAgentInfo(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetAccountAnalysisAgentRollingRp GetAccountAnalysisAgentRolling(GetAccountAnalysisAgentRollingRt pRt) {
            GetAccountAnalysisAgentRollingRp _rp = new GetAccountAnalysisAgentRollingRp();
            string _msg = String.Empty;
            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetAccountAnalysisAgentRolling(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetAccountRelationshipAnalysisLstRp GetAccountRelationshipAnalysisLst(GetAccountRelationshipAnalysisLstRt pRt) {
            GetAccountRelationshipAnalysisLstRp _rp = new GetAccountRelationshipAnalysisLstRp();
            string _msg = String.Empty;
            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetAccountRelationshipAnalysisLst(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }
        public GetAgentAuthList_ByAgentCodeInForPassengerRp GetAgentAuthList_ByAgentCodeInForPassenger(GetAgentAuthList_ByAgentCodeInForPassengerRt rt) {
            GetAgentAuthList_ByAgentCodeInForPassengerRp _rp = new GetAgentAuthList_ByAgentCodeInForPassengerRp();

            string _msg = String.Empty;

            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetAgentAuthList_ByAgentCodeInForPassenger_Agent(rt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }
        public GetUsers_ByDeptRp GetUsers_ByDept_Agent(GetUsers_ByDeptRt pRt) {
            GetUsers_ByDeptRp _rp = new GetUsers_ByDeptRp();

            string _msg = String.Empty;

            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetUsers_ByDept_Agent(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }
        #endregion

        #region Alteration Of Share
        public SetAlterationOfShareRp SetAlterationOfShare(SetAlterationOfShareRt pRt, ActionType type) {
            SetAlterationOfShareRp _rp = new SetAlterationOfShareRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.SetAlterationOfShare(pRt, type, ref _ErrCode, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.ErrCode = _ErrCode;
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetAlterationOfShareRp GetAlterationOfShare(GetAlterationOfShareRt pRt) {
            GetAlterationOfShareRp _rp = new GetAlterationOfShareRp();
            string _msg = String.Empty;
            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetAlterationOfShare(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }
        #endregion

    }

}
