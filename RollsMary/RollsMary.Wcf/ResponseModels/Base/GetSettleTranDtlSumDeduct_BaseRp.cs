using System.Collections.Generic;
using System.Runtime.Serialization;
using RollsMary.Data.DataContext.BaseContext;

namespace RollsMary.Wcf.ResponseModels.Base {

    [DataContract]
    public class GetSettleTranDtlSumDeduct_BaseRp : BaseListRp {

        [DataMember]
        public List<GetSettleTranDtlSumDeduct_BaseResult> wLst { get; set; }
    }
}