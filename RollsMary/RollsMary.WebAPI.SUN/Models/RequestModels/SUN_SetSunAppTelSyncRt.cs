using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.WebAPI.SUN.Models.RequestModels {
    [DataContract]
    public class SUN_SetSunAppTelSyncRt {
        [DataMember]
        public string agent_codein { get; set; }
        [DataMember]
        public List<SUN_SetSunAppTelSyncModel> lst { get; set; }
    }

    public class SUN_SetSunAppTelSyncModel {
        public string tel_code { get; set; }
        public string tel { get; set; }
        public string recordState { get; set; }
    }
}
