using RollsMary.Data.DataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.VIP {
    [DataContract]
    public class GetVIPPersonLstByAgentCodeRp : BaseRp {
        [DataMember]
        public List<GetVIPPersonLstByAgentCodeResult> wLst { get; set; }
    }
}