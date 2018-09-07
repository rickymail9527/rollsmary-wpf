using RollsMary.Data.DataContext.OperateDbContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.OperateDb {
    [DataContract]
    public class GetOperateLocationMappingRp : BaseListRp {

        [DataMember]
        public List<GetOperateLocationMappingResult> wLst { get; set; }

    }
}