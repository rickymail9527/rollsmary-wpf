using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApi {

    [DataContract]
    public class GetFoodDrinkBalByDrinkGrpRt : BaseListRt {

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public int? pCompNo { get; set; }

        [DataMember]
        public string pYearMth { get; set; }

        [DataMember]
        public string pLocationGrp { get; set; }
    }
}