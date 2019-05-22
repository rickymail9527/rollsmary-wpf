using System.Collections.Generic;
using System.Runtime.Serialization;
using RollsMary.Data.DataContext.BaseContext;

namespace RollsMary.Wcf.ResponseModels.Base {

    [DataContract]
    public class GetMthEndCurrListRp : BaseListRp {

        [DataMember]
        public List<GetMthEndCurrListResult> wLst { get; set; }
    }
}