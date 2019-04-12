using System.Collections.Generic;
using System.Runtime.Serialization;
using RollsMary.Data.DataContext.BaseContext;

namespace RollsMary.Wcf.ResponseModels.Base {

    [DataContract]
    public class GetAgentCustomerList_ByAgentCodeInRp : BaseListRp {

        [DataMember]
        public List<GetAgentCustomerList_ByAgentCodeInResult> wLst { get; set; }
    }
}