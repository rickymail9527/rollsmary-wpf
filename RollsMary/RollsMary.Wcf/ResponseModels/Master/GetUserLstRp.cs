using System.Collections.Generic;
using System.Runtime.Serialization;
using RollsMary.Data.DataContext.MasterContext;

namespace RollsMary.Wcf.ResponseModels.Master {

    [DataContract]
    public class GetUserLstRp : BaseListRp {

        [DataMember]
        public List<GetUsrListResult> mLst { get; set; }
    }
}