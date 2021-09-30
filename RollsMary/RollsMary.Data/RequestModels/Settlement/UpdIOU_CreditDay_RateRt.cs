using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Settlement {

    [DataContract]
    public class UpdIOU_CreditDay_RateRt : BaseListRt {

        [DataMember]
        public int? pCompNo { get; set; }

        [DataMember]
        public string pCageCodeIn { get; set; }

        [DataMember]
        public string pAgentCodeIn_Group { get; set; }

        [DataMember]
        public string pAgentCodeIn_Share { get; set; }

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public DateTime? pFromDate { get; set; }

        [DataMember]
        public DateTime? pToDate { get; set; }

        [DataMember]
        public string pIOURefNo { get; set; }

        [DataMember]
        public string pConditionType { get; set; }

        [DataMember]
        public string pAgentCodeInRoll { get; set; }

        [DataMember]
        public int? pCreditDay { get; set; }

        [DataMember]
        public decimal pPenaltyRate { get; set; }

        [DataMember]
        public long? pUpdby { get; set; }

        [DataMember]
        public string pLocationGrp { get; set; }

        [DataMember]
        public string pType { get; set; }

        [DataMember]
        public string pCurrCode { get; set; }

        [DataMember]
        public string pRollSource { get; set; }
    }
}