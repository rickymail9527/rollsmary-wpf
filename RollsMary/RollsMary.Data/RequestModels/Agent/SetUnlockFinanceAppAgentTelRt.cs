using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Agent {

    [DataContract]
    public class SetUnlockFinanceAppAgentTelRt : BaseListRt {

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public string pDialCode { get; set; }
        
        [DataMember]
        public string pTel { get; set; }

        [DataMember]
        public string pLockType { get; set; }

        [DataMember]
        public long pUpdBy { get; set; }

        [DataMember]
        public string pAppType { get; set; }

    }
}