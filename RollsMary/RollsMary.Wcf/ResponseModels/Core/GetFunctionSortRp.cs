using RollsMary.Data.DataContext.CoreContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Core {

    [DataContract]
    public class GetFunctionSortRp : BaseListRp {

        [DataMember]
        public List<GetFunctionSortResult> wLst { get; set; }
    }
}