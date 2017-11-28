using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class GetIsExistsByRowIDRt : BaseListRt {
        [DataMember]
        public string pTableName { get; set; }
        [DataMember]
        public long @pKeyRID { get; set; }
        [DataMember]
        public long @pKeyDtlRID { get; set; }       

    }
}
