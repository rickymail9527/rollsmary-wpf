using System.Collections.Generic;
using System.Runtime.Serialization;
using RollsMary.Data.DataContext.SUNERP.TelebetContext;
using RollsMary.Data.DataContext.TelebetContext;

namespace RollsMary.Wcf.ResponseModels.Telebet {

    [DataContract]
    public class GetMarkerListForOrderingRp : BaseListRp {

        [DataMember]
        public List<GetMarkerListForOrderingResult> wLst { get; set; }
    }
}
