using RollsMary.Share.Models;
using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.BPlay {

    [DataContract]
    public class GetBPlayCommRt : BaseRt {

        [DataMember]
        public int pCompNo { get; set; }

        [DataMember]
        public string pCapitalType { get; set; }

        [DataMember]
        public char pCustType { get; set; }

        [DataMember]
        public decimal pAgentRatio { get; set; }

        [DataMember]
        public DateTime pCurDateTime { get; set; }

        [DataMember]
        public string pChipCode { get; set; }

        [DataMember]
        public string pCurrCode { get; set; }

        [DataMember]
        public string pPlayType { get; set; }

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public char pIsSecretPlay { get; set; }

        [DataMember]
        public string pPeriodCodeIn { get; set; }
    }
}