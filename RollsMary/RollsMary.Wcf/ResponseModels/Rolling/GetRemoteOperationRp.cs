using RollsMary.Data.RequestModels.Rolling;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Rolling {
    [DataContract]
    public class GetRemoteOperationRp :BaseListRp {
        [DataMember]
        public List<GetRemoteOperationResult> m_lst { get; set; }
    }
}