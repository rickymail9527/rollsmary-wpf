using RollsMary.Data.DataContext.PlaceContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Place {
    [DataContract]
    public class GetCustWinLossReadingRp : BaseListRp {
        [DataMember]
        public List<GetCustWinLossReadingResult> wLst { get; set; }
    }
}