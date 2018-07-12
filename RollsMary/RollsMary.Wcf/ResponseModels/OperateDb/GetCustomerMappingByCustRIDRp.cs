using RollsMary.Data.DataContext.OperateDbContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.OperateDb {
    [DataContract]
    public class GetCustomerMappingByCustRIDRp : BaseListRp {

        [DataMember]
        public List<GetCustomerMappingByCustRIDResult> wLst { get; set; }

    }
}