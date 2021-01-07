using System;
using System.Runtime.Serialization;
// 7.4   Get Agent SMS By Phone No. (SMS 查詢 依開Phone No.)
namespace RollsMary.Data.RequestModels.WebApi {
    [DataContract]
    public class SUN_GetAgentSMSByPhoneNoRt {
        [DataMember]
        public string dial_code { get; set; }        
        [DataMember]
        public string phone_no { get; set; }
        [DataMember]
        public DateTime? datetime_from { get; set; }
        [DataMember]
        public DateTime? datetime_to { get; set; }
        [DataMember]
        public string sms_type { get; set; }
        [DataMember]
        public string sms_grp { get; set; }
        [DataMember]
        public int company_no { get; set; }
        [DataMember]
        public string message_contain { get; set; }
        public SUN_GetAgentSMSByPhoneNoRt() {
            this.datetime_from = DateTime.MinValue;
            this.datetime_to = DateTime.MinValue;
        }
    }

}
