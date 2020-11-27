using RollsMary.Data.DataContext.SUNERP.BaseContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Base {
    [DataContract]
    public class GetAgentReferrerUCRp : BaseListRp {
        [DataMember]
        public GetAgentReferrer_UserControlResult wResult { get; set; }
    }
}