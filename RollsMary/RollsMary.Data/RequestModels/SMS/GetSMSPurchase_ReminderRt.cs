using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.SMS {
    [DataContract]
    public class GetSMSPurchase_ReminderRt : BaseSMSRt {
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
