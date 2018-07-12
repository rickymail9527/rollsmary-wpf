using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Store {
    [DataContract]
    public class GetTelebetTranInfo_StoreRt : BaseListRt {
        [DataMember]
        public long pCustomerRID { get; set; }
        [DataMember]
        public int pCompNo { get; set; }
        [DataMember]
        public string pCageCodeIn { get; set; }
        [DataMember]
        public long pTelebetTranDtlRid { get; set; }
    }
}