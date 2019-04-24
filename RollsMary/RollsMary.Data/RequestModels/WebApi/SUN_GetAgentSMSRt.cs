using System;
using System.Runtime.Serialization;
// 7.3   Get Agent SMS (SMS 查詢)
namespace RollsMary.Data.RequestModels.WebApi {
    [DataContract]
    public class SUN_GetAgentSMSRt {
        [DataMember]
        public string agent_codein { get; set; }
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
        public SUN_GetAgentSMSRt() {
            this.datetime_from = DateTime.MinValue;
            this.datetime_to = DateTime.MinValue;
        }
    }

}
