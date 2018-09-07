using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApi {

    [DataContract]
    public class GetCompShiftV2Rt : BaseListRt {

        [DataMember]
        public int pCompMainNo { get; set; }

        [DataMember]
        public int pCompNo { get; set; }

        [DataMember]
        public string pCageCodeIn { get; set; }

        [DataMember]
        public string pCreateRec { get; set; }

        [DataMember]
        public string pLineGrp { get; set; }

        [DataMember]
        public string pAutoCreate { get; set; }
    }
}