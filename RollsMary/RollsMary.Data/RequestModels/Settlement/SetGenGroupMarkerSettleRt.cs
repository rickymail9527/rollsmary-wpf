using RollsMary.Share.Models;
using System.Runtime.Serialization;
namespace RollsMary.Data.RequestModels.Settlement {
    [DataContract]
    public class SetGenGroupMarkerSettleRt : BaseRt {

        [DataMember]
        public string pYearMth { get; set; }

        [DataMember]
        public long pUpdBy { get; set; }

        [DataMember]
        public string pLocationGrp { get; set; }

        [DataMember]
        public string pAgentCodeIn { get; set; }
    }
}
