using RollsMary.Data.DataContext.OperateDbContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.OperateDb {

    [DataContract]
    public class OP_GetAllShiftUserRp : BaseListRp {

        [DataMember]
        public List<Data.WS_OP.OP_GetAllShiftUserResult> wLst { get; set; }
    }
}