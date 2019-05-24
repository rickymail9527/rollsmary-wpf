using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Marketing {
    [DataContract]
    public class GetTripListRt : BaseListRt {
        [DataMember]
        public string pAgentCodeIn { get; set; }
        [DataMember]
        public string pTripTitle { get; set; }
        [DataMember]
        public string pLocationGrp { get; set; }
        [DataMember]
        public char? pStatus { get; set; }
        [DataMember]
        public string pLineGrp { get; set; }
        [DataMember]
        public DateTime? pFromDateTime { get; set; }
        [DataMember]
        public DateTime? pToDateTime { get; set; }


    }
}
