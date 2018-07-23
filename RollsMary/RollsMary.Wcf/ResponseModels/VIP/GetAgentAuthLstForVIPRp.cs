using RollsMary.Data.DataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.VIP {
    [DataContract]
    public class GetAgentAuthLstForVIPRp : BaseRp {
        [DataMember]
        public List<GetAgentAuthLstForVIPResult> wLst { get; set; }
    }
}