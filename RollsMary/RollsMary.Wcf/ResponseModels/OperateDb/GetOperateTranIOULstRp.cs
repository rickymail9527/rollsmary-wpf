using System.Runtime.Serialization;
using System.Collections.Generic;
using RollsMary.Data.DataContext.OperateDbContext;

namespace RollsMary.Wcf.ResponseModels.OperateDb {
    [DataContract]
    public class GetOperateTranIOULstRp : BaseListRp {
        [DataMember]
        public List<GetOperateTranIOULstResult> wLst { get; set; }
    }
}