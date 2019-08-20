using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.SMSOperateDb {

    [DataContract]
    public class BidGameRt : BaseRt {

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public string pRefNo { get; set; }

        [DataMember]
        public int pSeqNo { get; set; }

        [DataMember]
        public decimal pRatio { get; set; }
    }
}