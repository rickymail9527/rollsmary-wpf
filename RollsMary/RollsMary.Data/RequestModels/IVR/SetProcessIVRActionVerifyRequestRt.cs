using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.IVR {
    [DataContract]
    public class SetProcessIVRActionVerifyRequestRt : BaseIVRListRt {
        [DataMember]
        public List<SetIVRActionVerifyRequestModel> pRequestLst { get; set; }

        [DataMember]
        public List<SetIVRActionVerifyRequestDtlModel> pRequestDtlLst { get; set; }

        [DataMember]
        public bool pIsAppSIP { get; set; }
    }
}
