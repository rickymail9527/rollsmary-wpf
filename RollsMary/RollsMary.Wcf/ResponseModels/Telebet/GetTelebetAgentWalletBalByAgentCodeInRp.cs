using RollsMary.Data.DataContext.TelebetContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Telebet {
    [DataContract]
    public class GetTelebetAgentWalletBalByAgentCodeInRp : BaseListRp {
        [DataMember]
        public List<GetTelebetAgentWalletBalByAgentCodeInResult> wLst { get; set; }
    }
}