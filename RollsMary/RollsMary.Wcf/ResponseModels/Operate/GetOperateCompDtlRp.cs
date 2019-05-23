using RollsMary.Data.DataContext.OperateContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Operate {

    [DataContract]
    public class GetOperateCompDtlRp : BaseListRp {

        [DataMember]
        public List<GetOperateCompDtlResult> wLst { get; set; }
    }
}