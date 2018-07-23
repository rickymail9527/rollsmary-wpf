using RollsMary.Data.DataContext.PlaceContext;

using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Place {

    [DataContract]
    public class GetCustWinLossTranByCustomerRp : BaseListRp {

        [DataMember]
        public List<GetCustWinLossTranByCustomerResult> wLst { get; set; }
    }
}