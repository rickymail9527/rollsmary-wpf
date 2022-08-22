using RollsMary.Data.DataContext.PlaceContext;

using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Place {
    [DataContract]
    public class GetRemark_InReading_PLACERp : BaseListRp {
        [DataMember]
        public List<GetRemark_InReading_PLACEResult> wLst { get; set; }
    }
}