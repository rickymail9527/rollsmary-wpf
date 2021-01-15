using RollsMary.Data.DataContext.MasterContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Master {

    [DataContract]
    public class GetCompWinLossComp_ByRowIDRp : BaseListRp {

        [DataMember]
        public GetCompWinLossComp_ByRowIDResult wData { get; set; }
    }
}