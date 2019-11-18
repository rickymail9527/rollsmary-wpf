using RollsMary.Data.DataContext;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Poker {

    [DataContract]
    public class SetProcessPokerNewsRp : BaseRp {
        [DataMember]
        public SetProcessPokerNewsResult wResult { get; set; }
    }
}
