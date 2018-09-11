using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApi {
    [DataContract]
    public class UO_SMSNotifySettingRt {
        [DataMember]
        public string agent_codein { get; set; }      
    }
}
