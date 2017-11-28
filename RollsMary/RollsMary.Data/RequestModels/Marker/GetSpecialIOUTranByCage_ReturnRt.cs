using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Marker {

    [DataContract]
    public class GetSpecialIOUTranByCage_ReturnRt : BaseListRt {

        [DataMember]
        public string pCageCodeIn { get; set; }

        [DataMember]
        public string pTranType { get; set; }

        [DataMember]
        public string pRefNo { get; set; }

        [DataMember]
        public string pLineGrp { get; set; }

        [DataMember]
        public string pSort { get; set; }
    }
}