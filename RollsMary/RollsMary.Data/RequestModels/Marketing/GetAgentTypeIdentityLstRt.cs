using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;


namespace RollsMary.Data.RequestModels.Marketing {
    [DataContract]
    public class GetAgentTypeIdentityLstRt : BaseListRt {

        [DataMember]
        public List<GetAgentTypeIdentityRtModel> pData { get; set; }
    }


}

