using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Master {
    [DataContract]
    public class GetVoucherLstRt : BaseListRt {
        [DataMember]
        public long? pCounterRID { get; set; }

        [DataMember]
        public long? pCorpordateRID { get; set; }

        [DataMember]
        public long? pVoucherRefNo { get; set; }

        [DataMember]
        public string pVoucherType { get; set; }

        [DataMember]
        public char? pStatus { get; set; }

        [DataMember]
        public long? pFromVoucherRefNo { get; set; }

        [DataMember]
        public long? pToVoucherRefNo { get; set; }
    }

}
