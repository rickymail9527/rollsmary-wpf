using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.OperateDb {
    [DataContract]
    public class GetRouteListRp : BaseListRp {
        [DataMember]
        public List<Data.WS_OpApp.OP_RouteHist> wLst { get; set; }
    }
}