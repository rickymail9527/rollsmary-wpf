using RollsMary.Data.DataContext.CreditControlContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.CreditControl {

    [DataContract]
    public class GetCreditControl_CapitalTran_DtlRp : BaseListRp {

        [DataMember]
        public List<GetCreditControl_CapitalTran_DtlResult> wLst { get; set; }
    }
}