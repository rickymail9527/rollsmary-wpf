using RollsMary.Data.DataContext.OthersContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Others {
    public class GetRemittanceTranListRp : BaseListRp {
        [DataMember]
        public List<GetRemittanceTranListResult> wLst { get; set; }
    }
}