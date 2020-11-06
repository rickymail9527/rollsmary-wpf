using RollsMary.Data.DataContext.CoreContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Core {

    [DataContract]
    public class SetUsrRt : BaseRt {

        [DataMember]
        public List<GetUsr_ByRowIDResult> pUsrData { get; set; }

        [DataMember]
        public bool pUpdateUser { get; set; }
    }
}