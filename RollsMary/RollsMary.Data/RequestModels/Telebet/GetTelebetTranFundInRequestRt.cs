using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Telebet {
    [DataContract]
    public class GetTelebetTranFundInRequestRt : BaseListRt {
        [DataMember]
        public int pCompNo { get; set; }

        [DataMember]
        public string pCageCodeIn { get; set; }
    }
}
