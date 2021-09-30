using RollsMary.Data.DataContext.CreditControlContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.CreditControl {

    [DataContract]
    public class GetCreditControl_FreezeV2Rp : BaseListRp {

        [DataMember]
        public List<GetCreditControl_FreezeV2Result> wLst { get; set; }
    }
}