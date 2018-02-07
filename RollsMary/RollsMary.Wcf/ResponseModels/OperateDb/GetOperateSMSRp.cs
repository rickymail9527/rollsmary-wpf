using RollsMary.Data.DataContext.OperateDbContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.OperateDb {
    [DataContract]
    public class GetOperateSMSRp: BaseListRp {
        [DataMember]
        public List<GetOperateSMSResult> wLst { get; set; }
    }
}