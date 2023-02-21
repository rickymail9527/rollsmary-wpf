using RollsMary.Data.DataContext.SUNERP.TelebetContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Telebet {
    [DataContract]
    public class GetTelebetRollingSettleTranRp : BaseListRp {
        [DataMember]
        public List<GetTelebetRollingSettleTranResult> wLst { get; set; }
    }
}