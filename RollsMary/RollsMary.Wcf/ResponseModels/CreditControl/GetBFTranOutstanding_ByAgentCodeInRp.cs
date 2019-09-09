using RollsMary.Data.DataContext.CreditControlContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.CreditControl {
    [DataContract]
    public class GetBFTranOutstanding_ByAgentCodeInRp : BaseListRp {

        [DataMember]
        public List<GetBFTranOutstanding_ByAgentCodeInResult> wLst { get; set; }
    }
}