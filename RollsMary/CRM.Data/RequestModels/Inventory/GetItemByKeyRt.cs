using System.Runtime.Serialization;
namespace CRM.Data.RequestModels.Inventory {
    [DataContract]
    public class GetItemByKeyRt : BaseListRt {
        [DataMember]
        public string pBarcode { get; set; }
        [DataMember]
        public string pSerialNum { get; set; }
    }
}
