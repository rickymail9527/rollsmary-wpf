using RollsMary.Data.DataContext.CreditControlContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.CreditControl {

    [DataContract]
    public class GetCreditControlLabelDisplay_ByAgentCodeInRp : BaseListRp {

        [DataMember]
        public List<GetCreditControlLabelDisplay_ByAgentCodeInResult> wLst { get; set; }
    }
}