using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels {

    [DataContract]
    public class GetCompCageRt : BaseRt {

        [DataMember]
        public int? wShowCompNo { get; set; }

        [DataMember]
        public string wShowCageCodeIn { get; set; }

        [DataMember]
        public int? wShowType { get; set; }

        [DataMember]
        public string wLineGrp { get; set; }
    }
}