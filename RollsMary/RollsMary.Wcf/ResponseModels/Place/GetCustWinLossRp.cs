using RollsMary.Data.DataContext.PlaceContext;

using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Place {

    [DataContract]
    public class GetCustWinLossRp : BaseListRp {

        [DataMember]
        public List<GetCustWinLoss_PLACEResult> wLst { get; set; }
    }
}