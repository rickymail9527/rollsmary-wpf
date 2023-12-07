
using RollsMary.Data.DataContext.CreditControlContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.CreditControl {

    [DataContract]
    public class GetCreditControlAgent_PenaltyRp : BaseListRp {

        [DataMember]
        public List<GetCreditControlAgent_PenaltyResult> wLst { get; set; }
    }
}