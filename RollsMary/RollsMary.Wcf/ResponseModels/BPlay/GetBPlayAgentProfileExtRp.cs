using RollsMary.Data.DataContext.SUNERP.BPlaytContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.BPlay {
    [DataContract]
    public class GetBPlayAgentProfileExtRp : BaseListRp {
        [DataMember]
        public List<GetBPlayAgentProfileExtResult> wLst { get; set; }
    }
}