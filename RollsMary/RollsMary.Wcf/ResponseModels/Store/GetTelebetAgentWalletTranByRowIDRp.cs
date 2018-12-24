using RollsMary.Data.DataContext.StoreContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Store {
    [DataContract]
    public class GetTelebetAgentWalletTranByRowIDRp : BaseListRp {
        [DataMember]
        public List<GetTelebetAgentWalletTranByRowIDResult> wLst { get; set; }
    }
}