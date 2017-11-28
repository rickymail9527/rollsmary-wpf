using System.Runtime.Serialization;
namespace CRM.Data.RequestModels.Inventory {
    [DataContract]
    public class GetWarehouseLstRt : BaseListRt {
        [DataMember]
        public string pName { get; set; }
        [DataMember]
        public string pWarehouseCd { get; set; }
        [DataMember]
        public char? pStatus { get; set; }
        [DataMember]
        public int? pPageSize { get; set; }
        [DataMember]
        public int? pPageNum { get; set; }

    }
}
