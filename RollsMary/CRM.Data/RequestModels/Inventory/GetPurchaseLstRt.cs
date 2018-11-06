using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Runtime.Serialization;
namespace CRM.Data.RequestModels.Inventory {
    [DataContract]
    public class GetPurchaseLstRt : BaseListRt {
        [DataMember]
        public string pLotNo { get; set; }
        [DataMember]
        public long? pVendorRid { get; set; }
        [DataMember]
        public long? pWarehouseRid { get; set; }
        [DataMember]
        public long? pCategoryRid { get; set; }
        [DataMember]
        public string pAgentCodeIn { get; set; }
        [DataMember]
        public string pGuestCodeIn { get; set; }
        [DataMember]
        public DateTime? pFromDt { get; set; }
        [DataMember]
        public DateTime? pToDt { get; set; }
        [DataMember]
        public string pPurchaseStatus { get; set; }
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
        [DataMember]
        public string pType { get; set; }
        [DataMember]
        public DateTime? pFromExpiryDt { get; set; }
        [DataMember]
        public DateTime? pToExpiryDt { get; set; }
        [DataMember]
        public string pIsExpired { get; set; }
        [DataMember]
        public string pSaleStatus { get; set; }
    }
}
