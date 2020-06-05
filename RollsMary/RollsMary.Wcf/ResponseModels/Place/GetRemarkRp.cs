using RollsMary.Data.DataContext.PlaceContext;

using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Place {

    [DataContract]
    public class GetRemarkRp : BaseListRp {

        [DataMember]
        public List<GetRemark_PLACEResult> wLst { get; set; }
    }
}