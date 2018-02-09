using RollsMary.Data.DataContext.OperateDbContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.OperateDb {
    [DataContract]
    public class SetOperateTranSectionTempRt : BaseListRt {
        [DataMember]
        public List<GetOperateTranSectionTempResult> pLst;
        [DataMember]
        public List<GetOperateTranCompLstResult> pCompLst;
    }
}

