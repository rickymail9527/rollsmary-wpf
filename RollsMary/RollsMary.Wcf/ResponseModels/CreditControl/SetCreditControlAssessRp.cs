using RollsMary.Data.DataContext.CreditControlContext;
using System.Runtime.Serialization;
using System.Collections.Generic;

namespace RollsMary.Wcf.ResponseModels.CreditControl {

    [DataContract]
    public class SetCreditControlAssessRp : BaseListRp {

        [DataMember]
        public List<SetCreditControlAssessResult> wLst { get; set; }
    }
}