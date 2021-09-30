using System.Collections.Generic;
using System.Runtime.Serialization;
using RollsMary.Data.DataContext.SUNERP.BaseContext;

namespace RollsMary.Wcf.ResponseModels.Base {
    public class GetRecentAgentBenefitsListV2Rp : BaseListRp {
        [DataMember]
        public List<GetRecentAgentBenefitsListV2Result> wLst { get; set; }
    }
}
