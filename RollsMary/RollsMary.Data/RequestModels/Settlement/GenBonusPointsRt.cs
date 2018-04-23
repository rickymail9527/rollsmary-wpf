using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Settlement {

    [DataContract]
    public class GenBonusPointsRt : BaseRt {

        [DataMember]
        public string pYearMth { get; set; }

        [DataMember]
        public long pCompNo { get; set; }

        [DataMember]
        public string pCageCodeIn { get; set; }
    }
}