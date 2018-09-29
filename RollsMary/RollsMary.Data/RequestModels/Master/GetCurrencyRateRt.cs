using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Master {

    [DataContract]
    public class GetCurrencyRateRt : BaseListRt {

        [DataMember]
        public string pCurrCode { get; set; }

        [DataMember]
        public string pToCurrCode { get; set; }

        [DataMember]
        public DateTime? pDate { get; set; }

        [DataMember]
        public string pYearMth { get; set; }

        [DataMember]
        public string pType { get; set; }

        [DataMember]
        public string pIsDefault { get; set; }
    }
}