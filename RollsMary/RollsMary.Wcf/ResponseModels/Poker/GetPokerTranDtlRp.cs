

using RollsMary.Data.DataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Poker {
    [DataContract]
    public class GetPokerTranDtlRp : BaseListRp {
        [DataMember]
        public List<GetPokerTranAgentLstResult> wPokerTranAgentLst { get; set; }


        //[DataMember]
        //public List<GetPokerInsuranceTranResult> wPokerInsuranceTranLst { get; set; }


        //[DataMember]
        //public List<GetPokerInsuranceRatioResult> wPokerInsuranceRatioLst { get; set; }
    }
}
