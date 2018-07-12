using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.SMSOperateDb {
    [DataContract]
    public  class GetOp_ByCodeKeyListRt : BaseRt {
        [DataMember]
        public List<OpCodeKeyModel> pOpKeyList { get; set; }
    }
}
