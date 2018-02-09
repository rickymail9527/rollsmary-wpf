using RollsMary.Data.DataContext.TelebetContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Telebet {
    public class GetTelebetRollingRequestRp : BaseListRp {
        [DataMember]
        public List<GetTelebetRollingRequestResult> wLst { get; set; }

    }
}