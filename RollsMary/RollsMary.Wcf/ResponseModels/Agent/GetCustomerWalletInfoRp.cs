using RollsMary.Data.DataContext.AgentContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Agent {
    public class GetCustomerWalletInfoRp : BaseListRp {

        [DataMember]
        public List<GetCustomerWalletInfoResult> wLst { get; set; }
    }
}