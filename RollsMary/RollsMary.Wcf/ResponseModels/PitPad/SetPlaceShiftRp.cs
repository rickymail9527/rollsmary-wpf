using System;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.PitPad {

    [DataContract]
    public class SetPlaceShiftRp : BaseRp {
        [DataMember]
        public DateTime? wShiftDate { get; set; }
    }
}