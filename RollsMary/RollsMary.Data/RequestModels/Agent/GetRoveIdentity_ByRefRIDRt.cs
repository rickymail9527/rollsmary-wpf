using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Agent {

    [DataContract]
    public class GetRoveIdentity_ByRefRIDRt : BaseListRt {

        [DataMember]
        public string pRefRID { get; set; }
        [DataMember]
        public string pIDNo { get; set; }
        [DataMember]
        public DateTime? pDate { get; set; }
        [DataMember]
        public string pType { get; set; }

    }
}