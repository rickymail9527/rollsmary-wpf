using RollsMary.Data.DataContext.BaseContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Base {

    [DataContract]
    public class GetCheckActionAuthorityRp : BaseListRp {

        [DataMember]
        public List<GetCheckActionAuthorityResult> wLst { get; set; }
    }
}