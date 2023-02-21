using System.Collections.Generic;
using RollsMary.Data.DataContext.CoreContext;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Core {

    [DataContract]
    public class GetRoleFunctionListRp : BaseListRp {

        [DataMember]
        public List<GetRoleFunctionListResult> wLst { get; set; }
    }
}