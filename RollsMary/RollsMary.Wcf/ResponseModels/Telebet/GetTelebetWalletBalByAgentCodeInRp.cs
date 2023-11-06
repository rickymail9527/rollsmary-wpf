using RollsMary.Data.DataContext.SUNERP.TelebetContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Telebet {
    [DataContract]
    public class GetTelebetWalletBalByAgentCodeInRp : BaseListRp {
        [DataMember]
        public List<GetTelebetWalletBalByAgentCodeInResult> wLst { get; set; }
    }
}