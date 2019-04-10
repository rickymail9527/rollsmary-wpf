using RollsMary.Data.DataContext.CreditControlContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.CreditControl {

    [DataContract]
    public class GetCreditControlNotice_ByAgentCodeInRp : BaseListRp {

        [DataMember]
        public List<GetCreditControlNotice_ByAgentCodeInResult> wLst { get; set; }
    }
}