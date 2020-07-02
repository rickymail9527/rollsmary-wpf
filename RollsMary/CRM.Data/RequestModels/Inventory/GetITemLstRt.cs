using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Inventory {
    [DataContract]
    public class GetItemLstRt : BaseRt {
        [DataMember]
        public string pName { get; set; }

        [DataMember]
        public long? pCategoryRid { get; set; }

        [DataMember]
        public string pBarcode { get; set; }

        [DataMember]
        public char? pStatus { get; set; }

        [DataMember]
        public char? pIsSerialItem { get; set; }

        [DataMember]
        public int? pPageNum { get; set; }

        [DataMember]
        public int? pPageSize { get; set; }
    }
}
