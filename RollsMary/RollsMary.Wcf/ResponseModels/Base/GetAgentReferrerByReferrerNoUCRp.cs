using RollsMary.Data.DataContext.SUNERP.BaseContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Base {
    [DataContract]
    public class GetAgentReferrerByReferrerNoUCRp : BaseListRp {
        [DataMember]
        public GetAgentReferrerByReferrerNo_UserControlResult wResult { get; set; }
    }
}