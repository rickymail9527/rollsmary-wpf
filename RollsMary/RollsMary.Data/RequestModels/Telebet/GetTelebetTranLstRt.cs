using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Telebet {
    [DataContract]
    public class GetTelebetTranLstRt : BaseListRt {
        [DataMember]
        public long pRowID { get; set; }
        [DataMember]
        public long pCustomerRID { get; set; }
        [DataMember]
        public int pCompNo { get; set; }
        [DataMember]
        public string pCageCodeIn { get; set; }
    }
}
