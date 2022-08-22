using RollsMary.Data.DataContext.StoreContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Store {

    [DataContract]
    public class GetChipTranMapping_ByAgentRp : BaseListRp {

        [DataMember]
        public List<GetChipTranMapping_ByAgentResult> wLst { get; set; }
    }
}