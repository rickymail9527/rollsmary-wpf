using System.Collections.Generic;
using System.Runtime.Serialization;
using RollsMary.Data.DataContext.StoreContext;

namespace RollsMary.Wcf.ResponseModels.Store {

    [DataContract]
    public class GetChipIIOURefNo_ByAgentRp : BaseListRp {

        [DataMember]
        public List<GetChipIIOURefNo_ByAgentResult> wLst { get; set; }
    }
}