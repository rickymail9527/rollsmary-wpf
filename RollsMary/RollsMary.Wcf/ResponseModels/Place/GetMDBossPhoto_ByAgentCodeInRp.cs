using RollsMary.Data.DataContext.PlaceContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Place {
    [DataContract]
    public class GetMDBossPhoto_ByAgentCodeInRp : BaseListRp {
        [DataMember]
        public List<GetMDBossPhoto_ByAgentCodeInResult> wLst { get; set; }
    }
}