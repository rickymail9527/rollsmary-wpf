using RollsMary.Data.DataContext.PlaceContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Agent {
    [DataContract]
    public class GetAgentTripDtlByTranRp : BaseListRp {
        [DataMember]
        public List<GetAgentTripDtlByTranResult> wLst { get; set; }
    }
}