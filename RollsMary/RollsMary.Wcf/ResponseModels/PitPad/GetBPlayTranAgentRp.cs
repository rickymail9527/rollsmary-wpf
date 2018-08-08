using RollsMary.Data.DataContext.PitPadContext;

using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.PitPad {

    [DataContract]
    public class GetBPlayTranAgentRp : BaseListRp {

        [DataMember]
        public List<GetBPlayTranAgent_PLACEResult> wLst { get; set; }
    }
}