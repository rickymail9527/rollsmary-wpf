using RollsMary.Data.DataContext.OperateDbContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.OperateDb {
    [DataContract]
    public class GetOperateTableHisListByRefNoRp : BaseListRp {

        [DataMember]
        public List<GetOperateTableHisListByRefNoResult> wLst { get; set; }

    }
}