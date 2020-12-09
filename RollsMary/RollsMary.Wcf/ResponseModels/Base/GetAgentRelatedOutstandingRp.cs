using RollsMary.Data.DataContext.SUNERP.BaseContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Base {

    [DataContract]
    public class GetAgentRelatedOutstandingRp : BaseListRp {

        [DataMember]
        public List<GetAgentRelatedOutstandingResult> wLst { get; set; }
    }
}