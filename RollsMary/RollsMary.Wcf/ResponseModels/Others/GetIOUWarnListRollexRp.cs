using RollsMary.Data.DataContext.OthersContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Others {
    public class GetIOUWarnListRollexRp : BaseListRp {
        [DataMember]
        public List<GetIOUWarnListRollexResult> wLst { get; set; }
    }
}