using System.Collections.Generic;
using System.Runtime.Serialization;
using RollsMary.Data.DataContext.MarkerContext;

namespace RollsMary.Wcf.ResponseModels.Marker {
    [DataContract]
    public class GetIOUBonusWorkListRp :BaseListRp {
        [DataMember]
        public List<GetIOUBonusWorkListResult> wLst { get; set; }
    }
}