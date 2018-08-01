using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Telebet {
    [DataContract]
    public class CallPreFundInRequestRt : BaseRt {
        [DataMember]
        public string pTelbCustId { get; set; }

        [DataMember]
        public int pCompNo { get; set; }

        [DataMember]
        public string pCageCodeIn { get; set; }

        [DataMember]
        public long pRequestID { get; set; }

        [DataMember]
        public decimal pRolling { get; set; }

        [DataMember]
        public string pCurrCode { get; set; }

        [DataMember]
        public string pExtNo { get; set; }

        [DataMember]
        public string pTel { get; set; }

        [DataMember]
        public long? pUpdBy { get; set; }

        [DataMember]
        public long? pReservationRid { get; set; }

        [DataMember]
        public string pIsVoiceCall { get; set; }
    }
}
