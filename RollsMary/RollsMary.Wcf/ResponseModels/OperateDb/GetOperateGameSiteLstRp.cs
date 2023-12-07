using RollsMary.Data.DataContext.OperateDbContext;
using RollsMary.Data.WS_OP;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.OperateDb {

    [DataContract]
    public class GetOperateGameSiteLstRp : BaseListRp {

        [DataMember]
        public List<OP_GetOperateGameSiteLstResult> wLst { get; set; }
    }
}