using System.Collections.Generic;

namespace RollsMary.Base.Model {
    public class ApprovalFilterModel {
        public string actionCode { get; set; }
        public string agentCode { get; set; }
        public string agentName { get; set; }
        public List<string> subRecTypes { get; set; }
        public string refNo { get; set; }
        public string appliedReason { get; set; }
        public List<string> recStatusKeys { get; set; }
    }
}
