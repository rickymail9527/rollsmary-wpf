using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Inventory {
    [DataContract]
    public class GetStockMovementLstRt : BaseRt {
        [DataMember]
        public long? pWarehouseInRid { get; set; }

        [DataMember]
        public long? pWarehouseOutRid { get; set; }

        [DataMember]
        public DateTime? pOutFromDt { get; set; }

        [DataMember]
        public DateTime? pOutToDt { get; set; }

        [DataMember]
        public DateTime? pInFromDt { get; set; }

        [DataMember]
        public DateTime? pInToDt { get; set; }

        [DataMember]
        public string pMovementStatus { get; set; }

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public string pOutDepartmentCode { get; set; }

        [DataMember]
        public List<MultipleSelection<long>> pOutWarehouseRidXML { get; set; }

        [DataMember]
        public string pInDepartmentCode { get; set; }

        [DataMember]
        public List<MultipleSelection<long>> pInWarehouseRidXML { get; set; }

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
