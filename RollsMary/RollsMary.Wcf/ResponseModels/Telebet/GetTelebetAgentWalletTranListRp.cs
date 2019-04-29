using RollsMary.Data.DataContext.TelebetContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Telebet {
    [DataContract]
    public class GetTelebetAgentWalletTranListRp : BaseListRp {
        [DataMember]
        public List<GetTelebetAgentWalletTranListResult> wLst { get; set; }
    }
}