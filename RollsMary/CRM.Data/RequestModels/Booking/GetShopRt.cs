using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class GetShopRt : BaseListRt {

        [DataMember]
        public long pRowID { get; set; }
        [DataMember]
        public string pType { get; set; }

        [DataMember]
        public string pName { get; set; }

        [DataMember]
        public string pLineGrp { get; set; }
    }
}
