using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Inventory {
    [DataContract]
    public class GetStockSalesLstRt : BaseRt {
        [DataMember]
        public long? pWarehouseRid { get; set; }

        [DataMember]
        public string pRefNo { get; set; }

        [DataMember]
        public DateTime? pSalesFromDt { get; set; }

        [DataMember]
        public DateTime? pSalesToDt { get; set; }

        [DataMember]
        public DateTime? pPickupFromDt { get; set; }

        [DataMember]
        public DateTime? pPickupToDt { get; set; }

        [DataMember]
        public string pSalesStatus { get; set; }

        [DataMember]
        public string pRecipientAgentCodeIn { get; set; }

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public string pDepartmentCode { get; set; }

        [DataMember]
        public List<MultipleSelection<long>> pWarehouseRidXML { get; set; }

        [DataMember]
        public char? pIsBorrowGoods { get; set; }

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
