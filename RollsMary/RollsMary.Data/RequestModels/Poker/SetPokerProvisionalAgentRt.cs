using RollsMary.Data.DataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Poker {

    [DataContract]
    public class SetPokerProvisionalAgentRt : BaseListRt {

        [DataMember]
        public List<GetPokerProvisionalAgentResult> pLst { get; set; }

    }


}
