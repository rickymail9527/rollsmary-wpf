using RollsMary.Data.DataContext.AgentContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Agent {

    [DataContract]
    public class SetCustomerRt : BaseRt {

        [DataMember]
        public List<GetCustomer_ByRowIDResult> pCustomerData { get; set; }
    }
}