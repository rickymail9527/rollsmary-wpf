using RollsMary.Data.DataContext.BaseContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Base {

    [DataContract]
    public class GetIVRAuthPersonRp : BaseListRp {

        [DataMember]
        public List<GetIVRAuthPersonResult> wLst { get; set; }
    }
}