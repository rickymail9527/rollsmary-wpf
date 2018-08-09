using RollsMary.Data.DataContext.PlaceContext;

using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Place {

    [DataContract]
    public class GetIOURp : BaseListRp {

        [DataMember]
        public List<GetIOU_PLACEResult> wLst { get; set; }
    }
}