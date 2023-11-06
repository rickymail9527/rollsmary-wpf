using RollsMary.Data.DataContext.CoreContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Core {

    [DataContract]
    public class GetCiscoStatusRp : BaseListRp {

        [DataMember]
        public List<GetCiscoStatusByGuidResult> wLst { get; set; }
    }
}