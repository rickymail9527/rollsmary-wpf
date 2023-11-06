using RollsMary.Data.DataContext.PlaceContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Place {

    [DataContract]
    public class GetCustWinLossDtl_DraftRp : BaseListRp {
        [DataMember]
        public List<GetCustWinLossDtl_DraftResult> wLst { get; set; }

    }
}