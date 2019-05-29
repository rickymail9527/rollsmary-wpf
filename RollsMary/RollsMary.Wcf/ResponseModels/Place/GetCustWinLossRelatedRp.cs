using RollsMary.Data.DataContext.PlaceContext;

using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Place {

    [DataContract]
    public class GetCustWinLossRelatedRp : BaseListRp {

        [DataMember]
        public List<GetCustWinLoss_RelatedResult> wLst { get; set; }
    }
}