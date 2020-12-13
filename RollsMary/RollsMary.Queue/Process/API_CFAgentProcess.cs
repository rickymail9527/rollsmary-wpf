using Newtonsoft.Json;
using RollsMary.Data.Infos.Agent;
using RollsMary.Data.Infos.SMS;
using RollsMary.Data.RequestModels.Agent;
using RollsMary.Data.RequestModels.SMS;
using RollsMary.Queue.DataContext;
using RollsMary.Share;
using RollsMary.Share.Global.Constants;
using System;
using System.Linq;

namespace RollsMary.Queue {
    public partial class ApiProcess {
        public void ProcessCFAgent(long pAccountInfoApplicationRid) {
            int? _errCode = 0;
            string _errMsg = "";
            GetAccountInfoApplicationByRowIDResult _data = __info.GetAccountInfoApplicationByRowID(pAccountInfoApplicationRid);

            if (_data != null) {
                //Data Update 
                SetAgentRt _setAgentRt = new SetAgentRt();
                _setAgentRt = JsonConvert.DeserializeObject<SetAgentRt>(_data.AgentUpdateJson);

                AgentInfo _agentInfo = new AgentInfo();
                _agentInfo.SetAgent(_setAgentRt, ref _errCode, ref _errMsg);

                //SMS - SMS_AGENTUPD
                SMSInfo _smsInfo = new SMSInfo();

                SetTransferSMSRt pRt = new SetTransferSMSRt();
                GetAgent_ByKeyResult _agent = new GetAgent_ByKeyResult();

                //.Select(s => s.CastWithPropertyNames<Share.Models.SMS.ChipTranStoreModel>()).FirstOrDefault();
                _agent = _setAgentRt.pAgentLstData.Select(s => s.CastWithPropertyNames<GetAgent_ByKeyResult>()).FirstOrDefault();

                pRt.pAgentCodeIn = _agent.wAgentCodeIn;
                pRt.pSMSType = SMSTemplateType.SMS_AGENTUPD;
                pRt.bMainCompNo = 95;
                pRt.pCompNo = 95;
                pRt.bActionType = 'I';

                Share.Models.SMS.SMSAgentUpdateModel _smsTmp = new Share.Models.SMS.SMSAgentUpdateModel();
                _smsTmp.wAgentCode = _agent.wAgentCode;
                _smsTmp.wAgentCName = _agent.wCName;
                _smsTmp.wAgentEName = _agent.wEName;
                _smsTmp.wType = _agent.wType;
                _smsTmp.wChangedContent = _data.AllAlteredStr;
                _smsTmp.wCageCName = "AAA";
                _smsTmp.wCageEName = "BBB";
                _smsTmp.wCurDateTime = _agent.wUpdDt ?? DateTime.UtcNow.AddHours(8);
                pRt.pAgentUpdateModel = _smsTmp;
                pRt.pUpdBy = _agent.wUpdBy;

                _smsInfo.SetTransferSMS(pRt, ref _errMsg);

                //SMS - SMS_AGENTUPD_MANAGE

                //SMS - 可負數帳戶監控 SMS

            }

            //}

        }
    }
}
