using RollsMary.Data.DataContext.PitPadContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.PitPad {

    [DataContract]
    public class GetChipListRp : BaseRp {

        [DataMember]
        public List<GetChipResult> wLst { get; set; }
    }
}