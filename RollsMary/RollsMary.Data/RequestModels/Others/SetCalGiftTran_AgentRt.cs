using System;
using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Others {
    [DataContract]
    public class SetCalGiftTran_AgentRt : BaseListRt {

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public long? pEventDtlRid { get; set; }
    }
}
