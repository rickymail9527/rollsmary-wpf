using System.Collections.Generic;
using System.Runtime.Serialization;
using RollsMary.Data.DataContext.MarkerContext;

namespace RollsMary.Wcf.ResponseModels.Marker {
    [DataContract]
    public class GetAgentCapitalRp : BaseListRp {
        [DataMember]
        public List<GetAgentCapitalResult> wLst { get; set; }
    }
}