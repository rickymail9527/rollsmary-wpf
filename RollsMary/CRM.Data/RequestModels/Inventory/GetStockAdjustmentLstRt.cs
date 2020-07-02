using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Inventory {
    [DataContract]
    public class GetStockAdjustmentLstRt : BaseRt {
        [DataMember]
        public long? pWarehouseRid { get; set; }

        [DataMember]
        public DateTime? pAdjustFromDt { get; set; }

        [DataMember]
        public DateTime? pAdjustToDt { get; set; }

        [DataMember]
        public string pAdjustmentStatus { get; set; }

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public string pDepartmentCode { get; set; }

        [DataMember]
        public List<MultipleSelection<long>> pWarehouseRidXML { get; set; }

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
