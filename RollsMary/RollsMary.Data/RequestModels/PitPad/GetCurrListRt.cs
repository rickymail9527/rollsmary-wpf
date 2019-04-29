using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.PitPad {

    [DataContract]
    public class GetCurrListRt : BaseRt {

        [DataMember]
        public string pCurrCode { get; set; }

        [DataMember]
        public string pToCurrCode { get; set; }

        [DataMember]
        public string pYearMth { get; set; }

        [DataMember]
        public string pLineGrp { get; set; }
    }
}