using RollsMary.Data.DataContext.PlaceContext;

using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Place {

    [DataContract]
    public class GetBPlayTranAgentRp : BaseListRp {

        [DataMember]
        public List<GetBPlayTranAgent_PLACEResult> wLst { get; set; }
    }
}