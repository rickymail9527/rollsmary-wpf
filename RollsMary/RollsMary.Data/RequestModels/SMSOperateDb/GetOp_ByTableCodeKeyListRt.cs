using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.SMSOperateDb {
    [DataContract]
    public class GetOp_ByTableCodeKeyListRt : BaseRt {
        [DataMember]
        public List<OpTableCodeKeyModel> pOpTableKeyList { get; set; }
    }
}
