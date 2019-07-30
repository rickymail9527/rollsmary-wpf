using RollsMary.Data.DataContext.PlaceContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Place {
    [DataContract]
    public class GetOpenTranRequestDtlLstRp : BaseListRp {
        [DataMember]
        public List<GetOpenTranRequestDtlLstResult> wLst { get; set; }
    }
}