using RollsMary.Data.DataContext.SUNERP.StoreContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Store {
    [DataContract]
    public class GetProgramCentreAgentRp : BaseListRp {
        [DataMember]
        public List<GetProgramCentreAgentResult> wLst { get; set; }
    }
}
