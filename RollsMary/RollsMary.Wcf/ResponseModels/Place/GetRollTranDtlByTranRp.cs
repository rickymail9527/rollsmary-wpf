using RollsMary.Data.DataContext.PlaceContext;

using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Place {

    [DataContract]
    public class GetRollTranDtlByTranRp : BaseListRp {

        [DataMember]
        public List<GetRollTranDtlByTranResult> wLst { get; set; }
    }
}