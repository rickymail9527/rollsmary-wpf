using RollsMary.Data.DataContext.PlaceContext;

using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Place {

    [DataContract]
    public class GetSMSCustWinLossRp : BaseListRp {

        [DataMember]
        public List<GetSMSCustWinLossResult> wLst { get; set; }
    }
}