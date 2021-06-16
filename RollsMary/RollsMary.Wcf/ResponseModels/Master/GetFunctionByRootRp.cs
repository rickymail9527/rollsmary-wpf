using RollsMary.Data.DataContext.MasterContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Master {
    [DataContract]
    public class GetFunctionByRootRp : BaseListRp {
        [DataMember]
        public List<GetFunctionByRootResult> wLst { get; set; }
    }
}