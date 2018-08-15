using RollsMary.Data.DataContext.PlaceContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Place {
    [DataContract]
    public class GetOpenTranRequestLstRp : BaseListRp {
        [DataMember]
        public List<GetOpenTranRequestLstResult> wLst { get; set; }
    }
}