using System.Collections.Generic;
using System.Runtime.Serialization;
using RollsMary.Data.DataContext.CoreContext;

namespace RollsMary.Wcf.ResponseModels.Core {

    [DataContract]
    public class GetCurrListRp : BaseRp {

        [DataMember]
        public List<GetCurrListResult> wLst { get; set; }
    }
}