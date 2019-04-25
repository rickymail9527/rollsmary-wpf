using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.SMSOperateDb {

    [DataContract]
    public class ActionGameSettleRt : BaseRt {

        [DataMember]
        public int pCompNo { get; set; }

        [DataMember]
        public System.Nullable<long> pOperateRID { get; set; }

        [DataMember]
        public System.Nullable<System.DateTime> pSettleDate { get; set; }

        [DataMember]
        public string pIsSettle { get; set; }

        [DataMember]
        public string pIsReGen { get; set; }

        [DataMember]
        public string pIsDelete { get; set; }

        [DataMember]
        public System.Nullable<long> pUpdBy { get; set; }
    }
}