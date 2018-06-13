using RollsMary.Data.DataContext.StoreContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Store {
    [DataContract]
    public class GetCapitalTran_ByAgent_GroupMRp : BaseListRp {
        [DataMember]
        public List<GetCapitalTran_ByAgent_GroupMResult> wLst { get; set; }
    }
}