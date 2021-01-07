using RollsMary.Data.DataContext.OperateDbContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.OperateDb {
    [DataContract]
    public class GetCustomerMappingLstRp : BaseListRp {

        [DataMember]
        public List<GetCustomerMappingLstResult> wLst { get; set; }

    }
}