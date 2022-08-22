using RollsMary.Models.RollsMaryService;

namespace RollsMary.Models {

    public class AgentSelectionMessage {

        public spqGetAgentByAgentCodeResult SelectedAgent { get; set; }

        public string MessageType { get; set; }
    }

    public class AgentDtlMessage {

        public mAgent Agent { get; set; }

        public string Key { get; set; }
    }
}