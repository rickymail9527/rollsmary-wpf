using RollsMary.Data.DataContext.PitPadContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.PitPad {
    [DataContract]
    public class SetOpenTranRequestRt : BaseListRt {

        [DataMember]
        public GetOpenTranRequestResult pHdrData { get; set; }

        [DataMember]
        public List<GetOpenTranRequestDtlResult> pDtlData { get; set; }
    }
}
