using RollsMary.Data.DataContext.PlaceContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Place {
    [DataContract]
    public class GetAgentTripListByRollInTimeRp : BaseListRp {
        [DataMember]
        public List<GetAgentTripListByRollInTimeResult> wLst { get; set; }
    }
}