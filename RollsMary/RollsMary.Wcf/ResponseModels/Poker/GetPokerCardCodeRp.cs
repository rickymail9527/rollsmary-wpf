using RollsMary.Data.DataContext;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Poker {
    [DataContract]
    public class GetPokerCardCodeRp : BaseListRp {
        [DataMember]
        public GetPokerCardCodeResult Result { get; set; }
    }
}