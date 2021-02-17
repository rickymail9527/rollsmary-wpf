using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.SMSOperateDb {

    [DataContract]
    public class GetOperateTranByRefNoRt : BaseRt {
        [DataMember]
        public string pRefNo { get; set; }
    }
}
