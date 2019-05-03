using RollsMary.Data.DataContext.PitPadContext;

using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.PitPad {

    [DataContract]
    public class GetLastPlaceShiftRp : BaseListRp {

        [DataMember]
        public List<GetLastPlaceShiftResult> wLst { get; set; }
    }
}