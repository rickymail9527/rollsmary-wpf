using RollsMary.Data.DataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Poker {
    [DataContract]
    public class SetPokerSettleItemSetRt : BaseListRt {

        [DataMember]
        public List<GetPokerSettleItemSetResult> pData { get; set; }

        [DataMember]
        public int pCompNo { get; set; }

        [DataMember]
        public string pLineGrp { get; set; }

        [DataMember]
        public long pUpdBy { get; set; }
    }
}
