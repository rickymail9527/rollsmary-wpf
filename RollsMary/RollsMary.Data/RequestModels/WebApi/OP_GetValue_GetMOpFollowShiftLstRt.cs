using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApi {
    [DataContract]
    public class OP_GetValue_GetMOpFollowShiftLstRt : BaseRt {
        [DataMember]
        public List<OpTableCodeKeyModel> pOpTableKeyList { get; set; }
    }
}
