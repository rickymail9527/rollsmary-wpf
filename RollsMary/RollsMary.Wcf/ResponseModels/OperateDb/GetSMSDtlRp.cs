using RollsMary.Data.DataContext.OperateDbContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.OperateDb {
    [DataContract]
    public class GetSMSDtlRp : BaseListRp{
        [DataMember]
        public List<GetSMSDtlResult> wLst { get; set; }

    }
}