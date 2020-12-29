
using RollsMary.Data.DataContext.BaseContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Base {
    [DataContract]
    public class GetIOUDialRp : BaseListRp {
        [DataMember]
        public List<GetIOUDialResult> wLst { get; set; }
    }
}