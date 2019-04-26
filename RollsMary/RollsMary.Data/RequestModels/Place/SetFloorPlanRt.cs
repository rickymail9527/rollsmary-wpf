using RollsMary.Data.DataContext.PlaceContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Place {

    [DataContract]
    public class SetFloorPlanRt : BaseListRt {

        [DataMember]
        public List<GetFloorPlanResult> pLst { get; set; }
    }
}