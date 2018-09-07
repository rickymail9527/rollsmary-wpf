using RollsMary.Data.DataContext.OperateDbContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.OperateDb {
    public class GetAllLookUpByTypeLstRp : BaseListRp {

        [DataMember]
        public List<GetAllLookUpByTypeLstResult> wLst { get; set; }

    }
}