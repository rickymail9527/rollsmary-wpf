using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Settlement {

    [DataContract]
    public class GetAgentCommByDrinkGrpRt : BaseRt {

        [DataMember]
        public string wYearMth { get; set; }

        [DataMember]
        public string wAgentCodeIn { get; set; }

        [DataMember]
        public string wLocationGrp { get; set; }
    }
}