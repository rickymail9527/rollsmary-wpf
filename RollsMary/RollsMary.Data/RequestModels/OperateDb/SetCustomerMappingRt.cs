using RollsMary.Data.DataContext.OperateDbContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.OperateDb {
    [DataContract]
    public class SetCustomerMappingRt : BaseRt {

        [DataMember]
        public List<GetCustomerMappingByCustRIDResult> pLst { get; set; }

    }
}
