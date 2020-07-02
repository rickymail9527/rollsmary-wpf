using RollsMary.Data.DataContext.OperateDbContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.OperateDb {
    [DataContract]
    public class GetOperateTranTripLstRp : BaseListRp {

        [DataMember]
        public List<GetOperateTranTripLstResult> wLst { get; set; }

    }
}