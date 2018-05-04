using RollsMary.Data.DataContext.BaseContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Base {
    [DataContract]
    public class GetAccountingSummaryValuesRp : BaseListRp {
        [DataMember]
        public List<GetAccountingSummaryValuesResult> wLst { get; set; }
    }
}