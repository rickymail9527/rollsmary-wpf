using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.SMSOperateDb {

    [DataContract]
    public class CheckOperateSettleCutOffRt : BaseRt {
        [DataMember]
        public string pGameSite { get; set; }
    }
}
