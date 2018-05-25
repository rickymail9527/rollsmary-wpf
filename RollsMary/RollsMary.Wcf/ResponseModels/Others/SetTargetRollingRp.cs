using RollsMary.Data.DataContext.OthersContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Others {
    [DataContract]
    public class SetTargetRollingRp : BaseListRp {
        [DataMember]
        public List<SetTargetRollingResult> wLst { get; set; }
    }
}