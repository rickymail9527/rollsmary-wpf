using RollsMary.Data.DataContext.PitPadContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.PitPad {
    [DataContract]
    public class GetVersionRp :BaseListRp {
        [DataMember]
        public List<GetVersionResult> wLst { get; set; }
    }
}