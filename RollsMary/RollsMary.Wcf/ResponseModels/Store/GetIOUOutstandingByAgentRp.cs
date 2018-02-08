using System.Collections.Generic;
using System.Runtime.Serialization;
using RollsMary.Data.DataContext.StoreContext;

namespace RollsMary.Wcf.ResponseModels.Store {

    [DataContract]
    public class GetIOUOutstandingByAgentRp : BaseListRp {

        [DataMember]
        public List<GetIOUOutstandingByAgentResult> wLst { get; set; }
    }
}