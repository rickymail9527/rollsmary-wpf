using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.SMSOperateDb {

    [DataContract]
    public class CheckBidPasswordRt : BaseRt {

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public string pOperateCompPwd { get; set; }
    }
}