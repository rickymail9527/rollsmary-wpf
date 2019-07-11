using RollsMary.Data.DataContext.CreditControlContext;
using System.Runtime.Serialization;
using System.Collections.Generic;

namespace RollsMary.Wcf.ResponseModels.CreditControl {

    [DataContract]
    public class SetCreditControlBookmarkRp : BaseListRp {

        [DataMember]
        public List<SetCreditControlBookmarkResult> wLst { get; set; }
    }
}