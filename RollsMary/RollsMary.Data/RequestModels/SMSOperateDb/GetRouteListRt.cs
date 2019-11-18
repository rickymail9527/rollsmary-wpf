using RollsMary.Share.Models;
using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.SMSOperateDb {
    [DataContract]
    public class GetRouteListRt : BaseRt {
        [DataMember]
        public string pUserID { get; set; }

        [DataMember]
        public string pPassword { get; set; }
    }
}
