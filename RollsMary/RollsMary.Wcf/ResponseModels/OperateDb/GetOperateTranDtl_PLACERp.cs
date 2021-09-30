using RollsMary.Data.DataContext.OperateDbContext;

using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.OperateDb {

    [DataContract]
    public class GetOperateTranDtl_PLACERp : BaseListRp {
        [DataMember]
        public List<GetOperateTranDtl_PLACEResult> wLst { get; set; }
    }
}