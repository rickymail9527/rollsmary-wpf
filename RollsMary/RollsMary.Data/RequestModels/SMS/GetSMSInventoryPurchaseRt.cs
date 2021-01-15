using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.SMS {
    [DataContract]
    public class GetSMSInventoryPurchaseRt : BaseSMSRt {
        [DataMember]
        public long? pPurchaseRid { get; set; }
        [DataMember]
        public string pDataLst { get; set; }
        [DataMember]
        public string pGuid { get; set; }
        [DataMember]
        public string pLangCd { get; set; }
    }
}
