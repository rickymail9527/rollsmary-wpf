
using RollsMary.Data.DataContext.PlaceContext;

using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Place {

    [DataContract]
    public class GetCustWinLossRemarkRp : BaseListRp {

        [DataMember]
        public List<GetCustWinLossRemarkResult> wLst { get; set; }
    }
}