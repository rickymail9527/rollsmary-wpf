using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Others {
    [DataContract]
    public class GetEvent_ByExpireDtRt : BaseListRt {
        [DataMember]
        public string pName { get; set; }

        [DataMember]
        public DateTime? pCheckDate { get; set; }

        [DataMember]
        public string pStatus { get; set; }

        [DataMember]
        public string pShowExpired { get; set; }
    }
}
