using System;
using System.Runtime.Serialization;
// SyncExpense2015
namespace RollsMary.Data.RequestModels.WebApi {
    [DataContract]
    public class CRM_SetExpRt {
        [DataMember]
        public long AcsId { get; set; }
        [DataMember]
        public string RefSysId { get; set; }
        [DataMember]
        public int CompNo { get; set; }
        [DataMember]
        public string AgentId { get; set; }
        [DataMember]
        public string CustName { get; set; }
        [DataMember]
        public DateTime ExpDatetime { get; set; }
        [DataMember]
        public DateTime InvoiceDatetime { get; set; }
        [DataMember]
        public string Type { get; set; }
        [DataMember]
        public string RoomNo { get; set; }     
        [DataMember]
        public int Unit { get; set; }
        [DataMember]
        public decimal UnitPrice { get; set; }
        [DataMember]
        public string ExpDesc { get; set; }
        [DataMember]
        public decimal RefAmount { get; set; }
        [DataMember]
        public decimal ExpAmount { get; set; }
        [DataMember]
        public string ReferenceNo { get; set; }
        [DataMember]
        public string CardNo { get; set; }
        [DataMember]
        public string ExtUpdBy { get; set; }
        [DataMember]
        public string Remark { get; set; }
        [DataMember]
        public string AuthorizerName { get; set; }
        [DataMember]
        public string expCategory { get; set; }
    }

}
