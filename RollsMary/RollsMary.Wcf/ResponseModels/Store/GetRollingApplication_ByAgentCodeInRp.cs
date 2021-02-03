using RollsMary.Data.DataContext.SUNERP.StoreContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Store {
    [DataContract]
    public class GetRollingApplication_ByAgentCodeInRp : BaseListRp{
        [DataMember]
        public List<GetRollingApplication_ByAgentCodeInResult> wLst { get; set; }
    }
}