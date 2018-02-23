using System.Runtime.Serialization;
// 	1.9  Get Agent B/F Point Detail Summary  累計積分狀況明細 
namespace RollsMary.Data.RequestModels.WebApi {
    [DataContract]
    public class SUN_AgentBFSummaryRt {
        [DataMember]
        public string agent_codein { get; set; }
        [DataMember]
        public string item_type { get; set; }
        [DataMember]
        public string currency_code { get; set; }
        [DataMember]
        public string expiry_type { get; set; }
        [DataMember]
        public int points_type { get; set; }
        [DataMember]
        public string yearmth { get; set; }

    }
}
