using RollsMary.Data.DataContext.OperateDbContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.OperateDb {
    [DataContract]
    public class GetCustomerFilterRp : BaseListRp {
        [DataMember]
        public List<GetCustomerFilterResult> wLst { get; set; }
    }
}
