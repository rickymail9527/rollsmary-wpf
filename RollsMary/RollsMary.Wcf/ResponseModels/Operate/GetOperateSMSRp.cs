using RollsMary.Data.DataContext.OperateContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Operate {
    [DataContract]
    public class GetOperateSMSRp: BaseListRp {
        [DataMember]
        public List<GetOperateSMSResult> wLst { get; set; }
    }
}