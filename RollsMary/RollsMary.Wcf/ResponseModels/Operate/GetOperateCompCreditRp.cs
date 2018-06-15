using RollsMary.Data.DataContext.OperateContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Operate {
    [DataContract]
    public class GetOperateCompCreditRp : BaseListRp {
        [DataMember]
        public List<GetOperateCompCreditResult> wLst { get; set; }
    }
}