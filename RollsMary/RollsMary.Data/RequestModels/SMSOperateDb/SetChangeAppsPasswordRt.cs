using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.SMSOperateDb {

    [DataContract]
    public class SetChangeAppsPasswordRt : BaseRt {

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public string pNewPassword { get; set; }

        [DataMember]
        public string pbigNewPassword { get; set; }
    }
}