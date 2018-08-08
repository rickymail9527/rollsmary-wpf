
using RollsMary.Data.DataContext.PitPadContext;

using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.PitPad {

    [DataContract]
    public class GetFloorPlanRp : BaseListRp {

        [DataMember]
        public List<GetFloorPlanResult> wLst { get; set; }
    }
}