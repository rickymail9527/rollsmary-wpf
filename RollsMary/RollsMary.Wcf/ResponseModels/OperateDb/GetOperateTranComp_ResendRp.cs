using RollsMary.Data.DataContext.OperateDbContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.OperateDb {
    [DataContract]
    public class GetOperateTranComp_ResendRp : BaseListRp {

        [DataMember]
        public List<GetOperateTranComp_ResendResult> wLst { get; set; }

    }
}