using RollsMary.Data.DataContext.RollingContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Rolling {
    [DataContract]
    public class GetSpecialIOUTranForCounterRp : BaseListRp{
        [DataMember]
        public List<GetSpecialIOUTranForCounterResult> wList { get; set; }
    }
}