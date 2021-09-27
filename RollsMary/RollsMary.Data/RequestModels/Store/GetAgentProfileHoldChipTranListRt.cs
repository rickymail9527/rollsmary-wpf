using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Store {
    [DataContract]
    public class GetAgentProfileHoldChipTranListRt : BaseListRt {
        [DataMember]
        public int pCompNo { get; set; }
        [DataMember]
        public string pAgentCodeIn { get; set; }
        [DataMember]
        public string pRefNo { get; set; }
        [DataMember]
        public DateTime? pStartDate { get; set; }
        [DataMember]
        public DateTime? pEndDate { get; set; }
        [DataMember]
        public string pHoldStatus { get; set; }
    }
}
