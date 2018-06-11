using RollsMary.Share.Model;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.PitPad {

    [DataContract]
    public class SetFloorPlanSeatRt : BaseListRt {

        [DataMember]
        public List<FloorPlanSeatModel> pLst { get; set; }
    }
}