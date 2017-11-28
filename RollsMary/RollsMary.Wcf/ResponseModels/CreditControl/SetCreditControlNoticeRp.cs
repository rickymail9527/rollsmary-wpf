using RollsMary.Data.DataContext.CreditControlContext;
using System.Runtime.Serialization;
using System.Collections.Generic;

namespace RollsMary.Wcf.ResponseModels.CreditControl {

    [DataContract]
    public class SetCreditControlNoticeRp : BaseListRp {

        [DataMember]
        public List<SetCreditControlNoticeResult> wLst { get; set; }
    }
}