using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.OperateDb {
    [DataContract]
    public class GetUsrListForOperateRp : BaseListRp {

        [DataMember]
        public List<Data.WS_OP.OP_GetUsrListForOperateResult> wLst { get; set; }
    }
}