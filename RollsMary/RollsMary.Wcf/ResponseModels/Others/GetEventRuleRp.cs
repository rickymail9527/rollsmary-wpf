using RollsMary.Data.DataContext.OthersContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Others {
    [DataContract]
    public class GetEventRuleRp : BaseListRp {
        [DataMember]
        public List<GetEventRuleResult> wLst { get; set; }
    }
}