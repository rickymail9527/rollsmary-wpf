using RollsMary.Data.DataContext.OthersContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Others {
    [DataContract]
    public class GetTargetRollingRp : BaseListRp {
        [DataMember]
        public List<GetTargetRollingResult> wLst { get; set; }
    }
}