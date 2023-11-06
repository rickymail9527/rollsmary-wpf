using System.Runtime.Serialization;
// 9.1   Get Sub Agent Marker (下線管理 - 下線管理 - 下線貸款/下線營運 / 下線海外)
namespace RollsMary.Data.RequestModels.WebApi {
    [DataContract]
    public class SUN_AgentMarkerRt {
        [DataMember]
        public string agent_codein { get; set; }
        [DataMember]
        public string currency_code { get; set; }
        [DataMember]
        public string iou_type { get; set; }
        [DataMember]
        public string include_under { get; set; }
        
    }

}
