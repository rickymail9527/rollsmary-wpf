using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.BPlay {
    [DataContract]
    public class CheckCanBPlayMaxRatioRt : BaseRt {
        [DataMember]
        public int pCompNo { get; set; }

        [DataMember]
        public string pCapitalType { get; set; }

        [DataMember]
        public List<CheckCanBPlayMaxRatioModel> pLst { get; set; }

    }

    [DataContract]
    public class CheckCanBPlayMaxRatioModel {

        [DataMember]
        public string AgentCodeIn { get; set; }

        [DataMember]
        public decimal Ratio { get; set; }
    }
}
