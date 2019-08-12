using RollsMary.Data.DataContext.PlaceContext;

using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Place {

    [DataContract]
    public class GetCustWinLossStaffRp : BaseListRp {

        [DataMember]
        public List<GetCustWinLossStaffResult> wLst { get; set; }
    }
}