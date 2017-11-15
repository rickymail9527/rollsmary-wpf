using RollsMary.Data.DataContext.PlaceContext;

using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Place {

    [DataContract]
    public class GetCustomerByAgentCodeInRp : BaseListRp {

        [DataMember]
        public List<GetCustomerByAgentCodeInResult> wLst { get; set; }
    }
}