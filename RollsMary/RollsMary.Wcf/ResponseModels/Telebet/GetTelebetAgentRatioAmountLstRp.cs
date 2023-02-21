

using System.Collections.Generic;
using System.Runtime.Serialization;
using RollsMary.Data.DataContext.SUNERP.TelebetContext;


namespace RollsMary.Wcf.ResponseModels.Telebet {
    [DataContract]
    public class GetTelebetAgentRatioAmountLstRp : BaseListRp {
        [DataMember]
        public List<GetTelebetAgentRatioAmountLstResult> wLst { get; set; }
    }
}
