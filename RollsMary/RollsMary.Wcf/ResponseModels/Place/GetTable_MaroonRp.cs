using RollsMary.Data.DataContext.PlaceContext;

using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Place {

    [DataContract]
    public class GetTable_MaroonRp : BaseListRp {

        [DataMember]
        public List<GetTable_MaroonResult> wLst { get; set; }
    }
}