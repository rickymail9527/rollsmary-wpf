using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Settlement {

    [DataContract]
    public class GetCompRateByLineGrpRt : BaseRt {

        [DataMember]
        public string pLineGrp { get; set; }

        [DataMember]
        public string pLocationGrp { get; set; }

        [DataMember]
        public string pYearMth { get; set; }
    }
}