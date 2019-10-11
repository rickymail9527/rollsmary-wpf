using RollsMary.Share.Models;
using System.Runtime.Serialization;
using System;

namespace RollsMary.Data.RequestModels.Marker {

    [DataContract]
    public class GetCentroidPersonCheckHTMLRt : BaseRt {

        public enum PersonCheckMode { SIMPLE, ADV };

        [DataMember]
        public string pAgentCode { get; set; }

        [DataMember]
        public string pAgentName { get; set; }

        [DataMember]
        public string pIDType { get; set; }

        [DataMember]
        public string pIDNo { get; set; }

        [DataMember]
        public DateTime pBirthDate { get; set; }

        [DataMember]
        public string pJunketCode { get; set; }

        [DataMember]
        public PersonCheckMode pMode { get; set; }

        [DataMember]
        public string[] pCompanyName { get; set; }

    }
}

