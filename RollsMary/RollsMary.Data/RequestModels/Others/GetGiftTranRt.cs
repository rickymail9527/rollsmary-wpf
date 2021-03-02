using System;
using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Others {
    [DataContract]
    public class GetGiftTranRt : BaseListRt {

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public long? pEventRid { get; set; }

        [DataMember]
        public string pStatus { get; set; }
        
        [DataMember]
        public string pGiftType { get; set; }
    }
}
