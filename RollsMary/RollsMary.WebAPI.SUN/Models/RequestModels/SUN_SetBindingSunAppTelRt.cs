using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.WebAPI.SUN.Models.RequestModels {
    [DataContract]
    public class SUN_SetBindingSunAppTelRt {
        [DataMember]
        public string agent_codein { get; set; }
        [DataMember]
        public List<SUN_SunAppTelModel> Lst { get; set; }
    }

    public class SUN_SunAppTelModel {
        public string tel_code { get; set; }

        public string tel { get; set; }
    }
}