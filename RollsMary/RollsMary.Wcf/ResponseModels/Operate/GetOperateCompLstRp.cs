using RollsMary.Data.DataContext.OperateContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Operate {
    [DataContract]
    public class GetOperateCompLstRp : BaseListRp {
        [DataMember]
        public List<GetOperateCompLstResult> wLst { get; set; }
    }
}