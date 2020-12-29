using GalaSoft.MvvmLight.Messaging;
using RollsMary.Base.BaseService;
using System.Collections.Generic;

namespace RollsMary.Base.Model.Messages {
    class AgentRemarkPopupMessage : MessageBase {
        public List<GetAgentRemarkHisForAgentSummayResult> AgentRemarkHisLst { get; set; }

        public List<GetAgentLabelResult> AgentLabelList { get; set; }

    }
}
