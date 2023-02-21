using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.OperateDb {
    [DataContract]
    public class GetOperateLocationMappingRt : BaseListRt {

        [DataMember]
        public long pLoacationGrpRid { get; set; }
    }
}
