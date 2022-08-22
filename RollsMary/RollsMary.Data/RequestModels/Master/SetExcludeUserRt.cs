using RollsMary.Data.DataContext.SUNERP.MasterContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Master {
    [DataContract]
    public class SetExcludeUserRt : BaseRt {

        [DataMember]
        public List<GetExcludeUserResult> pData { get; set; }

    }
}
