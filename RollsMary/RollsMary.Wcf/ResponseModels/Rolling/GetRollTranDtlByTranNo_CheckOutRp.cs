using RollsMary.Data.DataContext.RollingContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Rolling {
    [DataContract]
    public class GetRollTranDtlByTranNo_CheckOutRp : BaseListRp {
        [DataMember]
        public List<GetRollTranDtlByTranNo_CheckOutResult> wLst { get; set; }
    }
}
