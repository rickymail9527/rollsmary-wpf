using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Inventory {
    [DataContract]
    public class GetWarehouseLstRt : BaseRt {
        [DataMember]
        public long pRowID { get; set; }

        [DataMember]
        public string pName { get; set; }

        [DataMember]
        public string pDepartmentCode { get; set; }

        [DataMember]
        public long pCounterRid { get; set; }

        [DataMember]
        public char? pIsDefault { get; set; }

        [DataMember]
        public List<MultipleSelection<long>> pWarehouseRidXML { get; set; }

        [DataMember]
        public char? pStatus { get; set; }

        [DataMember]
        public int? pPageSize { get; set; }

        [DataMember]
        public int? pPageNum { get; set; }
    }
}
