using RollsMary.Data.DataContext.PlaceContext;

using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Place {

    [DataContract]
    public class GetOperateTranDtl_PLACERp : BaseListRp {
        [DataMember]
        public List<GetOperateTranDtl_PLACEResult> wLst { get; set; }
    }
}