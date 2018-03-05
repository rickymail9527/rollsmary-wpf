using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.SMSOperateDb {
    [DataContract]
    public class GetOp_ByTableKeyListRt : BaseRt {
        [DataMember]
        public List<OpTableKeyModel> pOpTableKeyList { get; set; }
    }
}
