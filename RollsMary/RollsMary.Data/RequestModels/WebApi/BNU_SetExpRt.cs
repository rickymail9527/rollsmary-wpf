using System;
using System.Runtime.Serialization;
// LIMO Sync Expense 
namespace RollsMary.Data.RequestModels.WebApi {
    [DataContract]
    public class BNU_SetExpRt {
        [DataMember]
        public long acsId { get; set; }
        [DataMember]
        public string btmSysId { get; set; }
        [DataMember]
        public int compNo { get; set; }
        [DataMember]
        public string agentCodeIn { get; set; }
        [DataMember]
        public string custName { get; set; }
        [DataMember]
        public DateTime expDatetime { get; set; }
        [DataMember]
        public DateTime invoiceDatetime { get; set; }
        //[DataMember]
        //public string Type { get; set; }
        //[DataMember]
        //public string RoomNo { get; set; }     
        //[DataMember]
        //public int Unit { get; set; }
        //[DataMember]
        //public decimal UnitPrice { get; set; }
        [DataMember]
        public string paymentMethod { get; set; }
        [DataMember]
        public string currency { get; set; }
        [DataMember]
        public decimal refAmount { get; set; }
        [DataMember]
        public decimal expAmount { get; set; }
        [DataMember]
        public string referenceNo { get; set; }
        [DataMember]
        public string memberNo { get; set; }
        [DataMember]
        public string extUpdBy { get; set; }
        [DataMember]
        public string remark { get; set; }
        //[DataMember]
        //public string AuthorizerName { get; set; }
    }

}
