using RollsMary.Data.DataContext.SUNERP.MarkerContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Marker {
    [DataContract]
    public class GetInstantRebateApplication_ByAgentCodeInRp : BaseListRp{
        [DataMember]
        public List<GetInstantRebateApplication_ByAgentCodeInResult> wLst { get; set; }
    }
}