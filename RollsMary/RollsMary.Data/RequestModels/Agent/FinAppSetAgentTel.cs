using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Agent {

    [DataContract]
    public class FinAppSetAgentTelRt : BaseRt {

        [DataMember]
        public string BaseJson { get; set; }

        [DataMember]
        public string AgenttelList { get; set; }

        [DataMember]
        public long? UpdBy { get; set; }
    }

    public class AgentUpdateTelList {
        [DataMember]
        public List<AgentTelList> data { get; set; }
    }

    public class AgentTelList {
        [DataMember]
        public string AgentCodeIn { get; set; }

        [DataMember]
        public int Seq { get; set; }

        [DataMember]
        public string CountryCode { get; set; }

        [DataMember]
        public string DialCode { get; set; }

        [DataMember]
        public string Tel { get; set; }

        [DataMember]
        public char SunBinding { get; set; }

        [DataMember]
        public long? UpdBy { get; set; }
    }

    public class UpdateTelList {
        [DataMember]
        public string AgentCodeIn { get; set; }

        [DataMember]
        public int Seq { get; set; }

        [DataMember]
        public string CountryCode { get; set; }

        [DataMember]
        public string DialCode { get; set; }

        [DataMember]
        public string Tel { get; set; }

        [DataMember]
        public char SunBinding { get; set; }
    }
    public class FinAppSetRocketChatLogoutRt : BaseRt {

        [DataMember]
        public List<UpdateTelList> data { get; set; }
    }

}