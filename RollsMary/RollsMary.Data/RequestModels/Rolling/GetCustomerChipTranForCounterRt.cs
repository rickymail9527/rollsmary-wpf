using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Rolling {

    [DataContract]
    public class GetCustomerChipTranForCounterRt : BaseListRt {

        [DataMember]
        public int? pCompNo { get; set; }

        [DataMember]
        public string pCageCodeIn { get; set; }

        [DataMember]
        public DateTime? pDate { get; set; }

        [DataMember]
        public string pLineGrp { get; set; }

        [DataMember]
        public string pType { get; set; }

        [DataMember]
        public string pTranType { get; set; }

        [DataMember]
        public string pCurrCode { get; set; }
    }
}