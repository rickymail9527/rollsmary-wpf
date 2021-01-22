using RollsMary.Data.DataContext.PlaceContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Place {

    [DataContract]
    public class GetAgentAuthByCodeInRp : BaseListRp {

        [DataMember]
        public List<GetAgentAuthByCodeInResult> wLst { get; set; }
    }
}