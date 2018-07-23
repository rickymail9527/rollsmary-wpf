using RollsMary.Data.DataContext.OthersContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Others {
    public class GetIOUWarnSMSRp : BaseListRp {
        [DataMember]
        public List<GetIOUWarnSMSResult> wLst { get; set; }
    }
}