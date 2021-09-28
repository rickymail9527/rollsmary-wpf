using RollsMary.Data.DataContext.CreditControlContext;
using System.Runtime.Serialization;
using System.Collections.Generic;

namespace RollsMary.Wcf.ResponseModels.CreditControl {

    [DataContract]
    public class SetCreditControlContactRp : BaseListRp {

        [DataMember]
        public List<SetCreditControlContactResult> wLst { get; set; }
    }
}