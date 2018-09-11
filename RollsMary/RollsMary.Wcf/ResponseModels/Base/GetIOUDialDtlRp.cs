

using RollsMary.Data.DataContext.BaseContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Base {
    [DataContract]
    public class GetIOUDialDtlRp : BaseListRp {
        [DataMember]
        public List<GetIOUDialDtlResult> wLst { get; set; }
    }
}