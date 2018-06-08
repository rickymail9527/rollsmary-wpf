using RollsMary.Data.DataContext.OthersContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Others {
    [DataContract]
    public class GetIOUTranOALstRp : BaseListRp {
        [DataMember]
        public List<GetIOUTranOALstResult> wLst { get; set; }
    }
}