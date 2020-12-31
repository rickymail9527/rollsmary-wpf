using RollsMary.Data.DataContext.OperateDbContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.OperateDb {
    [DataContract]
    public class GetSMSRp : BaseListRp{
        [DataMember]
        public List<GetSMSResult> wLst { get; set; }
    }
}