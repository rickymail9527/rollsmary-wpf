using RollsMary.Data.DataContext.CreditControlContext;
using System.Runtime.Serialization;
using System.Collections.Generic;

namespace RollsMary.Wcf.ResponseModels.CreditControl {

    [DataContract]
    public class SetCreditControlDocRp : BaseListRp {

        [DataMember]
        public List<SetCreditControlDocResult> wLst { get; set; }
    }
}