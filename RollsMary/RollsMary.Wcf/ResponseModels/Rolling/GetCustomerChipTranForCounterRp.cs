using RollsMary.Data.DataContext.RollingContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Rolling {
    [DataContract]
    public class GetCustomerChipTranForCounterRp  : BaseListRp{
        [DataMember]
        public List<GetCustomerChipTranForCounterResult> wLst { get; set; }
    }
}