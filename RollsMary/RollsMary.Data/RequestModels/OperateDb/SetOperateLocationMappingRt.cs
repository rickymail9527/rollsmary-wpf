using RollsMary.Data.DataContext.OperateDbContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.OperateDb {
    [DataContract]
    public class SetOperateLocationMappingRt : BaseListRt {

        [DataMember]
        public List<GetOperateLocationMappingResult> pLst { get; set; }
    }
}
