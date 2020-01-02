using RollsMary.Data.DataContext.BaseContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Base {
    [DataContract]
    public class GetFunctionFilterRp : BaseListRp {
        [DataMember]
        public List<GetFunctionFilterResult> wLst { get; set; }
    }
}