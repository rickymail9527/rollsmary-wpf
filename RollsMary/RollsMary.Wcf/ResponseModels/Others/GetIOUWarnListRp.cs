using RollsMary.Data.DataContext.OthersContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Others {
    public class GetIOUWarnListRp : BaseListRp {
        [DataMember]
        public List<GetIOUWarnListResult> wLst { get; set; }
    }
}