using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApi {
    [DataContract]
    public class SUN_SMSNotifySettingRt {
        [DataMember]
        public string agent_codein { get; set; }      
    }
}
