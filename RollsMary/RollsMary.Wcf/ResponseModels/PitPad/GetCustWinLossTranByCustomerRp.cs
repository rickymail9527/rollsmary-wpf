using RollsMary.Data.DataContext.PitPadContext;

using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.PitPad {

    [DataContract]
    public class GetCustWinLossTranByCustomerRp : BaseListRp {

        [DataMember]
        public List<GetCustWinLossTranByCustomerResult> wLst { get; set; }
    }
}