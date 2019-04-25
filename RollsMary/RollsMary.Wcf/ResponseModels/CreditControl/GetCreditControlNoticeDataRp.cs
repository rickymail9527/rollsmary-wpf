using RollsMary.Data.DataContext.CreditControlContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.CreditControl {

    [DataContract]
    public class GetCreditControlNoticeDataRp : BaseListRp {

        [DataMember]
        public List<GetCreditControlNoticeDataResult> wLst { get; set; }
    }
}