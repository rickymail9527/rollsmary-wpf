using RollsMary.Data.DataContext.CreditControlContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.CreditControl {

    [DataContract]
    public class GetCapitalTranDtl_ByCompRp : BaseListRp {

        [DataMember]
        public List<GetCapitalTranDtl_ByCompResult> wLst { get; set; }
    }
}