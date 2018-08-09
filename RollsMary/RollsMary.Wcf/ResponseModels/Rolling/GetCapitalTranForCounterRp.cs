using RollsMary.Data.DataContext.RollingContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Rolling {
    [DataContract]
    public class GetCapitalTranForCounterRp :BaseListRp {
        [DataMember]
        public List<GetCapitalTranForCounterResult> wList { get; set; }
    }
}