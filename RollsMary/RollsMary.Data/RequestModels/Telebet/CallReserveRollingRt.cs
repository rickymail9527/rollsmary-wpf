using RollsMary.Share.Models;
using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Telebet {
    [DataContract]
    public class CallReserveRollingRt : BaseRt {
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
        public DateTime? pActivationDt { get; set; }

    }
}
