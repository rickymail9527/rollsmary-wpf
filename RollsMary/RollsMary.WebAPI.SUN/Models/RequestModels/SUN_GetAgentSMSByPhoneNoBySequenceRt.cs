using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Runtime.Serialization;

namespace RollsMary.WebAPI.SUN.Models.RequestModels
{
    [DataContract]
    public class SUN_GetAgentSMSByPhoneNoBySequenceRt
    {
        [DataMember]
        public string dial_code { get; set; }
        [DataMember]
        public string phone_no { get; set; }
        [DataMember]
        public DateTime? datetime_from { get; set; }
        [DataMember]
        public DateTime? datetime_to { get; set; }
        [DataMember]
        public int top { get; set; }
        [DataMember]
        public string sms_type { get; set; }
        [DataMember]
        public string sms_grp { get; set; }
        [DataMember]
        public int company_no { get; set; }
        [DataMember]
        public string message_contain { get; set; }
    }
}