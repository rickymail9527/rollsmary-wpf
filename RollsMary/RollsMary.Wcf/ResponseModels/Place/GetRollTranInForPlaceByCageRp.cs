using RollsMary.Data.DataContext.PlaceContext;

using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Place {

    [DataContract]
    public class GetRollTranInForPlaceByCageRp : BaseListRp {

        [DataMember]
        public List<GetRollTranInForPlaceByCageResult> wLst { get; set; }
    }
}