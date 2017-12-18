using RollsMary.Data.DataContext.PlaceContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Place {
    public class GetCustWinLossTranByCompV2Rp : BaseListRp {
        [DataMember]
        public List<GetCustWinLossTranByCompV2Result> wLst { get; set; }
    }
}