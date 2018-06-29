using RollsMary.Data.DataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.VIP {
    [DataContract]
    public class GetVIPPersonAgentByVIPPersonRidRp : BaseRp {
        [DataMember]
        public List<GetVIPPersonAgentByVIPPersonRidResult> wLst { get; set; }
    }
}