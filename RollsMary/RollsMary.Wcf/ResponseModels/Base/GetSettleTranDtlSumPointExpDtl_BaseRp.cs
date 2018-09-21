using System.Collections.Generic;
using System.Runtime.Serialization;
using RollsMary.Data.DataContext.BaseContext;

namespace RollsMary.Wcf.ResponseModels.Base {

    [DataContract]
    public class GetSettleTranDtlSumPointExpDtl_BaseRp : BaseListRp {

        [DataMember]
        public List<GetSettleTranDtlSumPointExpDtl_BaseResult> wLst { get; set; }
    }
}