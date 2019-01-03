using RollsMary.Data.DataContext.CreditControlContext;
using System.Runtime.Serialization;
using System.Collections.Generic;

namespace RollsMary.Wcf.ResponseModels.CreditControl {

    [DataContract]
    public class SetCreditControlTmpCreditRp : BaseListRp {

        [DataMember]
        public List<SetCreditControlTmpCreditResult> wLst { get; set; }
    }
}