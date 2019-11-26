using RollsMary.Data.DataContext.OperateDbContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.OperateDb {
    [DataContract]
    public class GetOperateTranByRefNoRp : BaseListRp {
        [DataMember]
        public List<GetOperateTranByRefNoResult> wLst { get; set; }
    }
}