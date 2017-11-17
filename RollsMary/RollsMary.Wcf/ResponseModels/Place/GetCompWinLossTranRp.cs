using RollsMary.Data.DataContext.PlaceContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Place {
    [DataContract]
    public class GetCompWinLossTranRp : BaseListRp {
        [DataMember]
        public List<GetCompWinLossTranResult> wLst { get; set; }
    }
}