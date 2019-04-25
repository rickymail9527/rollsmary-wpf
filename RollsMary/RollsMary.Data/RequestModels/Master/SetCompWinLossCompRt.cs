using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;
using RollsMary.Data.DataContext.MasterContext;


namespace RollsMary.Data.RequestModels.Master {
    public class SetCompWinLossCompRt: BaseRt {

        [DataMember]
        public List<GetCompWinLossComp_ByRowIDResult> pData { get; set; }
    }
}
