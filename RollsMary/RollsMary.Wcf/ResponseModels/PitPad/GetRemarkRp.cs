using RollsMary.Data.DataContext.PitPadContext;

using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.PitPad {

    [DataContract]
    public class GetRemarkRp : BaseListRp {

        [DataMember]
        public List<GetRemark_PLACEResult> wLst { get; set; }
    }
}