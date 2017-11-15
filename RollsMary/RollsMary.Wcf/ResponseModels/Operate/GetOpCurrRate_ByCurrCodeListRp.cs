using RollsMary.Data.DataContext.OperateContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Operate {
    [DataContract]
    public class GetOpCurrRate_ByCurrCodeListRp : BaseListRp {
        [DataMember]
        public List<GetOpCurrRate_ByCurrCodeListResult> wLst { get; set; }
    }
}