using System;
using System.Runtime.Serialization;
// LIMO Sync Expense 
namespace RollsMary.Data.RequestModels.WebApi {
    [DataContract]
    public class LIMO_SetExpRt {
        [DataMember]
        public long AcsId { get; set; }
        [DataMember]
        public string LimoSysId { get; set; }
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
        //[DataMember]
        //public string Type { get; set; }
        //[DataMember]
        //public string RoomNo { get; set; }     
        //[DataMember]
        //public int Unit { get; set; }
        //[DataMember]
        //public decimal UnitPrice { get; set; }
        [DataMember]
        public string PaymentMethod { get; set; }
        [DataMember]
        public string Currency { get; set; }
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
    }

}
