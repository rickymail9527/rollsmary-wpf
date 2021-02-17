using System.Collections.Generic;
using System.Runtime.Serialization;
using RollsMary.Data.DataContext.MasterContext;

namespace RollsMary.Wcf.ResponseModels.Master {
    [DataContract]
    public class GetFunction_ByFunctionCdRp : BaseListRp {
        [DataMember]
        public List<GetFunction_ByFunctionCdResult> wLst { get; set; }
    }
}