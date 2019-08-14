using RollsMary.Data.DataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Poker {
    [DataContract]
    public class GetPokerCompanyLstRp : BaseListRp {

        [DataMember]
        public List<GetPokerCompanyLstResult> wLst { get; set; }
    }
}
