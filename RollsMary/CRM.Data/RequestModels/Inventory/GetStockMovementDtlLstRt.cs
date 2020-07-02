using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Inventory {
    [DataContract]
    public class GetStockMovementDtlLstRt : BaseRt {
        [DataMember]
        public long pStockMovementRid { get; set; }

        [DataMember]
        public string pLang { get; set; }

        [DataMember]
        public char? pStatus { get; set; }

        [DataMember]
        public int? pPageNum { get; set; }

        [DataMember]
        public int? pPageSize { get; set; }
    }
}
