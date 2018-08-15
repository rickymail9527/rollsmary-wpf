using RollsMary.Data.DataContext.PitPadContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.PitPad {

    [DataContract]
    public class GetCheckActionAuthorityRp : BaseListRp {

        [DataMember]
        public List<GetCheckActionAuthorityResult> wLst { get; set; }
    }
}