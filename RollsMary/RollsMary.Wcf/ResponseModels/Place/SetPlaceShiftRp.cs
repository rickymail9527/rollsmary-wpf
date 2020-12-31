using System;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Place {

    [DataContract]
    public class SetPlaceShiftRp : BaseRp {
        [DataMember]
        public DateTime? wShiftDate { get; set; }
    }
}