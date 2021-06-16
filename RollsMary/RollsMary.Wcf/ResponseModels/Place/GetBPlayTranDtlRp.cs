using RollsMary.Data.DataContext.PlaceContext;

using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Place {

    [DataContract]
    public class GetBPlayTranDtlRp : BaseListRp {

        [DataMember]
        public List<GetBPlayTranDtl_PLACEResult> wLst { get; set; }
    }
}