using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Inventory {
    [DataContract]
    public class GetItemSerialLstByItemRt : BaseRt {
        [DataMember]
        public long? pItemRid { get; set; }

        [DataMember]
        public long? pPurchaseRid { get; set; }

        [DataMember]
        public string pLangCd { get; set; }

        [DataMember]
        public char? pStatus { get; set; }

        [DataMember]
        public int? pPageNum { get; set; }

        [DataMember]
        public int? pPageSize { get; set; }
    }
}
