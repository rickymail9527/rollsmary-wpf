using System.Collections.Generic;

namespace RollsMary.Base.Model {
    public class ApprovalFilterModel {

        public string agentCode { get; set; }
        public string agentName { get; set; }
        public string creditType { get; set; }
        public string refNo { get; set; }
        public string createdDateMin { get; set; }
        public string createdDateMax { get; set; }
        public string appliedReason { get; set; }
        public List<string> states { get; set; }
        public List<string> recStatusKeys { get; set; }
        public string actionType { get; set; }
    }
}
