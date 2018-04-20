using RollsMary.Share.Models;
using System.Runtime.Serialization;


namespace RollsMary.Data.RequestModels.Place {
    [DataContract]
    public class SUNCRM_GetAgentRt :BaseRt {
        [DataMember]
        public string pAgentCodeIn { get; set; }
        [DataMember]
        public string pAgentCode { get; set; }
        [DataMember]
        public string pAgentTypeAP { get; set; }
    }
}
