using System;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Poker {
    [DataContract]
    public class SetPokerAgentRt : BaseListRt {

        [DataMember]
        public List<PokerAgentItem> pLst { get; set; }
    }

    public class PokerAgentItem : BaseListRt {

        [DataMember]
        public string AgentCodeIn { get; set; }

        [DataMember]
        public string PokerNickName { get; set; }

        [DataMember]
        public char? IsActivatePoker { get; set; }

        [DataMember]
        public char? IsInsurePoker { get; set; }

        [DataMember]
        public char? IsPokerMNotic { get; set; }

        [DataMember]
        public char? ExcludePokerComm { get; set; }

        [DataMember]
        public char? PokerShowWinPercent { get; set; }

        [DataMember]
        public string ProfilePic { get; set; }

        [DataMember]
        public string PreferLang { get; set; }

        [DataMember]
        public string ChatID { get; set; }

        [DataMember]
        public string ChatPW { get; set; }

        [DataMember]
        public string ChatToken { get; set; }

        [DataMember]
        public string ChatAuth { get; set; }

        [DataMember]
        public long? UpdBy { get; set; }

        [DataMember]
        public DateTime? UpdDT { get; set; }

        [DataMember]
        public string RecordState { get; set; }
    }
}
