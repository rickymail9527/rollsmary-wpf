using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Rolling {
    [DataContract]
    public class UpdateTelbStatusRt : BaseRt {
        [DataMember]
        public string pLogType { get; set; }

        [DataMember]
        public long pTelebetRid { get; set; }

        [DataMember]
        public string pOperateType { get; set; }

        [DataMember]
        public string pTelbCustId { get; set; }

        [DataMember]
        public long? pSessionID { get; set; }

        [DataMember]
        public long? pRollTranID { get; set; }

        [DataMember]
        public decimal? pRolling { get; set; }

        [DataMember]
        public char? pRtnStatus { get; set; }

        [DataMember]
        public string pRtnResponse { get; set; }

        [DataMember]
        public long? pUpdBy { get; set; }

        [DataMember]
        public string pCurrCode { get; set; }

        [DataMember]
        public char? pCallBackStatus { get; set; }

        [DataMember]
        public string pTelSMS { get; set; }

        [DataMember]
        public string pCreditType { get; set; }

        [DataMember]
        public string pExtNo { get; set; }

        [DataMember]
        public int pCompNo { get; set; }

        [DataMember]
        public string pCageCodeIn { get; set; }

        [DataMember]
        public long? pReservationRid { get; set; }

        [DataMember]
        public string pRefNoOperate { get; set; }

    }
}
