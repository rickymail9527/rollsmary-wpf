using RollsMary.Data.DataContext.AgentContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Agent {
    [DataContract]
    public class SetCustomerMemberClubRt : BaseListRt {
        [DataMember]
        public List<GetCustomerMemberClubResult> pData { get; set; }
    }
}
