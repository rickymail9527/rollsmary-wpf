using System.Collections.Generic;
using System.Runtime.Serialization;


namespace RollsMary.Wcf.ResponseModels.PitPad {
    [DataContract]
    public class CheckPlaceShiftRp : BaseListRp {
        [DataMember]
        public bool wIsCheck { get; set; }
    }
}