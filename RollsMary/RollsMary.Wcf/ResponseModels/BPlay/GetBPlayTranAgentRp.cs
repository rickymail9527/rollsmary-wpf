using RollsMary.Data.DataContext.BPlayDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.BPlay {

    [DataContract]
    public class GetBPlayTranAgentRp : BaseListRp {

        [DataMember]
        public List<GetBPlayTranAgentResult> wLst { get; set; }
    }
}