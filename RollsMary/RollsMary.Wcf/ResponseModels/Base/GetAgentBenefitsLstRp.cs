using RollsMary.Data.DataContext.SUNERP.BaseContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Base {
    public class GetAgentBenefitsLstRp : BaseListRp {
        [DataMember]
        public List<GetAgentBenefitsLstResult> wLst { get; set; }
    }
}