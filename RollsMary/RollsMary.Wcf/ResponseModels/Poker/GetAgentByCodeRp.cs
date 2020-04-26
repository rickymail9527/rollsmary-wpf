using RollsMary.Data.DataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Poker {
    [DataContract]
    public class GetAgentByCodeRp : BaseListRp {
        [DataMember]
        public List<GetAgentByCodeResult> wLst { get; set; }
    }
}