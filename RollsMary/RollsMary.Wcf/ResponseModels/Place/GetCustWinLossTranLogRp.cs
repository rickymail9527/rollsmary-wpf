using RollsMary.Data.DataContext.PlaceContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Place {
    [DataContract]
    public class GetCustWinLossTranLogRp : BaseListRp {
        [DataMember]
        public List<GetCustWinLossTranLogResult> wLst { get; set; }
    }
}