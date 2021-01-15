using RollsMary.Data.DataContext.OperateDbContext;
using System.Collections.Generic;
using System.Runtime.Serialization;


namespace RollsMary.Wcf.ResponseModels.OperateDb {
    public class GetSMSOperateCustStatusRp : BaseListRp {
        [DataMember]
        public List<GetSMSOperateCustStatusResult> wLst { get; set; }

    }
}