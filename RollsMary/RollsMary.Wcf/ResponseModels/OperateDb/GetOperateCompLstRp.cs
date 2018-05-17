using RollsMary.Data.DataContext.OperateDbContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.OperateDb {
    [DataContract]
    public class GetOperateCompLstRp : BaseListRp {
        [DataMember]
        public List<GetOperateCompLstResult> wLst { get; set; }
    }
}