using RollsMary.Data.DataContext.PitPadContext;

using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.PitPad {
    [DataContract]
    public class GetRemark_InReading_PLACERp : BaseListRp {
        [DataMember]
        public List<GetRemark_InReading_PLACEResult> wLst { get; set; }
    }
}