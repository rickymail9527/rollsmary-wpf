using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.BPlay {
    [DataContract]
    public class CheckCanBPlayMaxRatioRt : BaseRt {
        [DataMember]
        public List<CheckCanBPlayMaxRatioModel> pLst { get; set; }

    }

    [DataContract]
    public class CheckCanBPlayMaxRatioModel {
        [DataMember]
        public int CompNo { get; set; }

        [DataMember]
        public string CageCodeIn { get; set; }

        [DataMember]
        public string CapitalType { get; set; }

        [DataMember]
        public char? CustType { get; set; }

        [DataMember]
        public string PlayType { get; set; }

        [DataMember]
        public string ChipCode { get; set; }

        [DataMember]
        public string CurrCode { get; set; }

        [DataMember]
        public string AgentCodeIn { get; set; }

        [DataMember]
        public decimal Ratio { get; set; }

        [DataMember]
        public string PeriodCodeIn { get; set; }
    }
}
