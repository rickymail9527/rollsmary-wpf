using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.SMSOperateDb {
    [DataContract]
    public class GetOp_ByKeyListRt : BaseRt {
        [DataMember]
        public List<OpKeyModel> pOpKeyList { get; set; }
    }
}
