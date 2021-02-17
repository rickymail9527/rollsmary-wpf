using RollsMary.Data.DataContext.SUNERP.RollingContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Rolling {
    [DataContract]
    public class GetProgramCentreAgentRp : BaseListRp {
        [DataMember]
        public List<GetProgramCentreAgentResult> wLst { get; set; }
    }
}
