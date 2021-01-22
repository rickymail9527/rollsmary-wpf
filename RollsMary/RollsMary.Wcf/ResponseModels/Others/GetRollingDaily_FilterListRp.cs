using RollsMary.Data.DataContext.OthersContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Others {
    [DataContract]
    public class GetRollingDaily_FilterListRp : BaseListRp {
        [DataMember]
        public List<GetRollingDaily_FilterListResult> wLst { get; set; }
    }
}