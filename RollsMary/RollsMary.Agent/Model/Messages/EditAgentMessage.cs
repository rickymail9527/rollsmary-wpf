using RollsMary.Agent.AgentService;
using RollsMary.Share.Models;

namespace RollsMary.Agent.Model {
    public class EditAgentMessage : ModelBase {

        public long RowId { get; set; }

        public char pActionType { get; set; }

        public string Key { get; set; }

        public string UpLvlAgentCodeIn { get; set; }
        public string pAgentType { get; set; }
        public GetAgent_ByKeyResult Agent { get; set; }
    }
}
