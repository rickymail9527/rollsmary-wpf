using RollsMary.Data.DataContext.PlaceContext;
using System.Collections.Generic;
using System.Runtime.Serialization;


namespace RollsMary.Wcf.ResponseModels.Place {
    [DataContract]
    public class GetRollTranInForPlaceByCageV2Rp : BaseListRp {
        [DataMember]
        public List<GetRollTranInForPlaceByCageV2Result> wLst { get; set; }
    }
}