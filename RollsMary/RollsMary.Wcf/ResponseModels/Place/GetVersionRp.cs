using RollsMary.Data.DataContext.PlaceContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Place {
    [DataContract]
    public class GetVersionRp :BaseListRp {
        [DataMember]
        public List<GetVersionResult> wLst { get; set; }
    }
}