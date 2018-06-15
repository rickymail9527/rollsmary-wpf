using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Others {
    [DataContract]
    public class GetGiftTran_ByAgentCodeInRt : BaseListRt {

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public long? pEventDtlRid { get; set; }
    }
}
