using RollsMary.Data.DataContext.MasterContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Master {

    [DataContract]
    public class GetCompWinLossCompLstRp : BaseListRp {

        [DataMember]
        public List<GetCompWinLossCompLstResult> wLst { get; set; }
    }
}