using System.Collections.Generic;
using System.Runtime.Serialization;
using RollsMary.Data.DataContext.AgentContext;

namespace RollsMary.Wcf.ResponseModels.Agent {
    [DataContract]
    public class GetCustomerUC_AgentRp : BaseListRp {

        [DataMember]
        public List<GetCustomer_UserControlResult> wCustomerLst { get; set; }
    }
}