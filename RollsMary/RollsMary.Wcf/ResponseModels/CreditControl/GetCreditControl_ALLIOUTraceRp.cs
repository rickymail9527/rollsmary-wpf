using RollsMary.Data.DataContext.CreditControlContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.CreditControl {

    [DataContract]
    public class GetCreditControl_AllIOUTraceRp : BaseListRp {

        [DataMember]
        public List<GetCreditControl_AllIOUTraceResult> wLst { get; set; }
    }
}