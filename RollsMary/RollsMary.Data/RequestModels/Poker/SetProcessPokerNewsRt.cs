using RollsMary.Data.DataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Poker {
    [DataContract]
    public class SetProcessPokerNewsRt : BaseListRt {
        [DataMember]
        public List<GetPokerNewsResult> pPokerNewsInfoData { get; set; }
        [DataMember]
        public List<GetPokerNewsContentResult> pPokerNewsContentInfoData { get; set; }
        [DataMember]
        public List<GetPokerNewsGroupResult> pPokerNewsGroupInfoData { get; set; }

        public long pUpdBy { get; set; }

    }
}
