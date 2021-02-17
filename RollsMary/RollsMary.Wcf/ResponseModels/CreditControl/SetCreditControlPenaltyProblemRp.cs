using RollsMary.Data.DataContext.CreditControlContext;
using System.Runtime.Serialization;
using System.Collections.Generic;

namespace RollsMary.Wcf.ResponseModels.CreditControl {

    [DataContract]
    public class SetCreditControlPenaltyProblemRp : BaseListRp {

        [DataMember]
        public List<SetCreditControlPenaltyProblemResult> wLst { get; set; }
    }
}