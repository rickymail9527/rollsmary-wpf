using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Others {

    [DataContract]
    public class GetRemittanceTranExchangeRt {

        [DataMember]
        public string pCageCodeIn { get; set; }

        [DataMember]
        public DateTime? pFmDT { get; set; }

        [DataMember]
        public DateTime? pToDT { get; set; }

        [DataMember]
        public string pRecStatus { get; set; }

    }
}
