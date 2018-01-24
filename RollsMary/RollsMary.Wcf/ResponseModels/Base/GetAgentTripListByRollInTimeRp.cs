using RollsMary.Data.DataContext.BaseContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Base {

    [DataContract]
    public class GetAgentTripListByRollInTimeRp : BaseListRp {

        [DataMember]
        public List<GetAgentTripListByRollInTimeResult> wLst { get; set; }
    }
}