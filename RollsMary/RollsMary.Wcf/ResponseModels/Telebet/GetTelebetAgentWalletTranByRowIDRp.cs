using RollsMary.Data.DataContext.TelebetContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Telebet {
    [DataContract]
    public class GetTelebetAgentWalletTranByRowIDRp : BaseListRp {
        [DataMember]
        public List<GetTelebetAgentWalletTranByRowIDResult> wLst { get; set; }
    }
}