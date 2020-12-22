using RollsMary.Share.Models;

namespace RollsMary.Base.Model
{
    public class AgentRelatedOutstandingModel {
        public string wSourceIdentity { get; set; }
        public string wSourceCName { get; set; }
        public string wIsSameIDNo { get; set; }
        public string wIsSameDOB { get; set; }
        public string wIsManual { get; set; }
        public string wSourceAgentCode_Display { get; set; }
        public string wSourceAgentCName { get; set; }
    }
}
