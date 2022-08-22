using System.Collections.Generic;
using System.Runtime.Serialization;
using RollsMary.Data.DataContext.StoreContext;

namespace RollsMary.Wcf.ResponseModels.Store {

    [DataContract]
    public class GetAgentChipsByCageRp : BaseListRp {

        [DataMember]
        public List<GetAgentChipsByCageResult> wLst { get; set; }
    }
}