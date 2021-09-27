using RollsMary.Data.DataContext.CreditControlContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.CreditControl {

    [DataContract]
    public class GetCreditControlBookmarkRp : BaseListRp {

        [DataMember]
        public List<GetCreditControlBookmarkResult> wLst { get; set; }
    }
}