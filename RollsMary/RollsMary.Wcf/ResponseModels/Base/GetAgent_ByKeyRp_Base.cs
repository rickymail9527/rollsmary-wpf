using System.Collections.Generic;
using System.Runtime.Serialization;
using RollsMary.Data.DataContext.BaseContext;

namespace RollsMary.Wcf.ResponseModels.Base {

    [DataContract]
    public class GetAgent_ByKeyRp_Base : BaseListRp {

        [DataMember]
        public List<GetAgent_ByKeyResult> wLst { get; set; }
    }
}