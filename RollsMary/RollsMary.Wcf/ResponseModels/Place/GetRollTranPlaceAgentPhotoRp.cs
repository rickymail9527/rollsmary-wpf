using RollsMary.Data.DataContext.PlaceContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Place {
    [DataContract]
    public class GetRollTranPlaceAgentPhotoRp : BaseListRp {
        [DataMember]
        public List<GetRollTranPlaceAgentPhotoResult> wLst { get; set; }
    }
}