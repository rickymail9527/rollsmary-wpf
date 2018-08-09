using RollsMary.Share.Models;
using System.Runtime.Serialization;
using System;

namespace RollsMary.Data.RequestModels.SMSOperateDb {
    [DataContract]
    public class SetOpExt_EOperateSettleProcessRt : BaseRt {
        [DataMember]
        public decimal? pCustRealWinLossHKD { get; set; }

        [DataMember]
        public DateTime? pSettleDate { get; set; }

        [DataMember]
        public string pOpearateRefNo { get; set; }

        [DataMember]
        public string pCommType { get; set; }
    }
}
